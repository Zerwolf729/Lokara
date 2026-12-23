-- 20261223020001_phase3_maj_remediation.sql
-- Lokara Phase 03 — Major issue remediation: MAJ-02, MAJ-03, MAJ-04, MAJ-06,
-- MAJ-07, plus the CRIT-02 normal-reservation-path atomicity hardening called
-- out in context/debug/PHASE_3_ISSUES_SOLUTIONS.md (§2 CRIT-02, §3 MAJ-06).
--
-- Applied remotely to project xjdninjkieutaqjswfdw on 2026-12-23 via
-- Supabase MCP apply_migration (name `phase3_maj_remediation`).
--
-- Changes:
--   MAJ-04: GRANT SELECT ON public.admin_audit_logs TO authenticated
--           (row-level access still controlled by admin-only RLS policy
--            `admin_audit_logs_admin_select`; anon never granted).
--   MAJ-07: public._t_regex(text) rewritten with the corrected bracket-class
--           regex and fixed `search_path=''`; execute revoked from
--           PUBLIC/anon/authenticated, kept for service_role. Live check
--           confirmed zero dependent objects before replacement.
--   MAJ-02: payments.idempotency_key column + two partial unique indexes
--           (one active payment per order; stable same-key resolution),
--           and initiate_payment() rewritten to lock the order FOR UPDATE,
--           reuse the same key deterministically, and fall back to the
--           existing active payment under concurrency (ON CONFLICT).
--   MAJ-03: refunds_payment_uniq (one row per payment) replaced by a
--           non-unique index so multiple partial refunds are supported;
--           simulate_refund() rewritten with row locks, cumulative refund
--           validation, and payment status transitions to
--           partially_refunded / refunded.
--   MAJ-06 + CRIT-02: process_payment_event() rewritten with an
--           insert-first ON CONFLICT event claim (concurrent duplicate
--           deliveries now return a clean duplicate result) and the
--           normal active-reservation path validated and aggregated by
--           variant before mutation, with GET DIAGNOSTICS row-count
--           checks that RAISE EXCEPTION on any mismatch (full rollback).

-- ---------------------------------------------------------------------------
-- MAJ-04 — admin audit log read path
-- ---------------------------------------------------------------------------
GRANT SELECT ON public.admin_audit_logs TO authenticated;

-- ---------------------------------------------------------------------------
-- MAJ-07 — _t_regex helper fix
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public._t_regex(v text)
RETURNS text
LANGUAGE sql
IMMUTABLE
SET search_path = ''
AS $$ SELECT CASE WHEN v ~ '^[0-9]+([.][0-9]+)?$' THEN 'match' ELSE 'reject' END $$;

REVOKE EXECUTE ON FUNCTION public._t_regex(text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public._t_regex(text) TO service_role;

-- ---------------------------------------------------------------------------
-- MAJ-02 — payment initiation idempotency
-- ---------------------------------------------------------------------------
ALTER TABLE public.payments ADD COLUMN IF NOT EXISTS idempotency_key TEXT;

-- Stable same-key resolution (NULL keys never conflict).
CREATE UNIQUE INDEX IF NOT EXISTS payments_order_idempotency_uniq
  ON public.payments (order_id, idempotency_key)
  WHERE idempotency_key IS NOT NULL;

-- One active payment per order. Historical failed/expired/cancelled rows
-- are preserved and do not block retry.
CREATE UNIQUE INDEX IF NOT EXISTS payments_order_active_uniq
  ON public.payments (order_id)
  WHERE payment_status IN ('pending', 'processing');

CREATE OR REPLACE FUNCTION public.initiate_payment(
  p_order_id UUID,
  p_provider TEXT DEFAULT 'midtrans',
  p_idempotency_key TEXT DEFAULT NULL
)
RETURNS TABLE (payment_id UUID, payment_reference TEXT, amount BIGINT, currency TEXT)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_buyer UUID := (SELECT auth.uid());
  v_order RECORD;
  v_payment RECORD;
  v_key TEXT;
BEGIN
  IF v_buyer IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;

  -- Lock the order first so concurrent initiation attempts serialize.
  SELECT * INTO v_order FROM public.orders
  WHERE id = p_order_id AND buyer_id = v_buyer
  FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'order not found or not owned by buyer';
  END IF;
  IF v_order.order_status <> 'pending_payment' THEN
    RAISE EXCEPTION 'order is not awaiting payment';
  END IF;

  v_key := COALESCE(p_idempotency_key, 'init:' || p_order_id::text);

  -- Same-key replay: return the existing payment for this key, whatever
  -- its current state (failed/expired rows are allowed to be re-initiated
  -- with a fresh key later).
  SELECT * INTO v_payment FROM public.payments
  WHERE order_id = p_order_id AND idempotency_key = v_key
  ORDER BY created_at DESC
  LIMIT 1;
  IF FOUND THEN
    RETURN QUERY SELECT v_payment.id, v_payment.payment_reference,
      v_payment.amount, v_payment.currency;
    RETURN;
  END IF;

  -- An active payment already exists for this order under a different key:
  -- reuse it deterministically instead of creating a duplicate.
  SELECT * INTO v_payment FROM public.payments
  WHERE order_id = p_order_id AND payment_status IN ('pending', 'processing')
  ORDER BY created_at DESC
  LIMIT 1;
  IF FOUND THEN
    RETURN QUERY SELECT v_payment.id, v_payment.payment_reference,
      v_payment.amount, v_payment.currency;
    RETURN;
  END IF;

  INSERT INTO public.payments (
    order_id, payment_reference, provider, payment_status,
    amount, currency, expired_at, idempotency_key
  ) VALUES (
    p_order_id,
    'PAY-' || v_order.order_number || '-' || substr(gen_random_uuid()::text, 1, 8),
    p_provider,
    'pending',
    v_order.total_amount,
    v_order.currency,
    now() + interval '1 hour',
    v_key
  )
  ON CONFLICT (order_id) WHERE payment_status IN ('pending', 'processing')
  DO NOTHING
  RETURNING * INTO v_payment;

  IF NOT FOUND THEN
    -- Lost a race on the active-payment index; hand back the winner.
    SELECT * INTO v_payment FROM public.payments
    WHERE order_id = p_order_id AND payment_status IN ('pending', 'processing')
    ORDER BY created_at DESC
    LIMIT 1;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'concurrent payment state conflict for order %', p_order_id;
    END IF;
  END IF;

  RETURN QUERY SELECT v_payment.id, v_payment.payment_reference,
    v_payment.amount, v_payment.currency;
END;
$$;

REVOKE ALL ON FUNCTION public.initiate_payment FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.initiate_payment TO authenticated;

-- ---------------------------------------------------------------------------
-- MAJ-03 — refund model: multiple partial refunds, coherent statuses
-- ---------------------------------------------------------------------------
DROP INDEX IF EXISTS public.refunds_payment_uniq;
CREATE INDEX IF NOT EXISTS refunds_payment_idx
  ON public.refunds (payment_id, created_at DESC);

CREATE OR REPLACE FUNCTION public.simulate_refund(
  p_order_id UUID,
  p_refund_amount BIGINT,
  p_reason TEXT DEFAULT NULL,
  p_return_request_id UUID DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_admin UUID := (SELECT auth.uid());
  v_order RECORD;
  v_payment RECORD;
  v_refund UUID;
  v_cumulative BIGINT;
BEGIN
  IF v_admin IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;
  IF NOT private.has_app_role(v_admin, 'admin') THEN
    RAISE EXCEPTION 'admin role required';
  END IF;

  SELECT * INTO v_order FROM public.orders
  WHERE id = p_order_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'order not found';
  END IF;

  SELECT * INTO v_payment FROM public.payments
  WHERE order_id = p_order_id AND payment_status IN ('paid', 'partially_refunded')
  ORDER BY created_at DESC
  FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'no paid payment for this order';
  END IF;

  IF p_refund_amount IS NULL OR p_refund_amount <= 0 THEN
    RAISE EXCEPTION 'refund amount must be positive';
  END IF;

  -- Cumulative refund guard across all non-rejected refund records.
  SELECT COALESCE(SUM(refund_amount), 0) INTO v_cumulative
  FROM public.refunds
  WHERE payment_id = v_payment.id
    AND refund_status IN ('requested', 'approved', 'processed_simulated');

  IF p_refund_amount > v_payment.amount - v_cumulative THEN
    RAISE EXCEPTION 'refund amount exceeds remaining refundable amount (% of %)',
      v_payment.amount - v_cumulative, v_payment.amount;
  END IF;

  INSERT INTO public.refunds (
    payment_id, order_id, return_request_id, refund_reference,
    refund_amount, refund_status, execution_mode, reason, approved_by
  ) VALUES (
    v_payment.id, p_order_id, p_return_request_id,
    'RFD-' || v_order.order_number || '-' || substr(gen_random_uuid()::text, 1, 8),
    p_refund_amount, 'processed_simulated', 'simulated',
    COALESCE(p_reason, 'admin simulated refund'), v_admin
  )
  RETURNING id INTO v_refund;

  UPDATE public.payments
  SET payment_status = CASE
        WHEN v_cumulative + p_refund_amount >= v_payment.amount
        THEN 'refunded' ELSE 'partially_refunded' END,
      updated_at = now()
  WHERE id = v_payment.id;

  INSERT INTO public.admin_audit_logs (
    admin_id, action_type, target_type, target_id, reason
  ) VALUES (
    v_admin, 'simulate_refund', 'order', p_order_id, COALESCE(p_reason, 'simulated refund')
  );

  RETURN v_refund;
END;
$$;

REVOKE ALL ON FUNCTION public.simulate_refund FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.simulate_refund TO authenticated;

-- ---------------------------------------------------------------------------
-- CRIT-02 normal path + MAJ-06 — process_payment_event rewrite
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.process_payment_event(
  p_provider TEXT,
  p_provider_event_id TEXT,
  p_payment_reference TEXT,
  p_event_type TEXT,
  p_payload JSONB DEFAULT '{}'::jsonb
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_payment RECORD;
  v_new_status TEXT;
  v_event UUID;
  v_payload_ref TEXT;
  v_gross TEXT;
  v_amount BIGINT;
  v_deducted INTEGER := 0;
  v_expected_balances INTEGER := 0;
BEGIN
  -- Lock payment first, then order (deterministic lock order).
  SELECT * INTO v_payment
  FROM public.payments WHERE payment_reference = p_payment_reference FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'payment reference not found';
  END IF;

  PERFORM 1 FROM public.orders WHERE id = v_payment.order_id FOR UPDATE;

  -- MAJ-06: concurrency-safe event claim. Insert-first with ON CONFLICT:
  -- two simultaneous deliveries of the same provider event serialize on
  -- the unique index; the loser returns the existing event as a clean
  -- duplicate result instead of failing with a unique violation.
  v_payload_ref := left(p_payload::text, 1000);

  INSERT INTO public.payment_events (
    payment_id, provider, provider_event_id, event_type, payload_reference
  ) VALUES (
    v_payment.id, p_provider, p_provider_event_id, p_event_type, v_payload_ref
  )
  ON CONFLICT (provider, provider_event_id) DO NOTHING
  RETURNING id INTO v_event;

  IF NOT FOUND THEN
    SELECT id INTO v_event
    FROM public.payment_events
    WHERE provider = p_provider AND provider_event_id = p_provider_event_id;
    RETURN jsonb_build_object('duplicate', TRUE, 'payment_event_id', v_event,
                              'reason', 'duplicate provider event');
  END IF;

  -- Strict amount guard (settlement/capture only).
  v_gross := v_payload ->> 'gross_amount';
  IF p_event_type IN ('settlement', 'capture') THEN
    IF v_gross IS NULL THEN
      RAISE EXCEPTION 'gross_amount missing from provider payload';
    END IF;
    IF v_gross !~ '^[0-9]+([.][0-9]+)?$' THEN
      RAISE EXCEPTION 'gross_amount is not a non-negative numeric string: %', left(v_gross, 64);
    END IF;
    IF position('.' IN v_gross) > 0 AND split_part(v_gross, '.', 2) !~ '^0+$' THEN
      RAISE EXCEPTION 'gross_amount has a non-zero fractional part: %', v_gross;
    END IF;
    v_amount := split_part(v_gross, '.', 1)::BIGINT;
    IF v_amount <= 0 THEN
      RAISE EXCEPTION 'gross_amount must be positive';
    END IF;
    IF v_amount <> v_payment.amount THEN
      RAISE EXCEPTION 'amount mismatch: payload %, expected %', v_amount, v_payment.amount;
    END IF;
    IF v_payload ->> 'currency' IS NOT NULL AND v_payload ->> 'currency' <> v_payment.currency THEN
      RAISE EXCEPTION 'currency mismatch: payload %, expected %',
        v_payload ->> 'currency', v_payment.currency;
    END IF;
  END IF;

  v_new_status := CASE p_event_type
    WHEN 'settlement' THEN 'paid'
    WHEN 'capture' THEN 'paid'
    WHEN 'pending' THEN 'processing'
    WHEN 'deny' THEN 'failed'
    WHEN 'expire' THEN 'expired'
    WHEN 'cancel' THEN 'cancelled'
    WHEN 'refund' THEN 'refunded'
    ELSE NULL
  END;

  IF v_new_status IS NOT NULL AND v_payment.payment_status <> v_new_status THEN
    -- Out-of-order protection: settled states never regress.
    IF v_payment.payment_status = 'paid' AND v_new_status <> 'refunded' THEN
      RETURN jsonb_build_object('ignored', TRUE, 'reason', 'payment already paid',
        'payment_event_id', v_event, 'payment_status', v_payment.payment_status);
    END IF;
    IF v_payment.payment_status = 'refunded' THEN
      RETURN jsonb_build_object('ignored', TRUE, 'reason', 'payment already refunded',
        'payment_event_id', v_event, 'payment_status', v_payment.payment_status);
    END IF;

    IF v_new_status = 'paid' THEN
      IF EXISTS (
        SELECT 1 FROM public.inventory_reservations
        WHERE order_id = v_payment.order_id AND reservation_status = 'active'
      ) THEN
        -- ---------------------------------------------------------------
        -- Normal path: consume active reservations, aggregated by variant.
        -- ---------------------------------------------------------------
        SELECT count(DISTINCT variant_id) INTO v_expected_balances
        FROM public.inventory_reservations
        WHERE order_id = v_payment.order_id AND reservation_status = 'active';

        -- Pre-validate: every reserved variant must have a balance row
        -- whose reserved_quantity covers the aggregated reservation qty.
        IF EXISTS (
          SELECT 1 FROM (
            SELECT r.variant_id, SUM(r.quantity) AS expected_qty
            FROM public.inventory_reservations r
            WHERE r.order_id = v_payment.order_id AND r.reservation_status = 'active'
            GROUP BY r.variant_id
          ) agg
          WHERE NOT EXISTS (
            SELECT 1 FROM public.inventory_balances b
            WHERE b.variant_id = agg.variant_id AND b.reserved_quantity >= agg.expected_qty
          )
        ) THEN
          RAISE EXCEPTION 'inventory pre-validation failed: reservation not covered by reserved balance for order %',
            v_payment.order_id;
        END IF;

        WITH agg AS (
          SELECT r.variant_id, SUM(r.quantity) AS qty
          FROM public.inventory_reservations r
          WHERE r.order_id = v_payment.order_id AND r.reservation_status = 'active'
          GROUP BY r.variant_id
        ),
        consumed AS (
          UPDATE public.inventory_reservations
          SET reservation_status = 'consumed', updated_at = now()
          WHERE order_id = v_payment.order_id AND reservation_status = 'active'
          RETURNING id
        ),
        balance_update AS (
          UPDATE public.inventory_balances b
          SET on_hand_quantity = b.on_hand_quantity - agg.qty,
              reserved_quantity = b.reserved_quantity - agg.qty,
              updated_at = now()
          FROM agg
          WHERE b.variant_id = agg.variant_id
          RETURNING b.variant_id, agg.qty
        )
        INSERT INTO public.stock_movements (
          variant_id, movement_type, quantity_delta, reference_type, reference_id,
          reason, created_at
        )
        SELECT variant_id, 'sale_confirmed', -qty, 'order', v_payment.order_id,
               'paid reservation consumed', now()
        FROM balance_update;

        GET DIAGNOSTICS v_deducted = ROW_COUNT;
        IF v_deducted <> v_expected_balances THEN
          RAISE EXCEPTION 'normal-path inventory mismatch: expected % variant rows, updated %',
            v_expected_balances, v_deducted;
        END IF;
      ELSE
        -- ---------------------------------------------------------------
        -- Late-payment path: no active reservations; deduct from on-hand
        -- stock aggregated per variant.
        -- ---------------------------------------------------------------
        SELECT count(DISTINCT oi.variant_id) INTO v_expected_balances
        FROM public.order_items oi
        WHERE oi.order_id = v_payment.order_id;

        IF EXISTS (
          SELECT 1 FROM (
            SELECT oi.variant_id, SUM(oi.quantity) AS required_qty
            FROM public.order_items oi
            WHERE oi.order_id = v_payment.order_id
            GROUP BY oi.variant_id
          ) agg
          WHERE NOT EXISTS (
            SELECT 1 FROM public.inventory_balances b
            WHERE b.variant_id = agg.variant_id AND b.on_hand_quantity >= agg.required_qty
          )
        ) THEN
          RAISE EXCEPTION 'late-payment stock shortage for order %', v_payment.order_id;
        END IF;

        WITH agg AS (
          SELECT oi.variant_id, SUM(oi.quantity) AS qty
          FROM public.order_items oi
          WHERE oi.order_id = v_payment.order_id
          GROUP BY oi.variant_id
        ),
        late_update AS (
          UPDATE public.inventory_balances b
          SET on_hand_quantity = b.on_hand_quantity - agg.qty, updated_at = now()
          FROM agg
          WHERE b.variant_id = agg.variant_id
          RETURNING b.variant_id, agg.qty
        )
        INSERT INTO public.stock_movements (
          variant_id, movement_type, quantity_delta, reference_type, reference_id,
          reason, created_at
        )
        SELECT variant_id, 'sale_confirmed', -qty, 'order', v_payment.order_id,
               'late payment stock deduction', now()
        FROM late_update;

        GET DIAGNOSTICS v_deducted = ROW_COUNT;
        IF v_deducted <> v_expected_balances THEN
          RAISE EXCEPTION 'late-path inventory mismatch: expected % variant rows, updated %',
            v_expected_balances, v_deducted;
        END IF;
      END IF;
    END IF;

    UPDATE public.payments SET
      payment_status = v_new_status,
      paid_at = CASE WHEN v_new_status = 'paid' THEN now() ELSE paid_at END,
      updated_at = now()
    WHERE id = v_payment.id;

    IF v_new_status = 'paid' THEN
      UPDATE public.orders
      SET order_status = 'processing', updated_at = now()
      WHERE id = v_payment.order_id AND order_status = 'pending_payment';
    ELSIF v_new_status IN ('failed', 'expired', 'cancelled') THEN
      UPDATE public.orders
      SET order_status = 'cancelled', cancelled_at = now(), updated_at = now()
      WHERE id = v_payment.order_id AND order_status = 'pending_payment';
    END IF;

    INSERT INTO public.notifications (user_id, notification_type, title, body, reference_type, reference_id)
    SELECT o.buyer_id, 'payment_update', 'Status pembayaran diperbarui',
           'Pembayaran pesanan ' || o.order_number || ' sekarang ' || v_new_status || '.',
           'order', o.id
    FROM public.orders o WHERE o.id = v_payment.order_id;
  END IF;

  RETURN jsonb_build_object('duplicate', FALSE, 'payment_event_id', v_event, 'payment_status', v_new_status);
END;
$$;

REVOKE ALL ON FUNCTION public.process_payment_event FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.process_payment_event TO service_role;

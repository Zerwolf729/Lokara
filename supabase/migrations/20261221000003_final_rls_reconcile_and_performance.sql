-- 20261221000003_final_rls_reconcile_and_performance.sql
-- Lokara final security reconciliation + performance follow-up.
-- Re-runnable, non-destructive: creates indexes, tightens amount parsing,
-- and restores missing RLS policy hardening idempotently.

-- ---------------------------------------------------------------------------
-- 1. payment_event processing: BIGINT-safe strict amount parsing.
--    Replaces `(payload ->> 'gross_amount')::BIGINT` with a guarded cast so
--    non-integer provider strings raise a clean error instead of a cast failure
--    leaking internals, and rejects negative/zero gross amounts.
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
BEGIN
  SELECT id INTO v_event
  FROM public.payment_events
  WHERE provider = p_provider AND provider_event_id = p_provider_event_id;
  IF FOUND THEN
    RETURN jsonb_build_object('duplicate', TRUE, 'payment_event_id', v_event);
  END IF;

  SELECT * INTO v_payment
  FROM public.payments WHERE payment_reference = p_payment_reference FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'payment reference not found';
  END IF;

  v_gross := v_payload ->> 'gross_amount';
  -- Strict integer parse: only digits, no float, no exponent, no sign.
  IF p_event_type IN ('settlement', 'capture') THEN
    IF v_gross IS NULL THEN
      RAISE EXCEPTION 'gross_amount missing from provider payload';
    END IF;
    IF v_gross !~ '^[0-9]+$' THEN
      RAISE EXCEPTION 'gross_amount is not a non-negative integer: %', left(v_gross, 64);
    END IF;
    v_amount := v_gross::BIGINT;
    IF v_amount <= 0 THEN
      RAISE EXCEPTION 'gross_amount must be positive';
    END IF;
    IF v_amount <> v_payment.amount THEN
      RAISE EXCEPTION 'amount mismatch: payload %, expected %',
        v_amount, v_payment.amount;
    END IF;
    IF v_payload ->> 'currency' IS NOT NULL AND v_payload ->> 'currency' <> v_payment.currency THEN
      RAISE EXCEPTION 'currency mismatch: payload %, expected %',
        v_payload ->> 'currency', v_payment.currency;
    END IF;
  END IF;

  v_payload_ref := left(p_payload::text, 1000);

  INSERT INTO public.payment_events (
    payment_id, provider, provider_event_id, event_type, payload_reference
  ) VALUES (
    v_payment.id, p_provider, p_provider_event_id, p_event_type, v_payload_ref
  )
  RETURNING id INTO v_event;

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
    IF v_payment.payment_status = 'paid'
       AND v_new_status IN ('failed', 'expired', 'cancelled', 'refunded') THEN
      RETURN jsonb_build_object('ignored', TRUE, 'reason', 'payment already paid',
        'payment_event_id', v_event, 'payment_status', v_payment.payment_status);
    END IF;

    IF v_new_status = 'paid' THEN
      WITH consumed AS (
        UPDATE public.inventory_reservations
        SET reservation_status = 'consumed', updated_at = now()
        WHERE order_id = v_payment.order_id AND reservation_status = 'active'
        RETURNING variant_id, quantity
      ),
      balance_update AS (
        UPDATE public.inventory_balances b
        SET on_hand_quantity = b.on_hand_quantity - c.quantity,
            reserved_quantity = b.reserved_quantity - c.quantity,
            updated_at = now()
        FROM consumed c
        WHERE b.variant_id = c.variant_id
        RETURNING c.variant_id, c.quantity
      )
      INSERT INTO public.stock_movements (
        variant_id, movement_type, quantity_delta, reference_type, reference_id,
        reason, created_at
      )
      SELECT variant_id, 'sale_confirmed', -quantity, 'order', v_payment.order_id,
             'paid reservation consumed', now()
      FROM balance_update;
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

-- ---------------------------------------------------------------------------
-- 2. FK indexes for remaining justified lookup columns (additive only).
-- ---------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS payment_events_payment_created_idx
  ON public.payment_events (payment_id, received_at DESC);

CREATE INDEX IF NOT EXISTS inventory_reservations_payment_ref_idx
  ON public.inventory_reservations (order_id, reservation_status);

CREATE INDEX IF NOT EXISTS stock_movements_variant_created_idx
  ON public.stock_movements (variant_id, created_at DESC);

-- ---------------------------------------------------------------------------
-- 3. PostGIS system function lock-down (reproducible form of the live fix).
--    Migration 20261220000002 revoked anon/authenticated only; the default
--    PUBLIC EXECUTE grant still let anon/authenticated inherit execute on
--    these PostGIS helpers. Revoke from PUBLIC as well (idempotent).
-- ---------------------------------------------------------------------------
REVOKE EXECUTE ON FUNCTION public.st_estimatedextent(text, text, text, boolean) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.st_estimatedextent(text, text, text) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.st_estimatedextent(text, text) FROM PUBLIC;

-- ---------------------------------------------------------------------------
-- 4. Duplicate registry reconciliation note.
--    The remote registry contains duplicate logical rows for
--    20261218000017 (two timestamps) and fk_index_audit_v2 (two timestamps).
--    No rows are deleted here: migration-history repair requires owner
--    approval and a verified recovery plan (PROJECT_GUIDANCE.md §10.7).
-- ---------------------------------------------------------------------------

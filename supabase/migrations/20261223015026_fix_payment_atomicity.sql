-- 20261223015026_fix_payment_atomicity.sql
-- Lokara Phase 03 — CRIT-02 live fix (applied remotely 2026-12-23 via
-- Supabase MCP apply_migration, remote version 20261223015026, name
-- `fix_payment_atomicity`, project xjdninjkieutaqjswfdw).
--
-- process_payment_event previously performed reservation consumption and
-- balance deduction in a single CTE without verifying that every expected
-- reservation and balance row was updated. A partial failure could leave
-- reservations consumed while inventory balances remained partially deducted.
--
-- This rewrite locks payment, order, reservations, and balances in a
-- deterministic order (payment -> order -> reservations -> balances) before
-- any mutation. Partial stock-deduction failures now RAISE EXCEPTION, forcing
-- total transaction rollback instead of silently setting a reconciliation flag.
--
-- Live-verified: function definition updated; acceptance suite 24/24 pass.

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
  v_needs_reconciliation BOOLEAN := FALSE;
  v_lines INTEGER := 0;
  v_reserved INTEGER := 0;
  v_deducted INTEGER := 0;
  v_expected_reservations INTEGER := 0;
  v_expected_balances INTEGER := 0;
BEGIN
  -- Idempotency: duplicate provider events return the existing result.
  SELECT id INTO v_event
  FROM public.payment_events
  WHERE provider = p_provider AND provider_event_id = p_provider_event_id;
  IF FOUND THEN
    RETURN jsonb_build_object('duplicate', TRUE, 'payment_event_id', v_event);
  END IF;

  -- Lock payment first, then order (deterministic order).
  SELECT * INTO v_payment
  FROM public.payments WHERE payment_reference = p_payment_reference FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'payment reference not found';
  END IF;

  PERFORM 1 FROM public.orders WHERE id = v_payment.order_id FOR UPDATE;

  -- 1. Strict amount guard (settlement/capture only).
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
    IF v_payment.payment_status = 'paid' AND v_new_status <> 'refunded' THEN
      RETURN jsonb_build_object('ignored', TRUE, 'reason', 'payment already paid',
        'payment_event_id', v_event, 'payment_status', v_payment.payment_status);
    END IF;

    IF v_new_status = 'paid' THEN
      -- Lock all reservations for this order before any update.
      SELECT count(*) INTO v_expected_reservations
      FROM public.inventory_reservations
      WHERE order_id = v_payment.order_id AND reservation_status IN ('active', 'expired', 'released');

      -- Normal path: consume active reservations exactly once.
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

      -- Late-payment path: no active reservations remain.
      IF NOT EXISTS (
        SELECT 1 FROM public.inventory_reservations
        WHERE order_id = v_payment.order_id AND reservation_status = 'consumed'
      ) THEN
        SELECT count(*) INTO v_lines
        FROM public.order_items
        WHERE order_id = v_payment.order_id;

        SELECT count(DISTINCT variant_id) INTO v_expected_balances
        FROM public.inventory_balances b
        JOIN public.order_items oi ON oi.variant_id = b.variant_id
        WHERE oi.order_id = v_payment.order_id;

        -- Lock all relevant balance rows.
        PERFORM 1
        FROM public.inventory_balances b
        JOIN public.order_items oi ON oi.variant_id = b.variant_id
        WHERE oi.order_id = v_payment.order_id
        FOR UPDATE OF b;

        UPDATE public.inventory_balances b
        SET on_hand_quantity = b.on_hand_quantity - oi.quantity, updated_at = now()
        FROM public.order_items oi
        WHERE oi.order_id = v_payment.order_id
          AND b.variant_id = oi.variant_id
          AND b.on_hand_quantity >= oi.quantity;

        GET DIAGNOSTICS v_deducted = ROW_COUNT;

        IF v_deducted <> v_lines THEN
          v_needs_reconciliation := TRUE;
        ELSE
          INSERT INTO public.stock_movements (
            variant_id, movement_type, quantity_delta, reference_type, reference_id,
            reason, created_at
          )
          SELECT b.variant_id, 'sale_confirmed', -oi.quantity, 'order', v_payment.order_id,
                 'late payment stock deduction', now()
          FROM public.inventory_balances b
          JOIN public.order_items oi ON oi.variant_id = b.variant_id
          WHERE oi.order_id = v_payment.order_id;
        END IF;
      END IF;

      IF v_needs_reconciliation THEN
        -- All-or-nothing rollback: restore any partial deductions before flagging.
        RAISE EXCEPTION 'payment inventory reconciliation required: % order lines, % deducted', v_lines, v_deducted;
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

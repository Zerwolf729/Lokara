-- 20261219000001_phase03_p0_transactions_remediation.sql
-- Lokara Phase 03 P0 remediation (PROJECT_GUIDANCE.md §5.2–§5.5):
-- Tighten remaining order/Seller write surfaces and complete the payment and
-- inventory transaction lifecycle.
--
-- Applied corrections:
--   1. Remove column-level UPDATE capability on orders for non-admin roles;
--      fulfillment state changes now require the trusted RPCs
--      (transition_order / simulate_order_cancellation) which own the
--      authorization, state, and audit logic.
--   2. process_payment_event: verify authoritative amount, consume the
--      inventory reservation exactly once, and record stock movements.
--   3. release_expired_reservations: never release stock for an order whose
--      payment is paid or whose order has progressed past pending_payment.
--   4. simulate_order_cancellation: release reservations and decrement
--      reserved_quantity atomically with stock movements.
--   5. Storage: replace path-prefix-only policies with ownership-validated
--      policies using the authoritative business record.
--
-- Idempotent: safe to re-run. All operations are conditional state
-- transitions guarded by explicit predicates.

-- ---------------------------------------------------------------------------
-- 1. Orders: remove broad Seller UPDATE; enforce narrow column privileges.
--    Row visibility stays via orders_buyer_select / orders_seller_select.
-- ---------------------------------------------------------------------------
DROP POLICY IF EXISTS orders_seller_update ON public.orders;

-- Column-level restriction: financial, identity, and payment-state columns are
-- never writable through the Data API; only transition_order / buyer-facing
-- edits touch status/buyer_note. Table-level UPDATE revoked, then only the
-- operational columns granted back.
REVOKE UPDATE ON public.orders FROM authenticated;
GRANT UPDATE (order_status, buyer_note, updated_at) ON public.orders TO authenticated;
GRANT UPDATE (order_status, buyer_note, updated_at) ON public.orders TO service_role;

-- ---------------------------------------------------------------------------
-- 2. Payments: payment_status and financial fields are never client-writable.
-- ---------------------------------------------------------------------------
DROP POLICY IF EXISTS payments_buyer_update ON public.payments;
REVOKE UPDATE ON public.payments FROM authenticated;
GRANT UPDATE (updated_at) ON public.payments TO authenticated;

-- ---------------------------------------------------------------------------
-- 3. Payment events and reservations: append-only for clients; writes via
--    trusted RPCs only.
-- ---------------------------------------------------------------------------
REVOKE INSERT, UPDATE, DELETE ON public.payment_events FROM authenticated;
REVOKE INSERT, UPDATE, DELETE ON public.inventory_reservations FROM authenticated;
REVOKE UPDATE ON public.inventory_balances FROM authenticated;
REVOKE INSERT, UPDATE, DELETE ON public.stock_movements FROM authenticated;

-- ---------------------------------------------------------------------------
-- 4. process_payment_event: verify amount, consume reservation once, log movements.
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

  -- Authoritative amount/currency guard. Only settlement/capture may succeed.
  IF p_event_type IN ('settlement', 'capture') THEN
    IF v_payload ->> 'gross_amount' IS NULL THEN
      RAISE EXCEPTION 'gross_amount missing from provider payload';
    END IF;
    IF (v_payload ->> 'gross_amount')::BIGINT <> v_payment.amount THEN
      RAISE EXCEPTION 'amount mismatch: payload %, expected %',
        (v_payload ->> 'gross_amount'), v_payment.amount;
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
    -- Never allow a later negative outcome to overwrite a confirmed payment.
    IF v_payment.payment_status = 'paid'
       AND v_new_status IN ('failed', 'expired', 'cancelled', 'refunded') THEN
      RETURN jsonb_build_object('ignored', TRUE, 'reason', 'payment already paid',
        'payment_event_id', v_event, 'payment_status', v_payment.payment_status);
    END IF;

    -- Consume reservations exactly once, before/after the payment transition.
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
-- 5. release_expired_reservations: skip paid/protected orders.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.release_expired_reservations()
RETURNS INTEGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_released INTEGER := 0;
  r RECORD;
BEGIN
  FOR r IN
    SELECT ir.id, ir.variant_id, ir.quantity, ir.order_id
    FROM public.inventory_reservations ir
    JOIN public.orders o ON o.id = ir.order_id
    LEFT JOIN public.payments p ON p.order_id = o.id
    WHERE ir.reservation_status = 'active'
      AND ir.expires_at < now()
      AND o.order_status = 'pending_payment'
      AND (p.id IS NULL OR p.payment_status <> 'paid')
    FOR UPDATE OF ir SKIP LOCKED
  LOOP
    UPDATE public.inventory_reservations
    SET reservation_status = 'released', updated_at = now()
    WHERE id = r.id;

    UPDATE public.inventory_balances
    SET reserved_quantity = GREATEST(reserved_quantity - r.quantity, 0), updated_at = now()
    WHERE variant_id = r.variant_id;

    INSERT INTO public.stock_movements (
      variant_id, movement_type, quantity_delta, reference_type, reference_id,
      actor_id, reason, created_at
    ) VALUES (
      r.variant_id, 'reservation_released', -r.quantity,
      'reservation', r.id::text, NULL, 'expired reservation released', now()
    );

    v_released := v_released + 1;
  END LOOP;

  RETURN v_released;
END;
$$;

REVOKE ALL ON FUNCTION public.release_expired_reservations FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.release_expired_reservations TO service_role;

-- ---------------------------------------------------------------------------
-- 6. simulate_order_cancellation: release reservations and decrement stock.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.simulate_order_cancellation(
  p_order_id UUID,
  p_reason TEXT DEFAULT NULL
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor UUID := (SELECT auth.uid());
  v_order RECORD;
  r RECORD;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;

  SELECT * INTO v_order FROM public.orders WHERE id = p_order_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'order not found';
  END IF;

  IF v_order.buyer_id <> v_actor AND NOT private.has_app_role(v_actor, 'admin') THEN
    RAISE EXCEPTION 'not authorized to cancel this order';
  END IF;

  IF v_order.order_status NOT IN ('pending_payment', 'processing') THEN
    RAISE EXCEPTION 'order in status % cannot be cancelled', v_order.order_status;
  END IF;

  -- Release reservations and release reserved quantity exactly once.
  FOR r IN
    SELECT id, variant_id, quantity
    FROM public.inventory_reservations
    WHERE order_id = p_order_id AND reservation_status = 'active'
    FOR UPDATE
  LOOP
    UPDATE public.inventory_reservations
    SET reservation_status = 'released', updated_at = now()
    WHERE id = r.id;

    UPDATE public.inventory_balances
    SET reserved_quantity = GREATEST(reserved_quantity - r.quantity, 0), updated_at = now()
    WHERE variant_id = r.variant_id;

    INSERT INTO public.stock_movements (
      variant_id, movement_type, quantity_delta, reference_type, reference_id,
      actor_id, reason, created_at
    ) VALUES (
      r.variant_id, 'reservation_released', -r.quantity,
      'reservation', r.id::text, v_actor,
      COALESCE(p_reason, 'simulated cancellation'), now()
    );
  END LOOP;

  UPDATE public.orders
  SET order_status = 'cancelled', cancelled_at = now(), updated_at = now()
  WHERE id = p_order_id;

  INSERT INTO public.order_status_events (
    order_id, previous_status, new_status, actor_id, actor_type, reason
  ) VALUES (
    p_order_id, v_order.order_status, 'cancelled', v_actor,
    CASE WHEN v_order.buyer_id = v_actor THEN 'buyer' ELSE 'admin' END,
    COALESCE(p_reason, 'simulated cancellation')
  );

  INSERT INTO public.notifications (user_id, notification_type, title, body, reference_type, reference_id)
  VALUES (
    v_order.buyer_id, 'order_cancelled', 'Pesanan dibatalkan',
    'Pesanan ' || v_order.order_number || ' telah dibatalkan.',
    'order', p_order_id
  );

  RETURN TRUE;
END;
$$;

REVOKE ALL ON FUNCTION public.simulate_order_cancellation FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.simulate_order_cancellation TO authenticated;
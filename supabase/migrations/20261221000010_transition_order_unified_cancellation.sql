-- 20261221000010_transition_order_unified_cancellation.sql
-- Phase 03 P0: eliminate cancellation-bypass in transition_order().
--
-- Previously, a buyer could move an order to 'cancelled' through
-- transition_order() WITHOUT releasing inventory reservations, leaving
-- reservations stranded and reserved_quantity inflated. Now every
-- cancellation path routes through public.simulate_order_cancellation(),
-- which releases reservations, decrements the reserved counter exactly once,
-- records a stock movement and a status event atomically.

CREATE OR REPLACE FUNCTION public.transition_order(
  p_order_id uuid,
  p_target_status text,
  p_reason text DEFAULT NULL::text
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor UUID := (SELECT auth.uid());
  v_order RECORD;
  v_payment_paid BOOLEAN;
  v_allowed TEXT[];
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;

  SELECT * INTO v_order FROM public.orders WHERE id = p_order_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'order not found';
  END IF;

  SELECT EXISTS (
    SELECT 1 FROM public.payments
    WHERE order_id = p_order_id AND payment_status IN ('paid', 'refunded')
  ) INTO v_payment_paid;

  IF v_order.buyer_id = v_actor THEN
    v_allowed := ARRAY['pending_payment', 'cancelled'];
  ELSIF private.can_manage_store(v_actor, v_order.store_id) THEN
    v_allowed := ARRAY['processing', 'ready_to_ship', 'shipped', 'delivered'];
  ELSIF private.has_app_role(v_actor, 'admin') THEN
    v_allowed := ARRAY['pending_payment','processing','ready_to_ship','shipped','delivered','cancelled'];
  ELSE
    RAISE EXCEPTION 'not authorized to transition this order';
  END IF;

  IF NOT (p_target_status = ANY(v_allowed)) THEN
    RAISE EXCEPTION 'transition % not permitted for this actor', p_target_status;
  END IF;

  -- Cancellation must release inventory reservations atomically.
  IF p_target_status = 'cancelled' THEN
    IF v_order.order_status = 'cancelled' THEN RETURN TRUE; END IF;
    RETURN public.simulate_order_cancellation(p_order_id, p_reason);
  END IF;

  -- Seller may not move an unpaid order into fulfillment.
  IF v_order.buyer_id <> v_actor
     AND NOT private.has_app_role(v_actor, 'admin')
     AND p_target_status IN ('processing', 'ready_to_ship', 'shipped', 'delivered')
     AND NOT v_payment_paid THEN
    RAISE EXCEPTION 'order is not paid; payment must be confirmed before fulfillment';
  END IF;

  IF NOT (
    (v_order.order_status = 'pending_payment' AND p_target_status = 'processing') OR
    (v_order.order_status = 'processing' AND p_target_status = 'ready_to_ship') OR
    (v_order.order_status = 'ready_to_ship' AND p_target_status = 'shipped') OR
    (v_order.order_status = 'shipped' AND p_target_status = 'delivered')
  ) THEN
    RAISE EXCEPTION 'invalid lifecycle transition % -> %', v_order.order_status, p_target_status;
  END IF;

  UPDATE public.orders SET
    order_status = p_target_status,
    completed_at = CASE WHEN p_target_status = 'delivered' THEN now() ELSE completed_at END,
    updated_at = now()
  WHERE id = p_order_id;

  INSERT INTO public.order_status_events (
    order_id, previous_status, new_status, actor_id, actor_type, reason
  ) VALUES (
    p_order_id,
    v_order.order_status,
    p_target_status,
    v_actor,
    CASE
      WHEN v_order.buyer_id = v_actor THEN 'buyer'
      WHEN private.has_app_role(v_actor, 'admin') THEN 'admin'
      ELSE 'seller'
    END,
    p_reason
  );

  RETURN TRUE;
END;
$$;

REVOKE ALL ON FUNCTION public.transition_order FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.transition_order TO authenticated;

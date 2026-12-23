-- 20261221000002_final_security_and_cancellation_fix.sql
-- Lokara Final Security & Cancellation Fix
-- 1. Tighten product_options and product_option_values public SELECT to require active/approved products.
-- 2. Restrict simulate_order_cancellation: buyers can only cancel pending_payment orders (or processing if unpaid), preventing cancellation of paid orders.

DROP POLICY IF EXISTS product_options_public_select ON public.product_options;
CREATE POLICY product_options_public_select ON public.product_options
  FOR SELECT TO anon, authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.products p
      WHERE p.id = product_id
        AND p.product_status = 'active'
        AND p.moderation_status = 'approved'
    )
  );

DROP POLICY IF EXISTS product_option_values_public_select ON public.product_option_values;
CREATE POLICY product_option_values_public_select ON public.product_option_values
  FOR SELECT TO anon, authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.product_options po
      JOIN public.products p ON po.product_id = p.id
      WHERE po.id = option_id
        AND p.product_status = 'active'
        AND p.moderation_status = 'approved'
    )
  );

-- Tighten simulate_order_cancellation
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
  v_payment RECORD;
  r RECORD;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;

  SELECT * INTO v_order FROM public.orders WHERE id = p_order_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'order not found';
  END IF;

  SELECT * INTO v_payment FROM public.payments WHERE order_id = p_order_id;
  IF v_payment.payment_status = 'paid' AND NOT private.has_app_role(v_actor, 'admin') THEN
    RAISE EXCEPTION 'cannot cancel a paid order directly; request a refund instead';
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

-- 20261218000021_security_definer_trusted_functions.sql
-- Lokara P0 remediation (PROJECT_GUIDANCE.md §6.1/§6.2): conversion phase.
-- Convert every trusted transaction RPC from SECURITY INVOKER to SECURITY DEFINER
-- (search_path = '') so writes to orders/order_items/payments/payment_events/
-- inventory_reservations no longer need client-side permissive INSERT/UPDATE policies.
-- Ownership, lifecycle, idempotency and totals are still validated inside each body.
-- Combined with 20261218000018/00020 this removes all client write access to these tables.

-- ---------------------------------------------------------------------------
-- checkout: create_order_from_cart  (public create_order_from_cart delegates to private inner)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.create_order_from_cart(
  p_cart_id UUID,
  p_idempotency_key TEXT,
  p_address_id UUID,
  p_shipping_option_id UUID,
  p_buyer_note TEXT DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_buyer UUID := (SELECT auth.uid());
  v_store UUID;
  v_order UUID;
  v_now TIMESTAMPTZ := now();
  v_subtotal BIGINT := 0;
  v_shipping BIGINT := 0;
  v_total BIGINT := 0;
  v_item RECORD;
  v_avail INTEGER;
BEGIN
  IF v_buyer IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;
  IF p_idempotency_key IS NULL OR char_length(p_idempotency_key) = 0 THEN
    RAISE EXCEPTION 'idempotency_key required';
  END IF;

  SELECT id INTO v_order
  FROM public.orders
  WHERE buyer_id = v_buyer AND idempotency_key = p_idempotency_key
  LIMIT 1;
  IF v_order IS NOT NULL THEN
    RETURN v_order;
  END IF;

  SELECT c.store_id INTO v_store
  FROM public.carts c
  WHERE c.id = p_cart_id AND c.user_id = v_buyer AND c.cart_status = 'active'
  FOR UPDATE;
  IF v_store IS NULL THEN
    RAISE EXCEPTION 'cart not found, not owned, or not active';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.cart_items WHERE cart_id = p_cart_id) THEN
    RAISE EXCEPTION 'cart is empty';
  END IF;

  IF EXISTS (
    SELECT 1
    FROM public.cart_items ci
    JOIN public.product_variants pv ON ci.variant_id = pv.id
    JOIN public.products p ON pv.product_id = p.id
    WHERE ci.cart_id = p_cart_id AND p.store_id <> v_store
  ) THEN
    RAISE EXCEPTION 'cart contains items from multiple stores';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.stores s
    WHERE s.id = v_store AND s.store_status = 'active' AND s.verification_status = 'verified'
  ) THEN
    RAISE EXCEPTION 'store is not active or not verified';
  END IF;

  FOR v_item IN
    SELECT
      ci.variant_id,
      ci.quantity,
      pv.price_amount,
      pv.variant_status,
      p.product_status,
      p.moderation_status
    FROM public.cart_items ci
    JOIN public.product_variants pv ON ci.variant_id = pv.id
    JOIN public.products p ON pv.product_id = p.id
    WHERE ci.cart_id = p_cart_id
    ORDER BY ci.variant_id ASC
  LOOP
    IF v_item.product_status <> 'active' OR v_item.moderation_status <> 'approved' THEN
      RAISE EXCEPTION 'product is not purchasable';
    END IF;
    IF v_item.variant_status <> 'active' THEN
      RAISE EXCEPTION 'variant is not purchasable';
    END IF;
    IF v_item.quantity <= 0 THEN
      RAISE EXCEPTION 'invalid quantity';
    END IF;

    SELECT (b.on_hand_quantity - b.reserved_quantity) INTO v_avail
    FROM public.inventory_balances b
    WHERE b.variant_id = v_item.variant_id
    FOR UPDATE;
    IF v_avail IS NULL OR v_avail < v_item.quantity THEN
      RAISE EXCEPTION 'insufficient stock';
    END IF;

    v_subtotal := v_subtotal + (v_item.quantity * v_item.price_amount);
  END LOOP;

  IF p_address_id IS NOT NULL THEN
    IF NOT EXISTS (
      SELECT 1 FROM public.addresses a
      WHERE a.id = p_address_id AND a.user_id = v_buyer
    ) THEN
      RAISE EXCEPTION 'address not found or does not belong to buyer';
    END IF;
  END IF;

  IF p_shipping_option_id IS NOT NULL THEN
    SELECT fee_amount INTO v_shipping
    FROM public.shipping_options so
    WHERE so.id = p_shipping_option_id AND so.store_id = v_store AND so.is_active = true;
    IF v_shipping IS NULL THEN
      RAISE EXCEPTION 'shipping option not found or inactive';
    END IF;
  ELSE
    RAISE EXCEPTION 'shipping option required';
  END IF;

  v_total := v_subtotal + v_shipping;

  INSERT INTO public.orders (
    order_number, buyer_id, store_id, order_status, currency,
    subtotal_amount, shipping_amount, discount_amount, total_amount,
    idempotency_key, address_snapshot, shipping_snapshot, buyer_note, created_at, updated_at
  )
  VALUES (
    'LR' || to_char(v_now, 'YYYYMMDDHH24MISS') || '-' ||
      substr(replace(gen_random_uuid()::text, '-', ''), 1, 10),
    v_buyer, v_store, 'pending_payment', 'IDR',
    v_subtotal, v_shipping, 0, v_total,
    p_idempotency_key,
    (SELECT to_jsonb(a.*) FROM public.addresses a WHERE a.id = p_address_id),
    (SELECT to_jsonb(so.*) FROM public.shipping_options so WHERE so.id = p_shipping_option_id),
    p_buyer_note,
    v_now, v_now
  )
  RETURNING id INTO v_order;

  INSERT INTO public.order_items (
    order_id, product_id, variant_id, product_name_snapshot,
    variant_name_snapshot, sku_snapshot, unit_price_amount, quantity,
    line_subtotal, line_total
  )
  SELECT
    v_order, p.id, ci.variant_id, p.name, pv.variant_name, pv.sku,
    pv.price_amount, ci.quantity,
    ci.quantity * pv.price_amount, ci.quantity * pv.price_amount
  FROM public.cart_items ci
  JOIN public.product_variants pv ON ci.variant_id = pv.id
  JOIN public.products p ON pv.product_id = p.id
  WHERE ci.cart_id = p_cart_id;

  FOR v_item IN
    SELECT variant_id, quantity FROM public.cart_items WHERE cart_id = p_cart_id
  LOOP
    INSERT INTO public.inventory_reservations (
      variant_id, order_id, quantity, reservation_status, expires_at
    )
    VALUES (v_item.variant_id, v_order, v_item.quantity, 'active', v_now + interval '30 minutes');

    UPDATE public.inventory_balances
    SET reserved_quantity = reserved_quantity + v_item.quantity, updated_at = v_now
    WHERE variant_id = v_item.variant_id;

    INSERT INTO public.stock_movements (
      variant_id, movement_type, quantity_delta, reference_type, reference_id,
      actor_id, reason, created_at
    )
    VALUES (
      v_item.variant_id, 'reservation_created', -v_item.quantity,
      'order', v_order, v_buyer,
      'checkout reservation', v_now
    );
  END LOOP;

  INSERT INTO public.order_status_events (
    order_id, previous_status, new_status, actor_type, actor_id, reason
  )
  VALUES (
    v_order, NULL, 'pending_payment', 'buyer', v_buyer, 'order created'
  );

  UPDATE public.carts
  SET cart_status = 'converted', updated_at = v_now
  WHERE id = p_cart_id;

  RETURN v_order;
EXCEPTION
  WHEN unique_violation THEN
    SELECT id INTO v_order
    FROM public.orders
    WHERE buyer_id = v_buyer AND idempotency_key = p_idempotency_key
    LIMIT 1;
    IF v_order IS NOT NULL THEN
      RETURN v_order;
    END IF;
    RAISE;
END;
$$;

REVOKE ALL ON FUNCTION public.create_order_from_cart FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.create_order_from_cart TO authenticated;

-- ---------------------------------------------------------------------------
-- payment initiation: initiate_payment
-- ---------------------------------------------------------------------------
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

  SELECT * INTO v_order FROM public.orders
  WHERE id = p_order_id AND buyer_id = v_buyer;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'order not found or not owned by buyer';
  END IF;
  IF v_order.order_status <> 'pending_payment' THEN
    RAISE EXCEPTION 'order is not awaiting payment';
  END IF;

  v_key := COALESCE(p_idempotency_key, 'init:' || p_order_id::text);

  SELECT * INTO v_payment
  FROM public.payments
  WHERE order_id = p_order_id
  ORDER BY created_at DESC
  LIMIT 1;

  IF NOT FOUND THEN
    INSERT INTO public.payments (
      order_id, payment_reference, provider, payment_status,
      amount, currency, expired_at
    ) VALUES (
      p_order_id,
      'PAY-' || v_order.order_number || '-' || substr(gen_random_uuid()::text, 1, 8),
      p_provider,
      'pending',
      v_order.total_amount,
      v_order.currency,
      now() + interval '1 hour'
    )
    RETURNING * INTO v_payment;
  END IF;

  RETURN QUERY SELECT v_payment.id, v_payment.payment_reference, v_payment.amount, v_payment.currency;
END;
$$;

REVOKE ALL ON FUNCTION public.initiate_payment FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.initiate_payment TO authenticated;

-- ---------------------------------------------------------------------------
-- webhook event processing: process_payment_event (service role only)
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
    UPDATE public.payments SET
      payment_status = v_new_status,
      paid_at = CASE WHEN v_new_status = 'paid' then now() ELSE paid_at END,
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
-- lifecycle transitions and admin operations (also DEFINER: they write
-- orders/order_status_events/inventory_reservations/refunds/admin_audit_logs)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.transition_order(
  p_order_id UUID,
  p_target_status TEXT,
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
  v_allowed TEXT[];
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;

  SELECT * INTO v_order FROM public.orders WHERE id = p_order_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'order not found';
  END IF;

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

  IF NOT (
    (v_order.order_status = 'pending_payment' AND p_target_status IN ('cancelled', 'processing')) OR
    (v_order.order_status = 'processing' AND p_target_status IN ('ready_to_ship', 'cancelled')) OR
    (v_order.order_status = 'ready_to_ship' AND p_target_status IN ('shipped', 'cancelled')) OR
    (v_order.order_status = 'shipped' AND p_target_status = 'delivered')
  ) THEN
    RAISE EXCEPTION 'invalid lifecycle transition % -> %', v_order.order_status, p_target_status;
  END IF;

  UPDATE public.orders SET
    order_status = p_target_status,
    cancelled_at = CASE WHEN p_target_status = 'cancelled' THEN now() ELSE cancelled_at END,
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

  UPDATE public.inventory_reservations
  SET reservation_status = 'released', updated_at = now()
  WHERE order_id = p_order_id AND reservation_status = 'active';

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
BEGIN
  IF v_admin IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;
  IF NOT private.has_app_role(v_admin, 'admin') THEN
    RAISE EXCEPTION 'admin role required';
  END IF;

  SELECT * INTO v_order FROM public.orders WHERE id = p_order_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'order not found';
  END IF;

  SELECT * INTO v_payment FROM public.payments
  WHERE order_id = p_order_id AND payment_status = 'paid'
  ORDER BY created_at DESC LIMIT 1;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'no paid payment for this order';
  END IF;

  IF p_refund_amount <= 0 OR p_refund_amount > v_payment.amount THEN
    RAISE EXCEPTION 'refund amount must be positive and not exceed the paid amount';
  END IF;

  SELECT id INTO v_refund FROM public.refunds
  WHERE payment_id = v_payment.id AND refund_status = 'processed_simulated'
    AND refund_amount = v_payment.amount;
  IF FOUND THEN
    RETURN v_refund;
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

CREATE OR REPLACE FUNCTION public.verify_store(
  p_store_id UUID,
  p_decision TEXT,
  p_reason TEXT DEFAULT NULL
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_admin UUID := (SELECT auth.uid());
  v_store RECORD;
  v_verification UUID;
  v_target_status TEXT;
BEGIN
  IF v_admin IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;
  IF NOT private.has_app_role(v_admin, 'admin') THEN
    RAISE EXCEPTION 'admin role required';
  END IF;
  IF p_decision NOT IN ('approved', 'rejected', 'resubmission_required') THEN
    RAISE EXCEPTION 'invalid decision';
  END IF;

  SELECT * INTO v_store FROM public.stores WHERE id = p_store_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'store not found';
  END IF;

  SELECT id INTO v_verification FROM public.store_verifications
  WHERE store_id = p_store_id ORDER BY created_at DESC LIMIT 1;

  v_target_status := CASE p_decision
    WHEN 'approved' THEN 'active'
    ELSE 'draft'
  END;

  UPDATE public.stores SET
    verification_status = CASE p_decision WHEN 'approved' THEN 'verified' ELSE 'rejected' END,
    store_status = v_target_status,
    updated_at = now()
  WHERE id = p_store_id;

  IF v_verification IS NOT NULL THEN
    UPDATE public.store_verifications SET
      verification_status = CASE p_decision
        WHEN 'approved' THEN 'approved'
        WHEN 'rejected' THEN 'rejected'
        ELSE 'resubmission_required'
      END,
      reviewer_id = v_admin,
      reviewed_at = now(),
      rejection_reason = CASE WHEN p_decision = 'rejected' THEN p_reason ELSE NULL END,
      updated_at = now()
    WHERE id = v_verification;
  END IF;

  INSERT INTO public.admin_audit_logs (
    admin_id, action_type, target_type, target_id, reason
  ) VALUES (
    v_admin, 'verify_store', 'store', p_store_id,
    format('decision=%s reason=%s', p_decision, COALESCE(p_reason, ''))
  );

  INSERT INTO public.notifications (user_id, notification_type, title, body, reference_type, reference_id)
  VALUES (
    v_store.owner_id, 'store_verification', 'Verifikasi toko diperbarui',
    'Keputusan verifikasi toko Anda: ' || p_decision || '.',
    'store', p_store_id
  );

  RETURN TRUE;
END;
$$;

REVOKE ALL ON FUNCTION public.verify_store FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.verify_store TO authenticated;

CREATE OR REPLACE FUNCTION public.publish_product(
  p_product_id UUID
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor UUID := (SELECT auth.uid());
  v_product RECORD;
  v_store RECORD;
  v_variant_count INTEGER;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;

  SELECT * INTO v_product FROM public.products WHERE id = p_product_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'product not found';
  END IF;

  IF NOT private.can_manage_store(v_actor, v_product.store_id) THEN
    RAISE EXCEPTION 'not authorized to publish products for this store';
  END IF;

  SELECT * INTO v_store FROM public.stores WHERE id = v_product.store_id;
  IF v_store.store_status <> 'active' OR v_store.verification_status <> 'verified' THEN
    RAISE EXCEPTION 'store must be active and verified to publish products';
  END IF;

  SELECT count(*) INTO v_variant_count FROM public.product_variants
  WHERE product_id = p_product_id AND variant_status = 'active';
  IF v_variant_count = 0 THEN
    RAISE EXCEPTION 'product must have at least one active variant';
  END IF;

  UPDATE public.products SET
    product_status = 'active',
    updated_at = now()
  WHERE id = p_product_id;

  RETURN TRUE;
END;
$$;

REVOKE ALL ON FUNCTION public.publish_product FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.publish_product TO authenticated;

CREATE OR REPLACE FUNCTION public.create_review(
  p_order_item_id UUID,
  p_rating SMALLINT,
  p_body TEXT DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_buyer UUID := (SELECT auth.uid());
  v_item RECORD;
  v_review UUID;
BEGIN
  IF v_buyer IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;
  IF p_rating NOT BETWEEN 1 AND 5 THEN
    RAISE EXCEPTION 'rating must be between 1 and 5';
  END IF;

  SELECT oi.*, o.buyer_id, o.order_status
  INTO v_item
  FROM public.order_items oi
  JOIN public.orders o ON o.id = oi.order_id
  WHERE oi.id = p_order_item_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'order item not found';
  END IF;

  IF v_item.buyer_id <> v_buyer THEN
    RAISE EXCEPTION 'order does not belong to buyer';
  END IF;
  IF v_item.order_status <> 'delivered' THEN
    RAISE EXCEPTION 'review requires a delivered order';
  END IF;

  SELECT id INTO v_review FROM public.reviews
  WHERE buyer_id = v_buyer AND product_id = v_item.product_id;
  IF FOUND THEN
    RAISE EXCEPTION 'review already exists for this product';
  END IF;

  INSERT INTO public.reviews (
    buyer_id, order_id, order_item_id, product_id, rating, body
  ) VALUES (
    v_buyer, v_item.order_id, p_order_item_id, v_item.product_id, p_rating, p_body
  )
  RETURNING id INTO v_review;

  RETURN v_review;
END;
$$;

REVOKE ALL ON FUNCTION public.create_review FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_review TO authenticated;

-- ---------------------------------------------------------------------------
-- adjust_inventory: seller/admin stock write with audit, DEFINER
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.adjust_inventory(
  p_variant UUID,
  p_quantity_delta INTEGER,
  p_reason TEXT,
  p_order_id UUID DEFAULT NULL
)
RETURNS INTEGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor UUID := (SELECT auth.uid());
  v_current INTEGER;
  v_new INTEGER;
  v_reference_type TEXT;
  v_reference_id UUID;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;

  IF p_quantity_delta = 0 THEN
    RAISE EXCEPTION 'quantity delta must not be zero';
  END IF;

  IF p_reason IS NULL OR char_length(trim(p_reason)) = 0 THEN
    RAISE EXCEPTION 'reason required';
  END IF;

  IF NOT (
    private.has_app_role(v_actor, 'admin')
    OR EXISTS (
      SELECT 1 FROM public.product_variants pv
      JOIN public.products p ON p.id = pv.product_id
      WHERE pv.id = p_variant AND private.can_manage_store(v_actor, p.store_id)
    )
  ) THEN
    RAISE EXCEPTION 'not authorized to adjust inventory for this variant';
  END IF;

  SELECT b.on_hand_quantity
  INTO v_current
  FROM public.inventory_balances b
  WHERE b.variant_id = p_variant
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'inventory balance not found for variant';
  END IF;

  v_new := v_current + p_quantity_delta;
  IF v_new < 0 THEN
    RAISE EXCEPTION 'insufficient stock for adjustment';
  END IF;

  UPDATE public.inventory_balances
  SET on_hand_quantity = v_new, updated_at = now()
  WHERE variant_id = p_variant;

  IF p_order_id IS NOT NULL THEN
    v_reference_type := 'order';
    v_reference_id := p_order_id;
  ELSE
    v_reference_type := 'manual_adjustment';
  END IF;

  INSERT INTO public.stock_movements (
    variant_id, movement_type, quantity_delta,
    reference_type, reference_id, actor_id, reason
  ) VALUES (
    p_variant,
    CASE WHEN p_quantity_delta > 0 THEN 'initial_stock' ELSE 'manual_adjustment' END,
    p_quantity_delta,
    v_reference_type,
    v_reference_id,
    v_actor,
    p_reason
  );

  RETURN v_new;
END;
$$;

REVOKE ALL ON FUNCTION public.adjust_inventory FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.adjust_inventory TO authenticated;

-- ---------------------------------------------------------------------------
-- reservation expiry sweeper: DEFINER (system job, no caller identity)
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
    SELECT id, variant_id, quantity, order_id
    FROM public.inventory_reservations
    WHERE reservation_status = 'active' AND expires_at < now()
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
      'reservation', r.id::text, NULL, 'expired reservation released', now()
    );

    v_released := v_released + 1;
  END LOOP;

  RETURN v_released;
END;
$$;

REVOKE ALL ON FUNCTION public.release_expired_reservations FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.release_expired_reservations TO service_role;
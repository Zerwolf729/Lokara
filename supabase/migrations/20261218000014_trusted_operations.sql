-- 14_trusted_operations.sql
-- Lokara Phase 03 follow-up: remaining trusted operations from spec §10.2.
-- Implements B (initiate_payment), C (process_payment_event), D (transition_order),
-- G (simulate_order_cancellation), H (simulate_refund), I (verify_store),
-- J (publish_product), K (create_review).
-- All functions SECURITY INVOKER with search_path = '' unless noted.
-- Authorization is validated inside each function; the client never supplies
-- an actor identity (auth.uid() is authoritative).

-- ---------------------------------------------------------------------------
-- D. transition_order — validated lifecycle transitions with append-only events
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.transition_order(
  p_order_id UUID,
  p_target_status TEXT,
  p_reason TEXT DEFAULT NULL
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY INVOKER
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

  -- Buyer may cancel own order while awaiting payment.
  IF v_order.buyer_id = v_actor THEN
    v_allowed := ARRAY['pending_payment', 'cancelled'];
  -- Seller may advance fulfillment for managed stores.
  ELSIF private.can_manage_store(v_actor, v_order.store_id) THEN
    v_allowed := ARRAY['processing', 'ready_to_ship', 'shipped', 'delivered'];
  -- Admin may do anything.
  ELSIF private.has_app_role(v_actor, 'admin') THEN
    v_allowed := ARRAY['pending_payment','processing','ready_to_ship','shipped','delivered','cancelled'];
  ELSE
    RAISE EXCEPTION 'not authorized to transition this order';
  END IF;

  IF NOT (p_target_status = ANY(v_allowed)) THEN
    RAISE EXCEPTION 'transition % not permitted for this actor', p_target_status;
  END IF;

  -- Lifecycle matrix (canonical Phase 02 order lifecycle).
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

REVOKE EXECUTE ON FUNCTION public.transition_order FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.transition_order TO authenticated;

-- ---------------------------------------------------------------------------
-- C. process_payment_event — deduplicated provider event processing
-- Called only by the trusted webhook Edge Function (service role) after
-- external signature verification.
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
SECURITY INVOKER
SET search_path = ''
AS $$
DECLARE
  v_payment RECORD;
  v_new_status TEXT;
  v_event UUID;
BEGIN
  -- Idempotency: duplicate provider events return the existing result.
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

  INSERT INTO public.payment_events (
    payment_id, provider, provider_event_id, event_type, payload
  ) VALUES (
    v_payment.id, p_provider, p_provider_event_id, p_event_type, p_payload
  )
  RETURNING id INTO v_event;

  -- Map provider event to payment status transition.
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
      paid_at = CASE WHEN v_new_status = 'paid' THEN now() ELSE paid_at END,
      updated_at = now()
    WHERE id = v_payment.id;

    -- Order transitions on payment outcome.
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

REVOKE EXECUTE ON FUNCTION public.process_payment_event FROM PUBLIC;
-- Executed by the webhook Edge Function with the service role; not granted to anon/authenticated.

-- ---------------------------------------------------------------------------
-- B. initiate_payment — creates the Payment record and attempt idempotently.
-- The Midtrans Snap call itself happens in the Edge Function; this validates
-- order ownership and lifecycle, returns the payment reference to the caller.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.initiate_payment(
  p_order_id UUID,
  p_provider TEXT DEFAULT 'midtrans',
  p_idempotency_key TEXT DEFAULT NULL
)
RETURNS TABLE (payment_id UUID, payment_reference TEXT, amount BIGINT, currency TEXT)
LANGUAGE plpgsql
SECURITY INVOKER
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

  -- Idempotency: existing pending payment for this order is reused.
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

REVOKE EXECUTE ON FUNCTION public.initiate_payment FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.initiate_payment TO authenticated;

-- ---------------------------------------------------------------------------
-- G. simulate_order_cancellation — buyer/admin cancel with reservation release
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.simulate_order_cancellation(
  p_order_id UUID,
  p_reason TEXT DEFAULT NULL
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY INVOKER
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

  -- Release active inventory reservations for this order.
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

REVOKE EXECUTE ON FUNCTION public.simulate_order_cancellation FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.simulate_order_cancellation TO authenticated;

-- ---------------------------------------------------------------------------
-- H. simulate_refund — admin-only simulation, no real money transfer
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.simulate_refund(
  p_order_id UUID,
  p_refund_amount BIGINT,
  p_reason TEXT DEFAULT NULL,
  p_return_request_id UUID DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY INVOKER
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

  -- Prevent duplicate full-refund simulation for the same payment.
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

REVOKE EXECUTE ON FUNCTION public.simulate_refund FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.simulate_refund TO authenticated;

-- ---------------------------------------------------------------------------
-- I. verify_store — admin verification decision with audit + notification
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.verify_store(
  p_store_id UUID,
  p_decision TEXT,
  p_reason TEXT DEFAULT NULL
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY INVOKER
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

REVOKE EXECUTE ON FUNCTION public.verify_store FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.verify_store TO authenticated;

-- ---------------------------------------------------------------------------
-- J. publish_product — trusted publish with store/variant validation
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.publish_product(
  p_product_id UUID
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY INVOKER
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

REVOKE EXECUTE ON FUNCTION public.publish_product FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.publish_product TO authenticated;

-- ---------------------------------------------------------------------------
-- K. create_review — eligible delivered purchase, one review per buyer/product
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.create_review(
  p_order_item_id UUID,
  p_rating SMALLINT,
  p_body TEXT DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY INVOKER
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

  -- One review per buyer per product (spec: canonical MVP rule).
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

REVOKE EXECUTE ON FUNCTION public.create_review FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.create_review TO authenticated;

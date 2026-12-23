-- 12_order_financial_fix.sql
-- Lokara Phase 03 follow-up: calculate authoritative order totals + items
-- based on cart_items/product_variants instead of seeding zeros.

CREATE OR REPLACE FUNCTION public.create_order_from_cart(
  p_cart_id UUID,
  p_idempotency_key TEXT,
  p_address_id UUID,
  p_shipping_option_id UUID,
  p_buyer_note TEXT DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
DECLARE
  v_buyer UUID := (SELECT auth.uid());
  v_store UUID;
  v_order UUID;
  v_now TIMESTAMPTZ := now();
  v_subtotal BIGINT := 0;
  v_shipping BIGINT := 0;
BEGIN
  IF v_buyer IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;

  -- 1. Idempotency check
  SELECT id INTO v_order
  FROM public.orders
  WHERE buyer_id = v_buyer AND idempotency_key = p_idempotency_key
  LIMIT 1;
  IF v_order IS NOT NULL THEN RETURN v_order; END IF;

  -- 2. Lock cart and validate store
  SELECT c.store_id INTO v_store
  FROM public.carts c
  WHERE c.id = p_cart_id AND c.user_id = v_buyer AND c.cart_status = 'active'
  FOR UPDATE;
  IF v_store IS NULL THEN RAISE EXCEPTION 'cart not found or not active'; END IF;

  -- 3. Calculate financial data
  SELECT COALESCE(SUM(ci.quantity * pv.price_amount), 0) INTO v_subtotal
  FROM public.cart_items ci
  JOIN public.product_variants pv ON ci.variant_id = pv.id
  WHERE ci.cart_id = p_cart_id;

  SELECT fee_amount INTO v_shipping
  FROM public.shipping_options
  WHERE id = p_shipping_option_id AND store_id = v_store;

  -- 4. Create Order
  INSERT INTO public.orders (
    order_number, buyer_id, store_id, order_status, currency,
    subtotal_amount, shipping_amount, total_amount,
    idempotency_key, address_snapshot, shipping_snapshot, buyer_note, created_at
  )
  VALUES (
    ('LR' || v_now::date || substr(gen_random_uuid()::text, 1, 8))::text,
    v_buyer, v_store, 'pending_payment', 'IDR',
    v_subtotal, v_shipping, v_subtotal + v_shipping,
    p_idempotency_key,
    jsonb_build_object('address_id', p_address_id),
    jsonb_build_object('shipping_option_id', p_shipping_option_id),
    p_buyer_note,
    v_now
  )
  RETURNING id INTO v_order;

  -- 5. Create OrderItems
  INSERT INTO public.order_items (
    order_id, product_id, variant_id, product_name_snapshot,
    variant_name_snapshot, unit_price_amount, quantity, line_subtotal, line_total
  )
  SELECT
    v_order, p.id, ci.variant_id, p.name,
    pv.variant_name, pv.price_amount, ci.quantity,
    ci.quantity * pv.price_amount, ci.quantity * pv.price_amount
  FROM public.cart_items ci
  JOIN public.product_variants pv ON ci.variant_id = pv.id
  JOIN public.products p ON pv.product_id = p.id
  WHERE ci.cart_id = p_cart_id;

  -- 6. Finalize
  UPDATE public.carts SET cart_status = 'converted', updated_at = v_now WHERE id = p_cart_id;

  RETURN v_order;
END;
$$;

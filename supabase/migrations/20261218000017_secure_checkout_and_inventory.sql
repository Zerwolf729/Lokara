-- 20261218000017_secure_checkout_and_inventory.sql
-- Lokara P0 remediation (PROJECT_GUIDANCE.md §6.1): rebuild
-- create_order_from_cart as one trusted, atomic checkout transaction.
--
-- Enforces, in a single transaction, with full rollback on any failure:
--   1.  Buyer identity from auth.uid()
--   2.  Cart ownership + active state (row lock)
--   3.  Empty cart rejection
--   4.  One-store checkout (all variants in one store)
--   5.  Store active + verified
--   6.  Product/variant status + moderation
--   7.  Price revalidation from current variant prices
--   8.  Inventory locking in deterministic variant order + availability check
--   9.  Address ownership + shipping option active validation
--   10. Authoritative subtotal/shipping/total
--   11. Immutable Order + OrderItem snapshots
--   12. InventoryReservation rows + reserved_quantity update + StockMovement
--   13. Initial order_status_events entry
--   14. Concurrent-safe idempotency (unique index fallback)
--   15. Cart conversion only after all steps succeed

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

  -- 1. Idempotency: return original result for duplicate submissions
  SELECT id INTO v_order
  FROM public.orders
  WHERE buyer_id = v_buyer AND idempotency_key = p_idempotency_key
  LIMIT 1;
  IF v_order IS NOT NULL THEN
    RETURN v_order;
  END IF;

  -- 2. Lock cart, validate ownership + active state
  SELECT c.store_id INTO v_store
  FROM public.carts c
  WHERE c.id = p_cart_id AND c.user_id = v_buyer AND c.cart_status = 'active'
  FOR UPDATE;
  IF v_store IS NULL THEN
    RAISE EXCEPTION 'cart not found, not owned, or not active';
  END IF;

  -- 3. Empty cart rejection
  IF NOT EXISTS (SELECT 1 FROM public.cart_items WHERE cart_id = p_cart_id) THEN
    RAISE EXCEPTION 'cart is empty';
  END IF;

  -- 4. One-store checkout: every cart item must belong to the cart's store
  IF EXISTS (
    SELECT 1
    FROM public.cart_items ci
    JOIN public.product_variants pv ON ci.variant_id = pv.id
    JOIN public.products p ON pv.product_id = p.id
    WHERE ci.cart_id = p_cart_id AND p.store_id <> v_store
  ) THEN
    RAISE EXCEPTION 'cart contains items from multiple stores';
  END IF;

  -- 5. Store must be active and verified
  IF NOT EXISTS (
    SELECT 1
    FROM public.stores s
    WHERE s.id = v_store AND s.store_status = 'active' AND s.verification_status = 'verified'
  ) THEN
    RAISE EXCEPTION 'store is not active or not verified';
  END IF;

  -- 6. + 7. + 8. Validate items, revalidate prices, lock and check stock
  --   (lock inventory rows in deterministic variant_id order)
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
      RAISE EXCEPTION 'product % is not purchasable', v_item.variant_id;
    END IF;
    IF v_item.variant_status <> 'active' THEN
      RAISE EXCEPTION 'variant % is not purchasable', v_item.variant_id;
    END IF;
    IF v_item.quantity <= 0 THEN
      RAISE EXCEPTION 'invalid quantity for variant %', v_item.variant_id;
    END IF;

    -- lock balance row (deterministic order set by ORDER BY above)
    SELECT (b.on_hand_quantity - b.reserved_quantity) INTO v_avail
    FROM public.inventory_balances b
    WHERE b.variant_id = v_item.variant_id
    FOR UPDATE;
    IF v_avail IS NULL THEN
      RAISE EXCEPTION 'no inventory balance for variant %', v_item.variant_id;
    END IF;
    IF v_avail < v_item.quantity THEN
      RAISE EXCEPTION 'insufficient stock for variant % (available %, requested %)',
        v_item.variant_id, v_avail, v_item.quantity;
    END IF;

    v_subtotal := v_subtotal + (v_item.quantity * v_item.price_amount);
  END LOOP;

  -- 9. Address ownership validation (delivery)
  IF p_address_id IS NOT NULL THEN
    IF NOT EXISTS (
      SELECT 1 FROM public.addresses a
      WHERE a.id = p_address_id AND a.user_id = v_buyer
    ) THEN
      RAISE EXCEPTION 'address not found or does not belong to buyer';
    END IF;
  END IF;

  -- Shipping option must exist, belong to the store, and be active
  IF p_shipping_option_id IS NOT NULL THEN
    SELECT fee_amount INTO v_shipping
    FROM public.shipping_options so
    WHERE so.id = p_shipping_option_id AND so.store_id = v_store AND so.is_active = true;
    IF v_shipping IS NULL THEN
      RAISE EXCEPTION 'shipping option not found, inactive, or belongs to another store';
    END IF;
  ELSE
    RAISE EXCEPTION 'shipping option required';
  END IF;

  -- 10. Authoritative totals
  v_total := v_subtotal + v_shipping;

  -- 11. Immutable Order snapshot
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

  -- 12. OrderItem snapshots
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

  -- 13. Reservations + inventory reservation + stock movements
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
      'checkout reservation for order ' || v_order::text, v_now
    );
  END LOOP;

  -- 14. Initial status event (append-only)
  INSERT INTO public.order_status_events (
    order_id, previous_status, new_status, actor_type, actor_id, reason
  )
  VALUES (
    v_order, NULL, 'pending_payment', 'buyer', v_buyer, 'order created'
  );

  -- 15. Convert cart only after everything succeeded
  UPDATE public.carts
  SET cart_status = 'converted', updated_at = v_now
  WHERE id = p_cart_id;

  RETURN v_order;
EXCEPTION
  WHEN unique_violation THEN
    -- concurrent duplicate: unique index (buyer_id, idempotency_key) fired;
    -- return the original order to keep retries safe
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

REVOKE EXECUTE ON FUNCTION public.create_order_from_cart FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_order_from_cart TO authenticated;

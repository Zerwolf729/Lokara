-- 10_database_functions.sql
-- Lokara Phase 03: trusted transaction functions, idempotency, append-only guards.

CREATE OR REPLACE FUNCTION private.lock_inventory_for_variant(p_variant UUID)
RETURNS TABLE (on_hand INTEGER, reserved INTEGER)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  RETURN QUERY
  SELECT b.on_hand_quantity, b.reserved_quantity
  FROM public.inventory_balances b
  WHERE b.variant_id = p_variant
  FOR UPDATE;
END;
$$;

CREATE OR REPLACE FUNCTION private.create_order_from_cart_inner(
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
BEGIN
  IF v_buyer IS NULL THEN
    RAISE EXCEPTION 'authentication required';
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
    RAISE EXCEPTION 'cart not found or not active';
  END IF;

  INSERT INTO public.orders (
    order_number, buyer_id, store_id, order_status, currency,
    subtotal_amount, shipping_amount, discount_amount, total_amount,
    idempotency_key, address_snapshot, shipping_snapshot, buyer_note, created_at
  )
  SELECT
    ('LR' || v_now::date || substr(gen_random_uuid()::text, 1, 8))::text,
    v_buyer, v_store, 'pending_payment', 'IDR',
    0, 0, 0, 0,
    p_idempotency_key,
    jsonb_build_object('address_id', p_address_id),
    jsonb_build_object('shipping_option_id', p_shipping_option_id),
    p_buyer_note,
    v_now
  RETURNING id INTO v_order;

  UPDATE public.carts SET cart_status = 'converted', updated_at = v_now WHERE id = p_cart_id;

  RETURN v_order;
END;
$$;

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
BEGIN
  RETURN private.create_order_from_cart_inner(
    p_cart_id, p_idempotency_key, p_address_id, p_shipping_option_id, p_buyer_note
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION public.create_order_from_cart FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.create_order_from_cart TO authenticated;

-- ---------------------------------------------------------------------------
-- adjust_inventory: seller/admin authorization, atomic locked update, audit trail
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.adjust_inventory(
  p_variant UUID,
  p_quantity_delta INTEGER,
  p_reason TEXT,
  p_order_id UUID DEFAULT NULL
)
RETURNS INTEGER
LANGUAGE plpgsql
SECURITY INVOKER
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

  SELECT b.on_hand_quantity
  INTO v_current
  FROM public.inventory_balances b
  WHERE b.variant_id = p_variant
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'inventory balance not found for variant %', p_variant;
  END IF;

  v_new := v_current + p_quantity_delta;
  IF v_new < 0 THEN
    RAISE EXCEPTION 'insufficient stock: current=% requested_delta=%', v_current, p_quantity_delta;
  END IF;

  UPDATE public.inventory_balances
  SET on_hand_quantity = v_new, updated_at = now()
  WHERE variant_id = p_variant;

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

REVOKE EXECUTE ON FUNCTION public.adjust_inventory FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.adjust_inventory TO authenticated;

-- ---------------------------------------------------------------------------
-- Release expired reservations (idempotent, retry-safe)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.release_expired_reservations()
RETURNS INTEGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
DECLARE
  v_now TIMESTAMPTZ := now();
  v_rows INTEGER;
BEGIN
  WITH expired AS (
    SELECT r.id, r.variant_id, r.quantity
    FROM public.inventory_reservations r
    WHERE r.reservation_status = 'active' AND r.expires_at <= v_now
    FOR UPDATE OF r SKIP LOCKED
  ),
  updated AS (
    UPDATE public.inventory_reservations r
    SET reservation_status = 'expired', updated_at = v_now
    FROM expired e
    WHERE r.id = e.id
    RETURNING e.variant_id, e.quantity
  )
  SELECT count(*) INTO v_rows FROM updated;

  RETURN v_rows;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.release_expired_reservations FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.release_expired_reservations TO authenticated, service_role;

-- ---------------------------------------------------------------------------
-- Append-only enforcement for order_status_events, stock_movements,
-- payment_events, admin_audit_logs, shipment_events
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION private.prevent_update_on_append_only()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  RAISE EXCEPTION 'record is append-only; updates are not permitted';
END;
$$;

CREATE OR REPLACE FUNCTION private.prevent_delete_on_append_only()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  RAISE EXCEPTION 'record is append-only; deletes are not permitted';
END;
$$;

-- order_status_events
DROP TRIGGER IF EXISTS order_status_events_no_update ON public.order_status_events;
CREATE TRIGGER order_status_events_no_update
BEFORE UPDATE ON public.order_status_events
FOR EACH ROW EXECUTE FUNCTION private.prevent_update_on_append_only();
DROP TRIGGER IF EXISTS order_status_events_no_delete ON public.order_status_events;
CREATE TRIGGER order_status_events_no_delete
BEFORE DELETE ON public.order_status_events
FOR EACH ROW EXECUTE FUNCTION private.prevent_delete_on_append_only();

-- stock_movements
DROP TRIGGER IF EXISTS stock_movements_no_update ON public.stock_movements;
CREATE TRIGGER stock_movements_no_update
BEFORE UPDATE ON public.stock_movements
FOR EACH ROW EXECUTE FUNCTION private.prevent_update_on_append_only();
DROP TRIGGER IF EXISTS stock_movements_no_delete ON public.stock_movements;
CREATE TRIGGER stock_movements_no_delete
BEFORE DELETE ON public.stock_movements
FOR EACH ROW EXECUTE FUNCTION private.prevent_delete_on_append_only();

-- payment_events
DROP TRIGGER IF EXISTS payment_events_no_update ON public.payment_events;
CREATE TRIGGER payment_events_no_update
BEFORE UPDATE ON public.payment_events
FOR EACH ROW EXECUTE FUNCTION private.prevent_update_on_append_only();
DROP TRIGGER IF EXISTS payment_events_no_delete ON public.payment_events;
CREATE TRIGGER payment_events_no_delete
BEFORE DELETE ON public.payment_events
FOR EACH ROW EXECUTE FUNCTION private.prevent_delete_on_append_only();

-- admin_audit_logs
DROP TRIGGER IF EXISTS admin_audit_logs_no_update ON public.admin_audit_logs;
CREATE TRIGGER admin_audit_logs_no_update
BEFORE UPDATE ON public.admin_audit_logs
FOR EACH ROW EXECUTE FUNCTION private.prevent_update_on_append_only();
DROP TRIGGER IF EXISTS admin_audit_logs_no_delete ON public.admin_audit_logs;
CREATE TRIGGER admin_audit_logs_no_delete
BEFORE DELETE ON public.admin_audit_logs
FOR EACH ROW EXECUTE FUNCTION private.prevent_delete_on_append_only();

-- shipment_events
DROP TRIGGER IF EXISTS shipment_events_no_update ON public.shipment_events;
CREATE TRIGGER shipment_events_no_update
BEFORE UPDATE ON public.shipment_events
FOR EACH ROW EXECUTE FUNCTION private.prevent_update_on_append_only();
DROP TRIGGER IF EXISTS shipment_events_no_delete ON public.shipment_events;
CREATE TRIGGER shipment_events_no_delete
BEFORE DELETE ON public.shipment_events
FOR EACH ROW EXECUTE FUNCTION private.prevent_delete_on_append_only();

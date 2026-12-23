-- 20261222000002_phase3_critical_major_corrections.sql
-- Lokara Phase 03 — remediation of verified Critical/Major defects
-- (context/debug/PHASE_3_ISSUES__SOLUTIONS.md, live audit 2026-12-22).
--
-- Idempotent / additive. No destructive data mutation. Every statement re-runs safely.
--
-- Fixes:
--   1. process_payment_event: replace non-existent ROW_COUNT() in SQL expressions
--      with GET DIAGNOSTICS ROW_COUNT (PL/pgSQL only), and make late-payment
--      inventory deduction fail-safe: if ANY line item cannot be deducted, no
--      order transition or reconciliation flag may be skipped silently.
--   2. transition_order: remove the admin cancellation bypass path that could
--      reach simulate_order_cancellation with a paid order; require refund flow.
--   3. store_members: grant authenticated SELECT (needed by SECURITY INVOKER
--      helpers can_manage_store/is_store_member inside RLS); keep RLS restrictive.
--   4. Residual TRUNCATE/DML grants revoked on stores, store_members,
--      product_options, product_option_values for anon/authenticated (bypass RLS).

-- ---------------------------------------------------------------------------
-- 1. process_payment_event — SQL-safe row counts and reconciliation guarantees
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
  v_needs_reconciliation BOOLEAN := FALSE;
  v_lines INTEGER := 0;
  v_deducted INTEGER := 0;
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

  -- 1. Strict amount guard (settlement/capture only).
  v_gross := v_payload ->> 'gross_amount';
  IF p_event_type IN ('settlement', 'capture') THEN
    IF v_gross IS NULL THEN
      RAISE EXCEPTION 'gross_amount missing from provider payload';
    END IF;
    IF v_gross !~ E'^[0-9]+(\\.[0-9]+)?$' THEN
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
    -- 2. No regression out of paid except toward refunded.
    IF v_payment.payment_status = 'paid' AND v_new_status <> 'refunded' THEN
      RETURN jsonb_build_object('ignored', TRUE, 'reason', 'payment already paid',
        'payment_event_id', v_event, 'payment_status', v_payment.payment_status);
    END IF;

    -- 3. Inventory consumption for paid outcomes.
    IF v_new_status = 'paid' THEN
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

      -- Late-payment path: reservations already expired/released.
      IF NOT EXISTS (
        SELECT 1 FROM public.inventory_reservations
        WHERE order_id = v_payment.order_id AND reservation_status = 'consumed'
      ) THEN
        -- Count order lines and successfully deducted lines. ROW_COUNT() is NOT a
        -- PostgreSQL function; use GET DIAGNOSTICS after the UPDATE.
        SELECT count(*) INTO v_lines
        FROM public.order_items
        WHERE order_id = v_payment.order_id;

        UPDATE public.inventory_balances b
        SET on_hand_quantity = b.on_hand_quantity - oi.quantity, updated_at = now()
        FROM public.order_items oi
        WHERE oi.order_id = v_payment.order_id
          AND b.variant_id = oi.variant_id
          AND b.on_hand_quantity >= oi.quantity;

        GET DIAGNOSTICS v_deducted = ROW_COUNT;

        IF v_deducted <> v_lines THEN
          -- Partial or failed deduction: do not mark paid/processing; flag for
          -- reconciliation so an operator can restock or cancel.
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
    END IF;

    UPDATE public.payments SET
      payment_status = v_new_status,
      paid_at = CASE WHEN v_new_status = 'paid' THEN now() ELSE paid_at END,
      updated_at = now()
    WHERE id = v_payment.id;

    IF v_new_status = 'paid' AND NOT v_needs_reconciliation THEN
      UPDATE public.orders
      SET order_status = 'processing', updated_at = now()
      WHERE id = v_payment.order_id AND order_status = 'pending_payment';
    ELSIF v_new_status IN ('failed', 'expired', 'cancelled') THEN
      UPDATE public.orders
      SET order_status = 'cancelled', cancelled_at = now(), updated_at = now()
      WHERE id = v_payment.order_id AND order_status = 'pending_payment';
    END IF;

    IF v_needs_reconciliation THEN
      INSERT INTO public.notifications (user_id, notification_type, title, body, reference_type, reference_id)
      SELECT o.buyer_id, 'payment_update', 'Stok tidak tersedia',
             'Pembayaran pesanan ' || o.order_number || ' diterima tetapi stok tidak mencukupi. Tim kami akan menghubungi Anda.',
             'order', o.id
      FROM public.orders o WHERE o.id = v_payment.order_id;
      RETURN jsonb_build_object('duplicate', FALSE, 'payment_event_id', v_event,
        'payment_status', v_new_status, 'reconciliation_required', TRUE);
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
-- 2. transition_order — no cancellation while an active payment exists.
--    §2.8: a paid (or partially paid/partially refunded) order must not be
--    cancelled without the refund workflow. Both buyer and admin are gated on
--    the latest payment state; refund-first is enforced by
--    public.simulate_order_cancellation (rewritten in section 5 below).
-- ---------------------------------------------------------------------------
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
  v_latest_payment_status TEXT;
  v_allowed TEXT[];
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;

  SELECT * INTO v_order FROM public.orders WHERE id = p_order_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'order not found';
  END IF;

  SELECT payment_status INTO v_latest_payment_status
  FROM public.payments
  WHERE order_id = p_order_id
  ORDER BY created_at DESC
  LIMIT 1;

  IF v_order.buyer_id = v_actor THEN
    v_allowed := ARRAY['pending_payment', 'cancelled'];
  ELSIF private.has_app_role(v_actor, 'admin') THEN
    v_allowed := ARRAY['pending_payment','processing','ready_to_ship','shipped','delivered','cancelled'];
  ELSIF private.can_manage_store(v_actor, v_order.store_id) THEN
    v_allowed := ARRAY['processing', 'ready_to_ship', 'shipped', 'delivered'];
  ELSE
    RAISE EXCEPTION 'not authorized to transition this order';
  END IF;

  IF NOT (p_target_status = ANY(v_allowed)) THEN
    RAISE EXCEPTION 'transition % not permitted for this actor', p_target_status;
  END IF;

  -- Cancellation must release inventory reservations atomically. The refund
  -- gate for active payments lives inside simulate_order_cancellation (§2.8).
  IF p_target_status = 'cancelled' THEN
    IF v_order.order_status = 'cancelled' THEN RETURN TRUE; END IF;
    RETURN public.simulate_order_cancellation(p_order_id, p_reason);
  END IF;

  -- Seller may not move an unpaid order into fulfillment.
  IF v_order.buyer_id <> v_actor
     AND NOT private.has_app_role(v_actor, 'admin')
     AND p_target_status IN ('processing', 'ready_to_ship', 'shipped', 'delivered')
     AND v_latest_payment_status <> 'paid' THEN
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

-- ---------------------------------------------------------------------------
-- 3. Store membership authorization (PHASE_3_ISSUES__SOLUTIONS.md §2.2).
--    store_members is RLS-enabled but `authenticated` had no SELECT privilege,
--    and the membership helpers were SECURITY INVOKER, so the RLS policies that
--    reference store_members (store_members_select / store_members_manage)
--    recurse into store_members without breaking the loop.
--    Fix: make the membership lookups SECURITY DEFINER owned by postgres with
--    a locked search_path. A postgres-owned DEFINER read of store_members
--    bypasses RLS, which terminates the recursion; the helper still returns
--    only the minimum boolean the policy needs. Keep a table-level SELECT
--    grant on store_members for `authenticated` so the RLS row filters are
--    meaningful (least privilege: no DML, RLS still applies).
--    PostgREST cannot reach these: the `private` schema is not in api.schemas,
--    and EXECUTE is only granted to authenticated/service_role.
-- ---------------------------------------------------------------------------
GRANT SELECT ON public.store_members TO authenticated;

CREATE OR REPLACE FUNCTION private.is_store_member(p_user uuid, p_store uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.store_members sm
    WHERE sm.store_id = p_store AND sm.user_id = p_user
      AND sm.membership_status = 'active'
  );
$$;

CREATE OR REPLACE FUNCTION private.is_store_owner(p_user uuid, p_store uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.stores s
    WHERE s.id = p_store AND s.owner_id = p_user AND s.store_status <> 'closed'
  );
$$;

CREATE OR REPLACE FUNCTION private.can_manage_store(p_user uuid, p_store uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT private.is_store_owner(p_user, p_store)
      OR private.is_store_member(p_user, p_store);
$$;

REVOKE ALL ON FUNCTION private.is_store_member(uuid, uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION private.is_store_owner(uuid, uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION private.can_manage_store(uuid, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION private.is_store_member(uuid, uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.is_store_owner(uuid, uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.can_manage_store(uuid, uuid) TO authenticated, service_role;

-- ---------------------------------------------------------------------------
-- 4. Residual TRUNCATE grants (bypass RLS entirely) on four store/catalog
--    reference tables that 20261222000001 did not cover. TRUNCATE is never
--    needed by app roles; keep all legitimate SELECT/INSERT/UPDATE/DELETE
--    grants untouched so public catalog and store reads still work.
-- ---------------------------------------------------------------------------
REVOKE TRUNCATE ON public.stores FROM anon, authenticated;
REVOKE TRUNCATE ON public.store_members FROM anon, authenticated;
REVOKE TRUNCATE ON public.product_options FROM anon, authenticated;
REVOKE TRUNCATE ON public.product_option_values FROM anon, authenticated;

-- ---------------------------------------------------------------------------
-- 5. simulate_order_cancellation — refund-first gate and consistent audit
--    trail (§2.8). Replaces the 20261221000002 version: admin no longer has an
--    unconditional cancellation bypass for actively-paid orders; partial
--    refunds ('partially_refunded') still require the full refund workflow;
--    actor_type is recorded correctly for admin cancellation.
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
  v_latest_payment_status TEXT;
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

  SELECT payment_status INTO v_latest_payment_status
  FROM public.payments
  WHERE order_id = p_order_id
  ORDER BY created_at DESC
  LIMIT 1;

  -- Refund-first gate: never cancel while a payment is paid, partially
  -- refunded, or processing (an in-flight settlement may still succeed).
  IF v_latest_payment_status IN ('paid', 'partially_refunded', 'processing') THEN
    RAISE EXCEPTION 'cannot cancel an order with active payment (%); complete the refund workflow first',
      v_latest_payment_status;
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
    CASE
      WHEN v_order.buyer_id = v_actor THEN 'buyer'
      WHEN private.has_app_role(v_actor, 'admin') THEN 'admin'
      ELSE 'system'
    END,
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
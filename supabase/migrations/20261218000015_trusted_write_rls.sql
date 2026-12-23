-- 15_trusted_write_rls.sql
-- Lokara Phase 03 follow-up: complete write policies for trusted operations
-- (spec §10.2). Trusted functions run SECURITY INVOKER, so the actor role
-- still needs row-level INSERT/UPDATE guarded by ownership predicates.
-- RLS remains the authorization boundary; the function body validates lifecycle
-- and idempotency before any write. Policies are created idempotently.

DO $$
BEGIN
  -- ---- Orders: buyer creates own orders ----
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='orders' AND policyname='orders_buyer_insert') THEN
    CREATE POLICY orders_buyer_insert ON public.orders
      FOR INSERT TO authenticated
      WITH CHECK ((SELECT auth.uid()) = buyer_id);
  END IF;

  -- ---- Order items: buyer inserts items for own orders ----
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='order_items' AND policyname='order_items_buyer_insert') THEN
    CREATE POLICY order_items_buyer_insert ON public.order_items
      FOR INSERT TO authenticated
      WITH CHECK (
        EXISTS (
          SELECT 1 FROM public.orders o
          WHERE o.id = order_id AND o.buyer_id = (SELECT auth.uid())
        )
      );
  END IF;

  -- ---- Payments: buyer initiates payment for own orders ----
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='payments' AND policyname='payments_buyer_insert') THEN
    CREATE POLICY payments_buyer_insert ON public.payments
      FOR INSERT TO authenticated
      WITH CHECK (
        EXISTS (
          SELECT 1 FROM public.orders o
          WHERE o.id = order_id AND o.buyer_id = (SELECT auth.uid())
        )
      );
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='payments' AND policyname='payments_buyer_update') THEN
    CREATE POLICY payments_buyer_update ON public.payments
      FOR UPDATE TO authenticated
      USING (
        EXISTS (
          SELECT 1 FROM public.orders o
          WHERE o.id = order_id AND o.buyer_id = (SELECT auth.uid())
        )
      )
      WITH CHECK (
        EXISTS (
          SELECT 1 FROM public.orders o
          WHERE o.id = order_id AND o.buyer_id = (SELECT auth.uid())
        )
      );
  END IF;

  -- ---- Order status events: buyer / seller / admin append events ----
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='order_status_events' AND policyname='order_status_events_buyer_insert') THEN
    CREATE POLICY order_status_events_buyer_insert ON public.order_status_events
      FOR INSERT TO authenticated
      WITH CHECK (
        EXISTS (
          SELECT 1 FROM public.orders o
          WHERE o.id = order_id AND o.buyer_id = (SELECT auth.uid())
        )
      );
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='order_status_events' AND policyname='order_status_events_seller_insert') THEN
    CREATE POLICY order_status_events_seller_insert ON public.order_status_events
      FOR INSERT TO authenticated
      WITH CHECK (
        EXISTS (
          SELECT 1 FROM public.orders o
          WHERE o.id = order_id AND private.can_manage_store((SELECT auth.uid()), o.store_id)
        )
      );
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='order_status_events' AND policyname='order_status_events_admin_insert') THEN
    CREATE POLICY order_status_events_admin_insert ON public.order_status_events
      FOR INSERT TO authenticated
      WITH CHECK (private.has_app_role((SELECT auth.uid()), 'admin'));
  END IF;

  -- ---- Payment events: buyer records events for own payments ----
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='payment_events' AND policyname='payment_events_buyer_insert') THEN
    CREATE POLICY payment_events_buyer_insert ON public.payment_events
      FOR INSERT TO authenticated
      WITH CHECK (
        EXISTS (
          SELECT 1 FROM public.payments p
          JOIN public.orders o ON o.id = p.order_id
          WHERE p.id = payment_id AND o.buyer_id = (SELECT auth.uid())
        )
      );
  END IF;

  -- ---- Inventory reservations: buyer creates/releases for own orders ----
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='inventory_reservations' AND policyname='inventory_reservations_buyer_insert') THEN
    CREATE POLICY inventory_reservations_buyer_insert ON public.inventory_reservations
      FOR INSERT TO authenticated
      WITH CHECK (
        EXISTS (
          SELECT 1 FROM public.orders o
          WHERE o.id = order_id AND o.buyer_id = (SELECT auth.uid())
        )
      );
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='inventory_reservations' AND policyname='inventory_reservations_buyer_update') THEN
    CREATE POLICY inventory_reservations_buyer_update ON public.inventory_reservations
      FOR UPDATE TO authenticated
      USING (
        EXISTS (
          SELECT 1 FROM public.orders o
          WHERE o.id = order_id AND o.buyer_id = (SELECT auth.uid())
        )
      )
      WITH CHECK (
        EXISTS (
          SELECT 1 FROM public.orders o
          WHERE o.id = order_id AND o.buyer_id = (SELECT auth.uid())
        )
      );
  END IF;

  -- ---- Stock movements: seller / admin append audit rows ----
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='stock_movements' AND policyname='stock_movements_seller_insert') THEN
    CREATE POLICY stock_movements_seller_insert ON public.stock_movements
      FOR INSERT TO authenticated
      WITH CHECK (
        EXISTS (
          SELECT 1 FROM public.product_variants pv
          JOIN public.products p ON p.id = pv.product_id
          WHERE pv.id = variant_id AND private.can_manage_store((SELECT auth.uid()), p.store_id)
        )
      );
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='stock_movements' AND policyname='stock_movements_admin_insert') THEN
    CREATE POLICY stock_movements_admin_insert ON public.stock_movements
      FOR INSERT TO authenticated
      WITH CHECK (private.has_app_role((SELECT auth.uid()), 'admin'));
  END IF;

  -- ---- Refunds: admin records simulated refunds ----
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='refunds' AND policyname='refunds_admin_insert') THEN
    CREATE POLICY refunds_admin_insert ON public.refunds
      FOR INSERT TO authenticated
      WITH CHECK (private.has_app_role((SELECT auth.uid()), 'admin'));
  END IF;

  -- ---- Admin audit logs: admin records audit actions ----
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='admin_audit_logs' AND policyname='admin_audit_logs_admin_insert') THEN
    CREATE POLICY admin_audit_logs_admin_insert ON public.admin_audit_logs
      FOR INSERT TO authenticated
      WITH CHECK (private.has_app_role((SELECT auth.uid()), 'admin') AND admin_id = (SELECT auth.uid()));
  END IF;
END;
$$;

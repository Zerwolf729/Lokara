-- 09_orders_and_fulfillment_rls.sql
-- Lokara Phase 03: grants + RLS for orders, payments, shipping, returns,
-- reviews, notifications, and admin tables.

GRANT SELECT, INSERT, UPDATE ON public.orders TO authenticated;
GRANT SELECT ON public.order_items TO authenticated;
GRANT SELECT ON public.order_status_events TO authenticated;
GRANT SELECT ON public.payments TO authenticated;
GRANT SELECT ON public.payment_attempts TO authenticated;
GRANT SELECT ON public.payment_events TO authenticated;
GRANT SELECT ON public.shipping_options TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE ON public.shipments TO authenticated;
GRANT SELECT, INSERT ON public.shipment_events TO authenticated;
GRANT SELECT, INSERT ON public.return_requests TO authenticated;
GRANT SELECT, INSERT ON public.return_items TO authenticated;
GRANT SELECT ON public.refunds TO authenticated;
GRANT SELECT ON public.discounts TO anon, authenticated;
GRANT SELECT ON public.stock_movements TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.reviews TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.notifications TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.device_registrations TO authenticated;

ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_status_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payment_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payment_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shipping_options ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shipments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shipment_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.return_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.return_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.refunds ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.discounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stock_movements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.device_registrations ENABLE ROW LEVEL SECURITY;

-- ---- Orders ----
CREATE POLICY orders_buyer_select ON public.orders
  FOR SELECT TO authenticated
  USING ((SELECT auth.uid()) = buyer_id);

CREATE POLICY orders_seller_select ON public.orders
  FOR SELECT TO authenticated
  USING (private.can_manage_store((SELECT auth.uid()), store_id));

CREATE POLICY orders_buyer_update ON public.orders
  FOR UPDATE TO authenticated
  USING ((SELECT auth.uid()) = buyer_id)
  WITH CHECK ((SELECT auth.uid()) = buyer_id AND order_status IN ('pending_payment', 'cancelled'));

CREATE POLICY orders_seller_update ON public.orders
  FOR UPDATE TO authenticated
  USING (private.can_manage_store((SELECT auth.uid()), store_id)
     AND order_status IN ('processing', 'ready_to_ship', 'shipped', 'delivered'))
  WITH CHECK (private.can_manage_store((SELECT auth.uid()), store_id));

CREATE POLICY orders_admin_all ON public.orders
  FOR ALL TO authenticated
  USING (private.has_app_role((SELECT auth.uid()), 'admin'))
  WITH CHECK (private.has_app_role((SELECT auth.uid()), 'admin'));

-- ---- Order items/events: visible when the parent order is visible ----
CREATE POLICY order_items_visible ON public.order_items
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.orders o
      WHERE o.id = order_id
        AND (o.buyer_id = (SELECT auth.uid()) OR private.can_manage_store((SELECT auth.uid()), o.store_id))
    )
  );

CREATE POLICY order_status_events_visible ON public.order_status_events
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.orders o
      WHERE o.id = order_id
        AND (o.buyer_id = (SELECT auth.uid()) OR private.can_manage_store((SELECT auth.uid()), o.store_id))
    )
  );

-- ---- Payments: buyer reads own; seller never sees provider secrets ----
CREATE POLICY payments_buyer_select ON public.payments
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.orders o
      WHERE o.id = order_id AND o.buyer_id = (SELECT auth.uid())
    )
  );

CREATE POLICY payment_attempts_buyer_select ON public.payment_attempts
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.payments p
      JOIN public.orders o ON o.id = p.order_id
      WHERE p.id = payment_id AND o.buyer_id = (SELECT auth.uid())
    )
  );

CREATE POLICY payment_events_buyer_select ON public.payment_events
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.payments p
      JOIN public.orders o ON o.id = p.order_id
      WHERE p.id = payment_id AND o.buyer_id = (SELECT auth.uid())
    )
  );

-- ---- Shipping options: public read for active stores ----
CREATE POLICY shipping_options_public_select ON public.shipping_options
  FOR SELECT TO anon, authenticated
  USING (is_active AND private.is_trusted_store(store_id));

CREATE POLICY shipping_options_store_select ON public.shipping_options
  FOR SELECT TO authenticated
  USING (private.can_manage_store((SELECT auth.uid()), store_id));

CREATE POLICY shipping_options_store_write ON public.shipping_options
  FOR ALL TO authenticated
  USING (private.can_manage_store((SELECT auth.uid()), store_id))
  WITH CHECK (private.can_manage_store((SELECT auth.uid()), store_id));

-- ---- Shipments ----
CREATE POLICY shipments_visible ON public.shipments
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.orders o
      WHERE o.id = order_id
        AND (o.buyer_id = (SELECT auth.uid()) OR private.can_manage_store((SELECT auth.uid()), o.store_id))
    )
  );

CREATE POLICY shipments_seller_write ON public.shipments
  FOR ALL TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.orders o
      WHERE o.id = order_id AND private.can_manage_store((SELECT auth.uid()), o.store_id)
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.orders o
      WHERE o.id = order_id AND private.can_manage_store((SELECT auth.uid()), o.store_id)
    )
  );

CREATE POLICY shipment_events_visible ON public.shipment_events
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.shipments sh
      JOIN public.orders o ON o.id = sh.order_id
      WHERE sh.id = shipment_id
        AND (o.buyer_id = (SELECT auth.uid()) OR private.can_manage_store((SELECT auth.uid()), o.store_id))
    )
  );

CREATE POLICY shipment_events_seller_insert ON public.shipment_events
  FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.shipments sh
      JOIN public.orders o ON o.id = sh.order_id
      WHERE sh.id = shipment_id AND private.can_manage_store((SELECT auth.uid()), o.store_id)
    )
  );

-- ---- Returns ----
CREATE POLICY return_requests_buyer_all ON public.return_requests
  FOR ALL TO authenticated
  USING ((SELECT auth.uid()) = buyer_id)
  WITH CHECK ((SELECT auth.uid()) = buyer_id);

CREATE POLICY return_requests_seller_select ON public.return_requests
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.orders o
      WHERE o.id = order_id AND private.can_manage_store((SELECT auth.uid()), o.store_id)
    )
  );

CREATE POLICY return_items_buyer_all ON public.return_items
  FOR ALL TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.return_requests rr
      WHERE rr.id = return_request_id AND rr.buyer_id = (SELECT auth.uid())
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.return_requests rr
      WHERE rr.id = return_request_id AND rr.buyer_id = (SELECT auth.uid())
    )
  );

-- ---- Refunds: read-only for the buyer; write only via trusted admin function ----
CREATE POLICY refunds_buyer_select ON public.refunds
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.orders o
      WHERE o.id = order_id AND o.buyer_id = (SELECT auth.uid())
    )
  );

-- ---- Discounts ----
CREATE POLICY discounts_public_select ON public.discounts
  FOR SELECT TO anon, authenticated
  USING (discount_status = 'active' AND now() BETWEEN starts_at AND ends_at);

CREATE POLICY discounts_store_all ON public.discounts
  FOR ALL TO authenticated
  USING (private.can_manage_store((SELECT auth.uid()), store_id))
  WITH CHECK (private.can_manage_store((SELECT auth.uid()), store_id));

-- ---- Stock movements: read for store owners ----
CREATE POLICY stock_movements_store_select ON public.stock_movements
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.product_variants pv
      JOIN public.products p ON p.id = pv.product_id
      WHERE pv.id = variant_id AND private.can_manage_store((SELECT auth.uid()), p.store_id)
    )
  );

-- ---- Reviews ----
CREATE POLICY reviews_public_select ON public.reviews
  FOR SELECT TO anon, authenticated
  USING (moderation_status = 'approved');

CREATE POLICY reviews_buyer_select ON public.reviews
  FOR SELECT TO authenticated
  USING ((SELECT auth.uid()) = buyer_id);

CREATE POLICY reviews_buyer_insert ON public.reviews
  FOR INSERT TO authenticated
  WITH CHECK ((SELECT auth.uid()) = buyer_id);

CREATE POLICY reviews_buyer_update ON public.reviews
  FOR UPDATE TO authenticated
  USING ((SELECT auth.uid()) = buyer_id)
  WITH CHECK ((SELECT auth.uid()) = buyer_id);

-- ---- Notifications / devices ----
CREATE POLICY notifications_own ON public.notifications
  FOR ALL TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY device_registrations_own ON public.device_registrations
  FOR ALL TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);

-- ---- Admin-only tables: default deny; admin read via explicit role ----
ALTER TABLE public.moderation_cases ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_audit_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY moderation_cases_admin_all ON public.moderation_cases
  FOR ALL TO authenticated
  USING (private.has_app_role((SELECT auth.uid()), 'admin'))
  WITH CHECK (private.has_app_role((SELECT auth.uid()), 'admin'));

CREATE POLICY admin_audit_logs_admin_select ON public.admin_audit_logs
  FOR SELECT TO authenticated
  USING (private.has_app_role((SELECT auth.uid()), 'admin'));

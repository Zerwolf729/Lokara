-- 08_catalog_and_store_rls.sql
-- Lokara Phase 03: grants + RLS for catalog, stores, cart, wishlist, addresses.

-- ===========================================================================
-- DATA API GRANTS (explicit; RLS is the authorization boundary)
-- ===========================================================================

GRANT SELECT ON public.categories TO anon, authenticated;
GRANT SELECT ON public.stores TO anon, authenticated;
GRANT SELECT ON public.products TO anon, authenticated;
GRANT SELECT ON public.product_variants TO anon, authenticated;
GRANT SELECT ON public.product_option_values TO anon, authenticated;
GRANT SELECT ON public.product_images TO anon, authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.wishlists TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.wishlist_items TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.addresses TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.carts TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.cart_items TO authenticated;
GRANT SELECT ON public.inventory_balances TO anon, authenticated;

-- ===========================================================================
-- Row Level Security
-- ===========================================================================

ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stores ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_variants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_images ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wishlists ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wishlist_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.addresses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.carts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cart_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory_balances ENABLE ROW LEVEL SECURITY;

-- ---- Categories: public read for active ----
CREATE POLICY categories_public_select ON public.categories
  FOR SELECT TO anon, authenticated
  USING (is_active);

-- ---- Stores: public read for active; owner/member manage own; admin ----
CREATE POLICY stores_public_select ON public.stores
  FOR SELECT TO anon, authenticated
  USING (store_status = 'active');

CREATE POLICY stores_owner_select ON public.stores
  FOR SELECT TO authenticated
  USING (owner_id = (SELECT auth.uid()) OR private.is_store_member((SELECT auth.uid()), id));

CREATE POLICY stores_owner_insert ON public.stores
  FOR INSERT TO authenticated
  WITH CHECK (owner_id = (SELECT auth.uid()) AND store_status IN ('draft', 'pending_verification'));

CREATE POLICY stores_owner_update ON public.stores
  FOR UPDATE TO authenticated
  USING (owner_id = (SELECT auth.uid()))
  WITH CHECK (owner_id = (SELECT auth.uid()));

CREATE POLICY stores_admin_all ON public.stores
  FOR ALL TO authenticated
  USING (private.has_app_role((SELECT auth.uid()), 'admin'))
  WITH CHECK (private.has_app_role((SELECT auth.uid()), 'admin'));

-- ---- Products: public read published; store owner manages own ----
CREATE POLICY products_public_select ON public.products
  FOR SELECT TO anon, authenticated
  USING (product_status = 'active' AND moderation_status = 'approved');

CREATE POLICY products_store_select ON public.products
  FOR SELECT TO authenticated
  USING (private.can_manage_store((SELECT auth.uid()), store_id));

CREATE POLICY products_store_insert ON public.products
  FOR INSERT TO authenticated
  WITH CHECK (private.can_manage_store((SELECT auth.uid()), store_id));

CREATE POLICY products_store_update ON public.products
  FOR UPDATE TO authenticated
  USING (private.can_manage_store((SELECT auth.uid()), store_id))
  WITH CHECK (private.can_manage_store((SELECT auth.uid()), store_id));

CREATE POLICY products_store_delete ON public.products
  FOR DELETE TO authenticated
  USING (private.can_manage_store((SELECT auth.uid()), store_id));

CREATE POLICY products_admin_all ON public.products
  FOR ALL TO authenticated
  USING (private.has_app_role((SELECT auth.uid()), 'admin'))
  WITH CHECK (private.has_app_role((SELECT auth.uid()), 'admin'));

-- ---- Product variants: public read active; store owner manages own ----
CREATE POLICY product_variants_public_select ON public.product_variants
  FOR SELECT TO anon, authenticated
  USING (
    variant_status = 'active'
    AND EXISTS (
      SELECT 1 FROM public.products p
      WHERE p.id = product_id
        AND p.product_status = 'active'
        AND p.moderation_status = 'approved'
    )
  );

CREATE POLICY product_variants_store_all ON public.product_variants
  FOR ALL TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.products p
      WHERE p.id = product_id AND private.can_manage_store((SELECT auth.uid()), p.store_id)
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.products p
      WHERE p.id = product_id AND private.can_manage_store((SELECT auth.uid()), p.store_id)
    )
  );

-- ---- Product images: public read for published products ----
CREATE POLICY product_images_public_select ON public.product_images
  FOR SELECT TO anon, authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.products p
      WHERE p.id = product_id
        AND p.product_status = 'active'
        AND p.moderation_status = 'approved'
    )
  );

CREATE POLICY product_images_store_all ON public.product_images
  FOR ALL TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.products p
      WHERE p.id = product_id AND private.can_manage_store((SELECT auth.uid()), p.store_id)
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.products p
      WHERE p.id = product_id AND private.can_manage_store((SELECT auth.uid()), p.store_id)
    )
  );

-- ---- Wishlists / wishlist_items ----
CREATE POLICY wishlists_own ON public.wishlists
  FOR ALL TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY wishlist_items_own ON public.wishlist_items
  FOR ALL TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.wishlists w
      WHERE w.id = wishlist_id AND w.user_id = (SELECT auth.uid())
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.wishlists w
      WHERE w.id = wishlist_id AND w.user_id = (SELECT auth.uid())
    )
  );

-- ---- Addresses ----
CREATE POLICY addresses_own ON public.addresses
  FOR ALL TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);

-- ---- Carts / cart_items ----
CREATE POLICY carts_own ON public.carts
  FOR ALL TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY cart_items_own ON public.cart_items
  FOR ALL TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.carts c
      WHERE c.id = cart_id AND c.user_id = (SELECT auth.uid())
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.carts c
      WHERE c.id = cart_id AND c.user_id = (SELECT auth.uid())
    )
  );

-- ---- Inventory: read-only for clients; mutations only via trusted functions ----
CREATE POLICY inventory_balances_public_select ON public.inventory_balances
  FOR SELECT TO anon, authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.product_variants pv
      JOIN public.products p ON p.id = pv.product_id
      WHERE pv.id = variant_id
        AND pv.variant_status = 'active'
        AND p.product_status = 'active'
        AND p.moderation_status = 'approved'
    )
  );

CREATE POLICY inventory_balances_store_select ON public.inventory_balances
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.product_variants pv
      JOIN public.products p ON p.id = pv.product_id
      WHERE pv.id = variant_id
        AND private.can_manage_store((SELECT auth.uid()), p.store_id)
    )
  );

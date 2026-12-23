-- 20261220000004_rls_policies_for_blank_tables.sql
-- Lokara Phase 03 RLS completion (PROJECT_GUIDANCE.md §6.2 / prompt item 1):
-- Implement least-privilege policies for the 9 tables that have RLS enabled
-- but previously had no policies (defaulting to deny-all for non-owners).
--
-- Tables:
--   1. inventory_reservations (store members / buyers see their store/order reservations)
--   2. product_moderation_records (store owners and admins)
--   3. product_option_values (public read, store owners write)
--   4. product_options (public read, store owners write)
--   5. service_areas (public read, store owners write)
--   6. store_closures (public read, store owners write)
--   7. store_members (store members read/write via helper)
--   8. store_operating_hours (public read, store owners write)
--   9. store_verifications (store owners read, admin write)

-- 1. inventory_reservations
CREATE POLICY inventory_reservations_buyer_select ON public.inventory_reservations
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.orders o
      WHERE o.id = inventory_reservations.order_id AND o.buyer_id = auth.uid()
    )
  );

CREATE POLICY inventory_reservations_store_manage ON public.inventory_reservations
  FOR ALL TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.product_variants pv
      JOIN public.products p ON pv.product_id = p.id
      WHERE pv.id = inventory_reservations.variant_id
        AND private.can_manage_store(auth.uid(), p.store_id)
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.product_variants pv
      JOIN public.products p ON pv.product_id = p.id
      WHERE pv.id = inventory_reservations.variant_id
        AND private.can_manage_store(auth.uid(), p.store_id)
    )
  );

-- 2. product_moderation_records
CREATE POLICY product_moderation_store_select ON public.product_moderation_records
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.products p
      WHERE p.id = product_moderation_records.product_id
        AND private.can_manage_store(auth.uid(), p.store_id)
    )
  );

CREATE POLICY product_moderation_admin_all ON public.product_moderation_records
  FOR ALL TO authenticated
  USING (private.has_app_role(auth.uid(), 'admin'))
  WITH CHECK (private.has_app_role(auth.uid(), 'admin'));

-- 3. product_options
CREATE POLICY product_options_public_select ON public.product_options
  FOR SELECT TO public
  USING (true);

CREATE POLICY product_options_store_manage ON public.product_options
  FOR ALL TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.products p
      WHERE p.id = product_options.product_id
        AND private.can_manage_store(auth.uid(), p.store_id)
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.products p
      WHERE p.id = product_options.product_id
        AND private.can_manage_store(auth.uid(), p.store_id)
    )
  );

-- 4. product_option_values
CREATE POLICY product_option_values_public_select ON public.product_option_values
  FOR SELECT TO public
  USING (true);

CREATE POLICY product_option_values_store_manage ON public.product_option_values
  FOR ALL TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.product_options po
      JOIN public.products p ON po.product_id = p.id
      WHERE po.id = product_option_values.option_id
        AND private.can_manage_store(auth.uid(), p.store_id)
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.product_options po
      JOIN public.products p ON po.product_id = p.id
      WHERE po.id = product_option_values.option_id
        AND private.can_manage_store(auth.uid(), p.store_id)
    )
  );

-- 5. service_areas
CREATE POLICY service_areas_public_select ON public.service_areas
  FOR SELECT TO public
  USING (true);

CREATE POLICY service_areas_store_manage ON public.service_areas
  FOR ALL TO authenticated
  USING (private.can_manage_store(auth.uid(), service_areas.store_id))
  WITH CHECK (private.can_manage_store(auth.uid(), service_areas.store_id));

-- 6. store_closures
CREATE POLICY store_closures_public_select ON public.store_closures
  FOR SELECT TO public
  USING (true);

CREATE POLICY store_closures_store_manage ON public.store_closures
  FOR ALL TO authenticated
  USING (private.can_manage_store(auth.uid(), store_closures.store_id))
  WITH CHECK (private.can_manage_store(auth.uid(), store_closures.store_id));

-- 7. store_members
CREATE POLICY store_members_select ON public.store_members
  FOR SELECT TO authenticated
  USING (
    user_id = auth.uid() OR private.can_manage_store(auth.uid(), store_id)
  );

CREATE POLICY store_members_manage ON public.store_members
  FOR ALL TO authenticated
  USING (private.can_manage_store(auth.uid(), store_id))
  WITH CHECK (private.can_manage_store(auth.uid(), store_id));

-- 8. store_operating_hours
CREATE POLICY store_operating_hours_public_select ON public.store_operating_hours
  FOR SELECT TO public
  USING (true);

CREATE POLICY store_operating_hours_store_manage ON public.store_operating_hours
  FOR ALL TO authenticated
  USING (private.can_manage_store(auth.uid(), store_operating_hours.store_id))
  WITH CHECK (private.can_manage_store(auth.uid(), store_operating_hours.store_id));

-- 9. store_verifications
CREATE POLICY store_verifications_owner_select ON public.store_verifications
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.stores s
      WHERE s.id = store_verifications.store_id AND s.owner_id = auth.uid()
    )
  );

CREATE POLICY store_verifications_admin_all ON public.store_verifications
  FOR ALL TO authenticated
  USING (private.has_app_role(auth.uid(), 'admin'))
  WITH CHECK (private.has_app_role(auth.uid(), 'admin'));

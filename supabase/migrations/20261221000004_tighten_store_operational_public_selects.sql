-- 20261221000004_tighten_store_operational_public_selects.sql
-- Lokara Phase 03: replace blanket USING(true) public SELECT policies on
-- store-operational reference tables with a store-scoped predicate.

DROP POLICY IF EXISTS service_areas_public_select ON public.service_areas;
CREATE POLICY service_areas_public_select ON public.service_areas
  FOR SELECT TO anon, authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.stores s
      WHERE s.id = service_areas.store_id AND s.store_status = 'active'
    )
  );

DROP POLICY IF EXISTS store_closures_public_select ON public.store_closures;
CREATE POLICY store_closures_public_select ON public.store_closures
  FOR SELECT TO anon, authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.stores s
      WHERE s.id = store_closures.store_id AND s.store_status = 'active'
    )
  );

DROP POLICY IF EXISTS store_operating_hours_public_select ON public.store_operating_hours;
CREATE POLICY store_operating_hours_public_select ON public.store_operating_hours
  FOR SELECT TO anon, authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.stores s
      WHERE s.id = store_operating_hours.store_id AND s.store_status = 'active'
    )
  );

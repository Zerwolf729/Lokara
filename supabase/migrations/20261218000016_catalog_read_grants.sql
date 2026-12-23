-- 16_catalog_read_grants.sql
-- Lokara Phase 03 follow-up: ensure anon/authenticated read access for
-- the public catalog. The embedded `stores(name)` join used by the
-- Flutter catalog requires SELECT on stores for the anon role; the
-- original migration 08 grants were not present on the remote project
-- after seller write grants were applied.

GRANT SELECT ON public.stores TO anon, authenticated;
GRANT SELECT ON public.products TO anon, authenticated;
GRANT SELECT ON public.categories TO anon, authenticated;
GRANT SELECT ON public.product_variants TO anon, authenticated;
GRANT SELECT ON public.product_option_values TO anon, authenticated;
GRANT SELECT ON public.product_images TO anon, authenticated;

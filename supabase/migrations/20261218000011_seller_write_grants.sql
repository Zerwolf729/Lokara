-- 11_seller_write_grants.sql
-- Lokara Phase 03 follow-up: seller-facing Data API write grants.
-- RLS remains the authorization boundary; these grants only widen the
-- authenticated role's SQL permissions so the PostgREST data path can
-- reach the seller-side policies defined in 08/09.

GRANT INSERT, UPDATE ON public.stores TO authenticated;
GRANT INSERT, UPDATE, DELETE ON public.products TO authenticated;
GRANT INSERT, UPDATE, DELETE ON public.product_variants TO authenticated;
GRANT INSERT, UPDATE, DELETE ON public.product_images TO authenticated;
GRANT INSERT ON public.store_members TO authenticated;

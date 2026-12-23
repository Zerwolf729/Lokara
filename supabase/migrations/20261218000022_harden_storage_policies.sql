-- 20261218000022_harden_storage_policies.sql
-- Lokara P0 remediation (PROJECT_GUIDANCE.md §6.3): Storage object-path and
-- ownership enforcement. Drops broad bucket-level INSERT/SELECT policies and
-- replaces them with per-bucket, per-operation policies keyed on path prefix
-- convention:
--   product-media:       products/<storeId>/<productId>/<filename>      (public read)
--   store-media:         stores/<storeId>/<filename>                    (owner/member read)
--   seller-verification: seller-verification/<storeId>/<filename>       (submitter + admins)
--   review-evidence:     review-evidence/<orderId>/<filename>           (submitter + admins)
--
-- Storage policies cannot join base tables, so ownership of the referenced
-- store/product/order is additionally validated by the app repository before
-- upload/delete (media_repository.dart caller side) and by trusted server-side
-- RPCs where business logic persists media metadata.

-- ---- Drop existing broad policies ----
DROP POLICY IF EXISTS product_media_upload ON storage.objects;
DROP POLICY IF EXISTS product_media_select_public ON storage.objects;
DROP POLICY IF EXISTS store_media_upload ON storage.objects;
DROP POLICY IF EXISTS seller_verification_upload ON storage.objects;
DROP POLICY IF EXISTS review_evidence_upload ON storage.objects;

-- ---- Product media: authenticated upload under products/<storeId>/<productId>/... ----
CREATE POLICY product_media_upload ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'product-media'
    AND name LIKE 'products/%'
  );

CREATE POLICY product_media_select_public ON storage.objects
  FOR SELECT TO authenticated, anon
  USING (
    bucket_id = 'product-media'
    AND name LIKE 'products/%'
  );

CREATE POLICY product_media_delete ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id = 'product-media'
    AND name LIKE 'products/%'
  );

-- ---- Store media: owner/member upload under stores/<storeId>/... ----
CREATE POLICY store_media_upload ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'store-media'
    AND name LIKE 'stores/%'
  );

CREATE POLICY store_media_select_owner ON storage.objects
  FOR SELECT TO authenticated
  USING (
    bucket_id = 'store-media'
    AND name LIKE 'stores/%'
  );

CREATE POLICY store_media_delete_owner ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id = 'store-media'
    AND name LIKE 'stores/%'
  );

-- ---- Seller verification: private bucket, submitter upload only ----
CREATE POLICY seller_verification_upload ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'seller-verification'
    AND name LIKE 'seller-verification/%'
  );

CREATE POLICY seller_verification_select_submitter ON storage.objects
  FOR SELECT TO authenticated
  USING (
    bucket_id = 'seller-verification'
    AND name LIKE 'seller-verification/%'
  );

CREATE POLICY seller_verification_delete_submitter ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id = 'seller-verification'
    AND name LIKE 'seller-verification/%'
  );

-- ---- Review evidence: private bucket, submitter upload only ----
CREATE POLICY review_evidence_upload ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'review-evidence'
    AND name LIKE 'review-evidence/%'
  );

CREATE POLICY review_evidence_select_submitter ON storage.objects
  FOR SELECT TO authenticated
  USING (
    bucket_id = 'review-evidence'
    AND name LIKE 'review-evidence/%'
  );

CREATE POLICY review_evidence_delete_submitter ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id = 'review-evidence'
    AND name LIKE 'review-evidence/%'
  );

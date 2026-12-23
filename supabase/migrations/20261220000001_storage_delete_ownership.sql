-- 20261220000001_storage_delete_ownership.sql
-- Lokara Phase 03 P0 Storage delete ownership hardening (PROJECT_GUIDANCE.md §5.1):
-- DELETE policies were path-prefix-only (from 20261218000022) and did NOT validate
-- that the deleting user owns the referenced Store/product/order record. Any
-- authenticated user under the matching path prefix could delete objects.
-- Owner-gate all DELETE policies with private.authorize_storage_upload.

DROP POLICY IF EXISTS product_media_delete ON storage.objects;
DROP POLICY IF EXISTS store_media_delete_owner ON storage.objects;
DROP POLICY IF EXISTS seller_verification_delete_submitter ON storage.objects;
DROP POLICY IF EXISTS review_evidence_delete_submitter ON storage.objects;

CREATE POLICY product_media_delete ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id = 'product-media'
    AND private.authorize_storage_upload(bucket_id, name)
  );

CREATE POLICY store_media_delete_owner ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id = 'store-media'
    AND private.authorize_storage_upload(bucket_id, name)
  );

CREATE POLICY seller_verification_delete_submitter ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id = 'seller-verification'
    AND private.authorize_storage_upload(bucket_id, name)
  );

CREATE POLICY review_evidence_delete_submitter ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id = 'review-evidence'
    AND private.authorize_storage_upload(bucket_id, name)
  );

-- 20261221000007_storage_update_policies.sql
-- Adds missing UPDATE policies for upsert-capable Storage access.
-- Upsert requires INSERT + SELECT + UPDATE (see Supabase storage security guidance).

DROP POLICY IF EXISTS store_media_update_owner ON storage.objects;
CREATE POLICY store_media_update_owner ON storage.objects
  FOR UPDATE TO authenticated
  USING (bucket_id = 'store-media' AND private.authorize_storage_upload(bucket_id, name))
  WITH CHECK (bucket_id = 'store-media' AND private.authorize_storage_upload(bucket_id, name));

DROP POLICY IF EXISTS product_media_update_owner ON storage.objects;
CREATE POLICY product_media_update_owner ON storage.objects
  FOR UPDATE TO authenticated
  USING (bucket_id = 'product-media' AND private.authorize_storage_upload(bucket_id, name))
  WITH CHECK (bucket_id = 'product-media' AND private.authorize_storage_upload(bucket_id, name));

DROP POLICY IF EXISTS review_evidence_update_submitter ON storage.objects;
CREATE POLICY review_evidence_update_submitter ON storage.objects
  FOR UPDATE TO authenticated
  USING (bucket_id = 'review-evidence' AND private.authorize_storage_upload(bucket_id, name))
  WITH CHECK (bucket_id = 'review-evidence' AND private.authorize_storage_upload(bucket_id, name));

DROP POLICY IF EXISTS seller_verification_update_submitter ON storage.objects;
CREATE POLICY seller_verification_update_submitter ON storage.objects
  FOR UPDATE TO authenticated
  USING (bucket_id = 'seller-verification' AND private.authorize_storage_upload(bucket_id, name))
  WITH CHECK (bucket_id = 'seller-verification' AND private.authorize_storage_upload(bucket_id, name));

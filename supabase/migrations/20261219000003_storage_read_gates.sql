-- 20261219000003_storage_read_gates.sql
-- Lokara Phase 03 P0 Storage read gates (PROJECT_GUIDANCE.md §5.1):
-- Draft product media must not be publicly readable. Public SELECT restricted to
-- published + approved products. Private buckets stay private to owner/actor.

CREATE OR REPLACE FUNCTION private.storage_object_readable(
  p_bucket TEXT,
  p_name TEXT
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_parts TEXT[];
  v_store_id UUID;
  v_product_id UUID;
BEGIN
  v_parts := string_to_array(p_name, '/');

  IF p_bucket = 'product-media' AND array_length(v_parts, 1) >= 3 THEN
    IF v_parts[3] !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' THEN
      RETURN FALSE;
    END IF;
    v_product_id := v_parts[3]::uuid;
    RETURN EXISTS (
      SELECT 1 FROM public.products p
      WHERE p.id = v_product_id
        AND p.product_status = 'active'
        AND p.moderation_status = 'approved'
    );
  END IF;

  RETURN FALSE;
END;
$$;

REVOKE EXECUTE ON FUNCTION private.storage_object_readable FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION private.storage_object_readable TO authenticated, service_role;

DROP POLICY IF EXISTS product_media_select_public ON storage.objects;

CREATE POLICY product_media_select_public ON storage.objects
  FOR SELECT TO authenticated, anon
  USING (
    bucket_id = 'product-media'
    AND private.storage_object_readable(bucket_id, name)
  );

-- store-media, seller-verification, review-evidence remain private:
-- replace remaining permissive SELECT with actor-scoped reads.
DROP POLICY IF EXISTS store_media_select_owner ON storage.objects;
DROP POLICY IF EXISTS seller_verification_select_submitter ON storage.objects;
DROP POLICY IF EXISTS review_evidence_select_submitter ON storage.objects;

CREATE POLICY store_media_select_owner ON storage.objects
  FOR SELECT TO authenticated
  USING (
    bucket_id = 'store-media'
    AND private.authorize_storage_upload(bucket_id, name)
  );

CREATE POLICY seller_verification_select_submitter ON storage.objects
  FOR SELECT TO authenticated
  USING (
    bucket_id = 'seller-verification'
    AND private.authorize_storage_upload(bucket_id, name)
  );

CREATE POLICY review_evidence_select_submitter ON storage.objects
  FOR SELECT TO authenticated
  USING (
    bucket_id = 'review-evidence'
    AND private.authorize_storage_upload(bucket_id, name)
  );

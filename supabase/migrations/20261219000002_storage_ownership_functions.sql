-- 20261219000002_storage_ownership_functions.sql
-- Lokara Phase 03 P0 Storage ownership enforcement (PROJECT_GUIDANCE.md §5.1):
-- Provide a SECURITY DEFINER helper function to validate storage object upload
-- ownership against authoritative business tables (stores, orders) based on
-- storage path conventions:
--   - product-media:       products/<storeId>/<productId>/<filename>
--   - store-media:         stores/<storeId>/<filename>
--   - seller-verification: seller-verification/<storeId>/<filename>
--   - review-evidence:     review-evidence/<orderId>/<filename>

CREATE OR REPLACE FUNCTION private.authorize_storage_upload(
  p_bucket TEXT,
  p_name TEXT
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid UUID := (SELECT auth.uid());
  v_parts TEXT[];
  v_store_id UUID;
  v_order_id UUID;
BEGIN
  IF v_uid IS NULL THEN
    RETURN FALSE;
  END IF;

  IF private.has_app_role(v_uid, 'admin') THEN
    RETURN TRUE;
  END IF;

  v_parts := string_to_array(p_name, '/');

  IF array_length(v_parts, 1) < 2 THEN
    RETURN FALSE;
  END IF;

  IF v_parts[2] !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' THEN
    RETURN FALSE;
  END IF;

  v_store_id := v_parts[2]::uuid;

  IF p_bucket IN ('product-media', 'store-media', 'seller-verification') THEN
    RETURN private.can_manage_store(v_uid, v_store_id);
  ELSIF p_bucket = 'review-evidence' THEN
    v_order_id := v_store_id;
    RETURN EXISTS (
      SELECT 1 FROM public.orders o
      WHERE o.id = v_order_id AND o.buyer_id = v_uid
    );
  END IF;

  RETURN FALSE;
END;
$$;

REVOKE EXECUTE ON FUNCTION private.authorize_storage_upload FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION private.authorize_storage_upload TO authenticated, service_role;

DROP POLICY IF EXISTS product_media_upload ON storage.objects;
DROP POLICY IF EXISTS store_media_upload ON storage.objects;
DROP POLICY IF EXISTS seller_verification_upload ON storage.objects;
DROP POLICY IF EXISTS review_evidence_upload ON storage.objects;

CREATE POLICY product_media_upload ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'product-media'
    AND private.authorize_storage_upload(bucket_id, name)
  );

CREATE POLICY store_media_upload ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'store-media'
    AND private.authorize_storage_upload(bucket_id, name)
  );

CREATE POLICY seller_verification_upload ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'seller-verification'
    AND private.authorize_storage_upload(bucket_id, name)
  );

CREATE POLICY review_evidence_upload ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'review-evidence'
    AND private.authorize_storage_upload(bucket_id, name)
  );

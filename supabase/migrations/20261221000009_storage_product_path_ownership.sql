-- 20261221000009_storage_product_path_ownership.sql
-- Lokara Phase 03: tighten product-media upload ownership validation.
--
-- Path convention (PROJECT_GUIDANCE.md §5.1):
--   product-media:       products/<storeId>/<productId>/<filename>
--   store-media:         stores/<storeId>/<filename>
--   seller-verification: seller-verification/<storeId>/<filename>
--   review-evidence:     review-evidence/<orderId>/<filename>
--
-- Previous authorize_storage_upload validated segment 2 only for product-media,
-- allowing a seller to upload under any store's product path. Now productId
-- (segment 3) must belong to that store.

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

  -- product-media: products/<storeId>/<productId>/<filename>
  IF p_bucket = 'product-media' THEN
    IF array_length(v_parts, 1) < 4 THEN
      RETURN FALSE;
    END IF;
    IF v_parts[1] <> 'products' THEN
      RETURN FALSE;
    END IF;
    IF v_parts[2] !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' THEN
      RETURN FALSE;
    END IF;
    IF v_parts[3] !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' THEN
      RETURN FALSE;
    END IF;
    v_store_id := v_parts[2]::uuid;
    RETURN private.can_manage_store(v_uid, v_store_id)
      AND EXISTS (
        SELECT 1
        FROM public.products p
        WHERE p.id = v_parts[3]::uuid
          AND p.store_id = v_store_id
      );
  END IF;

  -- store-media: stores/<storeId>/<filename>
  IF p_bucket = 'store-media' THEN
    IF array_length(v_parts, 1) < 3 THEN
      RETURN FALSE;
    END IF;
    IF v_parts[1] <> 'stores' THEN
      RETURN FALSE;
    END IF;
    IF v_parts[2] !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' THEN
      RETURN FALSE;
    END IF;
    v_store_id := v_parts[2]::uuid;
    RETURN private.can_manage_store(v_uid, v_store_id);
  END IF;

  -- seller-verification: seller-verification/<storeId>/<filename>
  IF p_bucket = 'seller-verification' THEN
    IF array_length(v_parts, 1) < 3 THEN
      RETURN FALSE;
    END IF;
    IF v_parts[1] <> 'seller-verification' THEN
      RETURN FALSE;
    END IF;
    IF v_parts[2] !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' THEN
      RETURN FALSE;
    END IF;
    v_store_id := v_parts[2]::uuid;
    RETURN private.can_manage_store(v_uid, v_store_id);
  END IF;

  -- review-evidence: review-evidence/<orderId>/<filename>
  IF p_bucket = 'review-evidence' THEN
    IF array_length(v_parts, 1) < 3 THEN
      RETURN FALSE;
    END IF;
    IF v_parts[1] <> 'review-evidence' THEN
      RETURN FALSE;
    END IF;
    IF v_parts[2] !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' THEN
      RETURN FALSE;
    END IF;
    v_order_id := v_parts[2]::uuid;
    RETURN EXISTS (
      SELECT 1
      FROM public.orders o
      WHERE o.id = v_order_id AND o.buyer_id = v_uid
    );
  END IF;

  RETURN FALSE;
END;
$$;

REVOKE EXECUTE ON FUNCTION private.authorize_storage_upload FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION private.authorize_storage_upload TO authenticated, service_role;

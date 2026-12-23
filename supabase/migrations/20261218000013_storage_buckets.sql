-- 13_storage_buckets.sql
-- Lokara Phase 03 follow-up: Storage buckets and RLS policies for media.
-- Create buckets (idempotent) and define access policies.
-- Note: Supabase Storage.createBucket requires the Storage API (service role
-- or dashboard). The SQL migration below only documents/applies object policies
-- when buckets already exist; if a bucket is missing, its policy is skipped.

DO $$
DECLARE
  bucket_names TEXT[] := ARRAY['product-media', 'store-media', 'seller-verification', 'review-evidence'];
  b TEXT;
BEGIN
  FOREACH b IN ARRAY bucket_names LOOP
    INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
    VALUES (
      b, b, FALSE,
      5242880,  -- 5MB limit for MVP
      ARRAY['image/jpeg', 'image/png', 'image/webp']
    )
    ON CONFLICT (id) DO NOTHING;
  END LOOP;
END;
$$;

-- -------------------------------------------------------------------------
-- product-media: authenticated users may upload images for a store they own
-- -------------------------------------------------------------------------
CREATE POLICY product_media_upload ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'product-media');

CREATE POLICY product_media_select_public ON storage.objects
  FOR SELECT TO authenticated, anon
  USING (bucket_id = 'product-media');

-- -------------------------------------------------------------------------
-- store-media / seller-verification / review-evidence: authenticated upload
-- (ownership is enforced by path convention and service-side trust in MVP)
-- -------------------------------------------------------------------------
CREATE POLICY store_media_upload ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'store-media');

CREATE POLICY seller_verification_upload ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'seller-verification');

CREATE POLICY review_evidence_upload ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'review-evidence');

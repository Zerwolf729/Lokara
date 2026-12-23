-- 03_store_management.sql
-- Lokara Phase 03: stores, store_members, store_verifications,
-- store_operating_hours, store_closures, categories, products,
-- product_variants, product_options, product_option_values,
-- product_images, product_moderation_records, and categories add/update.

-- ---------------------------------------------------------------------------
-- Stores
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.stores (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID NOT NULL REFERENCES auth.users (id) ON DELETE RESTRICT,
  name TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 120),
  slug TEXT NOT NULL CHECK (slug ~ '^[a-z0-9]+(?:-[a-z0-9]+)*$'),
  description TEXT,
  logo_path TEXT,
  banner_path TEXT,
  contact_information JSONB,
  location GEOGRAPHY(POINT, 4326),
  address_snapshot JSONB,
  store_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (store_status IN ('draft', 'pending_verification', 'active', 'suspended', 'closed')),
  verification_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (verification_status IN ('pending', 'verified', 'rejected')),
  timezone TEXT NOT NULL DEFAULT 'Asia/Makassar',
  holiday_mode BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  closed_at TIMESTAMPTZ
);

CREATE UNIQUE INDEX stores_slug_uniq ON public.stores (slug);
CREATE INDEX stores_owner_idx ON public.stores (owner_id);
-- One open store per seller (partial unique index excludes closed stores).
CREATE UNIQUE INDEX stores_one_open_per_owner
  ON public.stores (owner_id) WHERE store_status <> 'closed';

CREATE TRIGGER stores_updated_at
AFTER UPDATE ON public.stores
FOR EACH ROW EXECUTE FUNCTION private.update_updated_at_column();

-- ---------------------------------------------------------------------------
-- Store members
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.store_members (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  store_id UUID NOT NULL REFERENCES public.stores (id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  member_role TEXT NOT NULL
    CHECK (member_role IN ('owner', 'manager', 'catalog_manager', 'order_manager')),
  membership_status TEXT NOT NULL DEFAULT 'active'
    CHECK (membership_status IN ('active', 'invited', 'revoked')),
  invited_by UUID REFERENCES auth.users (id),
  joined_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  revoked_at TIMESTAMPTZ
);

CREATE UNIQUE INDEX store_members_active_uniq
  ON public.store_members (store_id, user_id) WHERE membership_status = 'active';
CREATE INDEX store_members_store_idx ON public.store_members (store_id, user_id);

-- ---------------------------------------------------------------------------
-- Store verifications
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.store_verifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  store_id UUID NOT NULL REFERENCES public.stores (id) ON DELETE CASCADE,
  submitted_by UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  verification_status TEXT NOT NULL DEFAULT 'submitted'
    CHECK (verification_status IN ('draft', 'submitted', 'under_review', 'approved', 'rejected', 'resubmission_required')),
  submission_reference TEXT,
  reviewer_id UUID REFERENCES auth.users (id),
  reviewed_at TIMESTAMPTZ,
  rejection_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX store_verifications_store_idx
  ON public.store_verifications (store_id, verification_status);

-- ---------------------------------------------------------------------------
-- Store operating hours and closures
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.store_operating_hours (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  store_id UUID NOT NULL REFERENCES public.stores (id) ON DELETE CASCADE,
  weekday SMALLINT NOT NULL CHECK (weekday BETWEEN 0 AND 6),
  opening_time TIME,
  closing_time TIME,
  is_closed BOOLEAN NOT NULL DEFAULT false,
  timezone TEXT NOT NULL DEFAULT 'Asia/Makassar',
  CONSTRAINT store_hours_closed_or_opened
    CHECK (is_closed OR (opening_time IS NOT NULL AND closing_time IS NOT NULL AND closing_time > opening_time)),
  CONSTRAINT store_hours_same_day
    CHECK (opening_time IS NULL OR closing_time IS NULL OR closing_time > opening_time)
);

CREATE UNIQUE INDEX store_hours_unique_slot
  ON public.store_operating_hours (store_id, weekday, opening_time)
  WHERE opening_time IS NOT NULL;

CREATE TABLE IF NOT EXISTS public.store_closures (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  store_id UUID NOT NULL REFERENCES public.stores (id) ON DELETE CASCADE,
  starts_at TIMESTAMPTZ NOT NULL,
  ends_at TIMESTAMPTZ NOT NULL,
  reason TEXT,
  created_by UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT store_closures_order CHECK (ends_at > starts_at)
);

CREATE INDEX store_closures_store_idx ON public.store_closures (store_id, starts_at, ends_at);

-- ---------------------------------------------------------------------------
-- Categories (controlled two-level hierarchy)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  parent_id UUID REFERENCES public.categories (id) ON DELETE RESTRICT,
  name TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 120),
  slug TEXT NOT NULL CHECK (slug ~ '^[a-z0-9]+(?:-[a-z0-9]+)*$'),
  description TEXT,
  display_order INTEGER NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX categories_slug_uniq ON public.categories (slug);
CREATE UNIQUE INDEX categories_name_parent_uniq
  ON public.categories (COALESCE(parent_id, '00000000-0000-0000-0000-000000000000'::uuid), lower(name));
CREATE INDEX categories_parent_idx ON public.categories (parent_id);

-- ---------------------------------------------------------------------------
-- Products
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  store_id UUID NOT NULL REFERENCES public.stores (id) ON DELETE CASCADE,
  category_id UUID REFERENCES public.categories (id) ON DELETE RESTRICT,
  name TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 200),
  slug TEXT NOT NULL CHECK (slug ~ '^[a-z0-9]+(?:-[a-z0-9]+)*$'),
  description TEXT,
  product_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (product_status IN ('draft', 'active', 'inactive', 'out_of_stock', 'suspended', 'archived')),
  moderation_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (moderation_status IN ('pending', 'approved', 'rejected', 'suspended')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  archived_at TIMESTAMPTZ
);

CREATE UNIQUE INDEX products_slug_store_uniq ON public.products (store_id, slug);
CREATE INDEX products_store_status_idx ON public.products (store_id, product_status);
CREATE INDEX products_category_status_idx ON public.products (category_id, product_status);
CREATE INDEX products_category_idx ON public.products (category_id);

CREATE TRIGGER products_updated_at
AFTER UPDATE ON public.products
FOR EACH ROW EXECUTE FUNCTION private.update_updated_at_column();

-- ---------------------------------------------------------------------------
-- Product variants, options, option values
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.product_variants (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id UUID NOT NULL REFERENCES public.products (id) ON DELETE CASCADE,
  sku TEXT NOT NULL,
  variant_name TEXT NOT NULL CHECK (char_length(variant_name) BETWEEN 1 AND 120),
  price_amount BIGINT NOT NULL CHECK (price_amount > 0),
  currency TEXT NOT NULL DEFAULT 'IDR' CHECK (currency ~ '^[A-Z]{3}$'),
  variant_attributes JSONB NOT NULL DEFAULT '{}'::jsonb,
  variant_status TEXT NOT NULL DEFAULT 'active'
    CHECK (variant_status IN ('active', 'inactive', 'discontinued')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX product_variants_product_idx ON public.product_variants (product_id, variant_status);
CREATE UNIQUE INDEX product_variants_sku_uniq ON public.product_variants (sku) WHERE variant_status <> 'discontinued';

CREATE TRIGGER product_variants_updated_at
AFTER UPDATE ON public.product_variants
FOR EACH ROW EXECUTE FUNCTION private.update_updated_at_column();

CREATE TABLE IF NOT EXISTS public.product_options (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id UUID NOT NULL REFERENCES public.products (id) ON DELETE CASCADE,
  name TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 80),
  display_order INTEGER NOT NULL DEFAULT 0
);

CREATE UNIQUE INDEX product_options_product_name_uniq
  ON public.product_options (product_id, lower(name));
CREATE INDEX product_options_product_idx ON public.product_options (product_id, display_order);

CREATE TABLE IF NOT EXISTS public.product_option_values (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  option_id UUID NOT NULL REFERENCES public.product_options (id) ON DELETE CASCADE,
  value TEXT NOT NULL CHECK (char_length(value) BETWEEN 1 AND 120),
  display_order INTEGER NOT NULL DEFAULT 0
);

CREATE UNIQUE INDEX product_option_values_option_value_uniq
  ON public.product_option_values (option_id, lower(value));
CREATE INDEX product_option_values_option_idx ON public.product_option_values (option_id, display_order);

-- ---------------------------------------------------------------------------
-- Product images and moderation records
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.product_images (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id UUID NOT NULL REFERENCES public.products (id) ON DELETE CASCADE,
  storage_path TEXT NOT NULL CHECK (char_length(storage_path) > 0),
  image_type TEXT NOT NULL DEFAULT 'product'
    CHECK (image_type IN ('product', 'thumbnail')),
  display_order INTEGER NOT NULL DEFAULT 0,
  is_primary BOOLEAN NOT NULL DEFAULT false,
  alt_text TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX product_images_primary_uniq
  ON public.product_images (product_id) WHERE is_primary;
CREATE INDEX product_images_product_idx ON public.product_images (product_id, display_order);

CREATE TABLE IF NOT EXISTS public.product_moderation_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id UUID NOT NULL REFERENCES public.products (id) ON DELETE CASCADE,
  reviewer_id UUID REFERENCES auth.users (id),
  moderation_status TEXT NOT NULL CHECK (moderation_status IN ('pending', 'approved', 'rejected', 'suspended')),
  reason TEXT,
  reviewed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX product_moderation_records_product_idx
  ON public.product_moderation_records (product_id, created_at DESC);

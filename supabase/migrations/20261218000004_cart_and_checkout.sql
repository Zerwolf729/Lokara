-- 04_cart_and_checkout.sql
-- Lokara Phase 03: carts, cart_items, wishlists, wishlist_items,
-- addresses, service_areas. CheckoutSession remains a logical boundary.

-- ---------------------------------------------------------------------------
-- Carts (one active cart per user/store in MVP)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.carts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  store_id UUID NOT NULL REFERENCES public.stores (id) ON DELETE CASCADE,
  cart_status TEXT NOT NULL DEFAULT 'active'
    CHECK (cart_status IN ('active', 'abandoned', 'converted')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX carts_active_per_user_store
  ON public.carts (user_id, store_id) WHERE cart_status = 'active';
CREATE INDEX carts_user_idx ON public.carts (user_id);

CREATE TRIGGER carts_updated_at
AFTER UPDATE ON public.carts
FOR EACH ROW EXECUTE FUNCTION private.update_updated_at_column();

-- ---------------------------------------------------------------------------
-- Cart items
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.cart_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  cart_id UUID NOT NULL REFERENCES public.carts (id) ON DELETE CASCADE,
  variant_id UUID NOT NULL REFERENCES public.product_variants (id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX cart_items_variant_per_cart
  ON public.cart_items (cart_id, variant_id);
CREATE INDEX cart_items_variant_idx ON public.cart_items (variant_id);

CREATE TRIGGER cart_items_updated_at
AFTER UPDATE ON public.cart_items
FOR EACH ROW EXECUTE FUNCTION private.update_updated_at_column();

-- ---------------------------------------------------------------------------
-- Wishlists
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.wishlists (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  name TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 80),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX wishlists_default_per_user
  ON public.wishlists (user_id) WHERE name = 'default';
CREATE INDEX wishlists_user_idx ON public.wishlists (user_id);

-- ---------------------------------------------------------------------------
-- Wishlist items
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.wishlist_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  wishlist_id UUID NOT NULL REFERENCES public.wishlists (id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES public.products (id) ON DELETE CASCADE,
  added_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX wishlist_items_product_per_wishlist
  ON public.wishlist_items (wishlist_id, product_id);

-- ---------------------------------------------------------------------------
-- Addresses
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.addresses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  label TEXT NOT NULL CHECK (char_length(label) BETWEEN 1 AND 80),
  recipient_name TEXT NOT NULL CHECK (char_length(recipient_name) BETWEEN 1 AND 120),
  phone_number TEXT NOT NULL CHECK (char_length(phone_number) BETWEEN 6 AND 20),
  address_line TEXT NOT NULL CHECK (char_length(address_line) BETWEEN 1 AND 300),
  province TEXT NOT NULL CHECK (char_length(province) BETWEEN 1 AND 100),
  city TEXT NOT NULL CHECK (char_length(city) BETWEEN 1 AND 100),
  district TEXT,
  subdistrict TEXT,
  postal_code TEXT CHECK (char_length(postal_code) BETWEEN 4 AND 12),
  latitude NUMERIC,
  longitude NUMERIC,
  is_default BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT coordinates_validate CHECK (
    (latitude IS NULL AND longitude IS NULL)
    OR (latitude BETWEEN -90 AND 90 AND longitude BETWEEN -180 AND 180)
  )
);

CREATE UNIQUE INDEX addresses_default_per_user
  ON public.addresses (user_id) WHERE is_default;
CREATE INDEX addresses_user_idx ON public.addresses (user_id);

CREATE TRIGGER addresses_updated_at
AFTER UPDATE ON public.addresses
FOR EACH ROW EXECUTE FUNCTION private.update_updated_at_column();

-- ---------------------------------------------------------------------------
-- Service areas (store delivery/pickup coverage)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.service_areas (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  store_id UUID NOT NULL REFERENCES public.stores (id) ON DELETE CASCADE,
  region_code TEXT CHECK (char_length(region_code) BETWEEN 2 AND 10),
  service_area_type TEXT NOT NULL CHECK (service_area_type IN ('delivery', 'pickup')),
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX service_areas_store_idx ON public.service_areas (store_id, is_active);

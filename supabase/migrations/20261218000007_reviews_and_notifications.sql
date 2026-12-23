-- 07_reviews_and_notifications.sql
-- Lokara Phase 03: inventory, reviews, notifications, device registrations,
-- moderation cases, admin audit logs.

-- ---------------------------------------------------------------------------
-- Inventory balances (one authoritative row per variant)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.inventory_balances (
  variant_id UUID PRIMARY KEY REFERENCES public.product_variants (id) ON DELETE CASCADE,
  on_hand_quantity INTEGER NOT NULL DEFAULT 0 CHECK (on_hand_quantity >= 0),
  reserved_quantity INTEGER NOT NULL DEFAULT 0 CHECK (reserved_quantity >= 0),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT reserved_le_on_hand CHECK (reserved_quantity <= on_hand_quantity)
);

-- ---------------------------------------------------------------------------
-- Inventory reservations
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.inventory_reservations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  variant_id UUID NOT NULL REFERENCES public.product_variants (id) ON DELETE CASCADE,
  order_id UUID REFERENCES public.orders (id) ON DELETE CASCADE,
  checkout_reference TEXT,
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  reservation_status TEXT NOT NULL DEFAULT 'active'
    CHECK (reservation_status IN ('active', 'consumed', 'released', 'expired')),
  expires_at TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT reservation_target CHECK (order_id IS NOT NULL OR checkout_reference IS NOT NULL)
);

CREATE INDEX inventory_reservations_variant_idx
  ON public.inventory_reservations (variant_id, reservation_status);
CREATE INDEX inventory_reservations_expiry_idx
  ON public.inventory_reservations (expires_at) WHERE reservation_status = 'active';

-- ---------------------------------------------------------------------------
-- Stock movements (append-only)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.stock_movements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  variant_id UUID NOT NULL REFERENCES public.product_variants (id) ON DELETE CASCADE,
  movement_type TEXT NOT NULL CHECK (movement_type IN ('initial_stock', 'manual_adjustment', 'reservation_created', 'reservation_released', 'sale_confirmed', 'return_restock')),
  quantity_delta INTEGER NOT NULL CHECK (quantity_delta <> 0),
  reference_type TEXT,
  reference_id UUID,
  actor_id UUID REFERENCES auth.users (id),
  reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX stock_movements_variant_idx
  ON public.stock_movements (variant_id, created_at DESC);

-- ---------------------------------------------------------------------------
-- Reviews (verified-purchase feedback)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  buyer_id UUID NOT NULL REFERENCES auth.users (id) ON DELETE RESTRICT,
  order_id UUID NOT NULL REFERENCES public.orders (id) ON DELETE RESTRICT,
  order_item_id UUID NOT NULL REFERENCES public.order_items (id) ON DELETE RESTRICT,
  product_id UUID NOT NULL REFERENCES public.products (id) ON DELETE CASCADE,
  rating SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  body TEXT CHECK (char_length(body) <= 2000),
  moderation_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (moderation_status IN ('pending', 'approved', 'rejected')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX reviews_buyer_product_uniq ON public.reviews (buyer_id, product_id);
CREATE INDEX reviews_product_idx ON public.reviews (product_id, created_at DESC);
CREATE INDEX reviews_buyer_idx ON public.reviews (buyer_id, product_id);

-- ---------------------------------------------------------------------------
-- Notifications (in-app records; not transaction truth)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  notification_type TEXT NOT NULL,
  title TEXT NOT NULL CHECK (char_length(title) BETWEEN 1 AND 200),
  body TEXT NOT NULL,
  reference_type TEXT,
  reference_id UUID,
  payload JSONB,
  read_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX notifications_user_created_idx
  ON public.notifications (user_id, created_at DESC);
CREATE INDEX notifications_user_unread_idx
  ON public.notifications (user_id) WHERE read_at IS NULL;

-- ---------------------------------------------------------------------------
-- Device registrations (push endpoints)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.device_registrations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  device_token TEXT NOT NULL CHECK (char_length(device_token) > 0),
  platform TEXT NOT NULL CHECK (platform IN ('android', 'ios', 'web')),
  device_status TEXT NOT NULL DEFAULT 'active'
    CHECK (device_status IN ('active', 'revoked')),
  last_seen_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX device_registrations_token_uniq
  ON public.device_registrations (device_token);

-- ---------------------------------------------------------------------------
-- Moderation cases (admin workflow)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.moderation_cases (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  target_type TEXT NOT NULL CHECK (target_type IN ('product', 'store', 'review', 'order', 'user')),
  target_id UUID NOT NULL,
  case_type TEXT NOT NULL,
  case_status TEXT NOT NULL DEFAULT 'open'
    CHECK (case_status IN ('open', 'in_review', 'resolved', 'dismissed')),
  priority TEXT NOT NULL DEFAULT 'normal'
    CHECK (priority IN ('low', 'normal', 'high', 'urgent')),
  assigned_admin_id UUID REFERENCES auth.users (id),
  reason TEXT NOT NULL,
  resolution TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX moderation_cases_status_idx
  ON public.moderation_cases (case_status, priority, created_at);

-- ---------------------------------------------------------------------------
-- Admin audit logs (append-only)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.admin_audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_id UUID NOT NULL REFERENCES auth.users (id) ON DELETE RESTRICT,
  action_type TEXT NOT NULL,
  target_type TEXT NOT NULL,
  target_id UUID NOT NULL,
  before_snapshot JSONB,
  after_snapshot JSONB,
  reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX admin_audit_logs_target_idx
  ON public.admin_audit_logs (target_type, target_id, created_at DESC);
CREATE INDEX admin_audit_logs_admin_idx
  ON public.admin_audit_logs (admin_id, created_at DESC);

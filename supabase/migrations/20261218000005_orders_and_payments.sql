-- 05_orders_and_payments.sql
-- Lokara Phase 03: orders, order_items, order_status_events, payments,
-- payment_attempts, payment_events. Financial history retained; no cascades.

-- ---------------------------------------------------------------------------
-- Orders
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_number TEXT NOT NULL CHECK (char_length(order_number) BETWEEN 6 AND 40),
  buyer_id UUID NOT NULL REFERENCES auth.users (id) ON DELETE RESTRICT,
  store_id UUID NOT NULL REFERENCES public.stores (id) ON DELETE RESTRICT,
  order_status TEXT NOT NULL DEFAULT 'pending_payment'
    CHECK (order_status IN ('pending_payment', 'processing', 'ready_to_ship', 'shipped', 'delivered', 'cancelled')),
  currency TEXT NOT NULL DEFAULT 'IDR' CHECK (currency ~ '^[A-Z]{3}$'),
  subtotal_amount BIGINT NOT NULL CHECK (subtotal_amount >= 0),
  shipping_amount BIGINT NOT NULL DEFAULT 0 CHECK (shipping_amount >= 0),
  discount_amount BIGINT NOT NULL DEFAULT 0 CHECK (discount_amount >= 0),
  total_amount BIGINT NOT NULL CHECK (total_amount >= 0),
  idempotency_key TEXT NOT NULL,
  address_snapshot JSONB NOT NULL,
  shipping_snapshot JSONB NOT NULL,
  buyer_note TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  cancelled_at TIMESTAMPTZ
);

CREATE UNIQUE INDEX orders_order_number_uniq ON public.orders (order_number);
CREATE UNIQUE INDEX orders_buyer_idempotency_uniq
  ON public.orders (buyer_id, idempotency_key);
CREATE INDEX orders_buyer_idx ON public.orders (buyer_id, created_at DESC);
CREATE INDEX orders_store_status_idx ON public.orders (store_id, order_status, created_at DESC);

-- ---------------------------------------------------------------------------
-- Order items (snapshots authoritative for history)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.order_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL REFERENCES public.orders (id) ON DELETE RESTRICT,
  product_id UUID REFERENCES public.products (id) ON DELETE SET NULL,
  variant_id UUID REFERENCES public.product_variants (id) ON DELETE SET NULL,
  product_name_snapshot TEXT NOT NULL,
  variant_name_snapshot TEXT NOT NULL,
  sku_snapshot TEXT,
  unit_price_amount BIGINT NOT NULL CHECK (unit_price_amount > 0),
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  line_subtotal BIGINT NOT NULL CHECK (line_subtotal >= 0),
  line_total BIGINT NOT NULL CHECK (line_total >= 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX order_items_order_idx ON public.order_items (order_id);

-- ---------------------------------------------------------------------------
-- Order status events (append-only)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.order_status_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL REFERENCES public.orders (id) ON DELETE RESTRICT,
  previous_status TEXT,
  new_status TEXT NOT NULL,
  actor_id UUID REFERENCES auth.users (id),
  actor_type TEXT NOT NULL DEFAULT 'system'
    CHECK (actor_type IN ('buyer', 'seller', 'admin', 'system')),
  reason TEXT,
  metadata JSONB,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX order_status_events_order_idx
  ON public.order_status_events (order_id, occurred_at);

-- ---------------------------------------------------------------------------
-- Payments (settlement lifecycle, provider-independent)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.payments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL REFERENCES public.orders (id) ON DELETE RESTRICT,
  payment_reference TEXT NOT NULL,
  provider TEXT NOT NULL DEFAULT 'mock',
  payment_method TEXT,
  payment_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (payment_status IN ('pending', 'processing', 'paid', 'failed', 'expired', 'cancelled', 'partially_refunded', 'refunded')),
  amount BIGINT NOT NULL CHECK (amount > 0),
  currency TEXT NOT NULL DEFAULT 'IDR' CHECK (currency ~ '^[A-Z]{3}$'),
  paid_at TIMESTAMPTZ,
  expired_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX payments_reference_uniq ON public.payments (payment_reference);
CREATE INDEX payments_order_idx ON public.payments (order_id);

-- ---------------------------------------------------------------------------
-- Payment attempts
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.payment_attempts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  payment_id UUID NOT NULL REFERENCES public.payments (id) ON DELETE RESTRICT,
  attempt_number INTEGER NOT NULL CHECK (attempt_number >= 1),
  provider_reference TEXT,
  request_idempotency_key TEXT NOT NULL,
  attempt_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (attempt_status IN ('pending', 'processing', 'succeeded', 'failed', 'expired', 'cancelled')),
  request_reference TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX payment_attempts_number_uniq
  ON public.payment_attempts (payment_id, attempt_number);
CREATE UNIQUE INDEX payment_attempts_idempotency_uniq
  ON public.payment_attempts (request_idempotency_key);
CREATE INDEX payment_attempts_payment_idx ON public.payment_attempts (payment_id, attempt_number);

-- ---------------------------------------------------------------------------
-- Payment events (verified provider history, idempotent dedupe)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.payment_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  payment_id UUID NOT NULL REFERENCES public.payments (id) ON DELETE RESTRICT,
  provider TEXT NOT NULL,
  provider_event_id TEXT NOT NULL,
  event_type TEXT NOT NULL,
  verification_status TEXT NOT NULL DEFAULT 'verified'
    CHECK (verification_status IN ('verified', 'rejected', 'pending')),
  received_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  processed_at TIMESTAMPTZ,
  payload_reference TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX payment_events_provider_event_uniq
  ON public.payment_events (provider, provider_event_id);
CREATE INDEX payment_events_payment_idx ON public.payment_events (payment_id);

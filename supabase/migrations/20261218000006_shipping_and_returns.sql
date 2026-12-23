-- 06_shipping_and_returns.sql
-- Lokara Phase 03: shipping_options, shipments, shipment_events,
-- return_requests, return_items, refunds, discounts.

-- ---------------------------------------------------------------------------
-- Shipping options (seller-defined flat-rate delivery / local pickup)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.shipping_options (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  store_id UUID NOT NULL REFERENCES public.stores (id) ON DELETE CASCADE,
  option_name TEXT NOT NULL CHECK (char_length(option_name) BETWEEN 1 AND 120),
  shipping_method TEXT NOT NULL CHECK (shipping_method IN ('seller_delivery', 'store_pickup')),
  fee_amount BIGINT NOT NULL DEFAULT 0 CHECK (fee_amount >= 0),
  currency TEXT NOT NULL DEFAULT 'IDR' CHECK (currency ~ '^[A-Z]{3}$'),
  service_area_reference TEXT,
  estimated_min_days INTEGER CHECK (estimated_min_days > 0),
  estimated_max_days INTEGER CHECK (estimated_max_days > 0),
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT estimated_days_order CHECK (estimated_max_days IS NULL OR estimated_min_days IS NULL OR estimated_max_days >= estimated_min_days)
);

CREATE INDEX shipping_options_store_idx ON public.shipping_options (store_id, is_active);

-- ---------------------------------------------------------------------------
-- Shipments (MVP: one shipment per order)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.shipments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL REFERENCES public.orders (id) ON DELETE RESTRICT,
  shipment_number TEXT NOT NULL,
  shipping_method TEXT NOT NULL CHECK (shipping_method IN ('seller_delivery', 'store_pickup')),
  courier_name TEXT,
  tracking_number TEXT,
  shipment_status TEXT NOT NULL DEFAULT 'prepared'
    CHECK (shipment_status IN ('prepared', 'ready_for_pickup', 'picked_up', 'in_transit', 'out_for_delivery', 'delivered', 'delivery_failed', 'returned_to_sender')),
  origin_snapshot JSONB,
  destination_snapshot JSONB NOT NULL,
  shipped_at TIMESTAMPTZ,
  delivered_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX shipments_order_uniq ON public.shipments (order_id);
CREATE UNIQUE INDEX shipments_number_uniq ON public.shipments (shipment_number);

CREATE TRIGGER shipments_updated_at
AFTER UPDATE ON public.shipments
FOR EACH ROW EXECUTE FUNCTION private.update_updated_at_column();

-- ---------------------------------------------------------------------------
-- Shipment events (chronological, append-only)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.shipment_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  shipment_id UUID NOT NULL REFERENCES public.shipments (id) ON DELETE RESTRICT,
  event_type TEXT NOT NULL,
  description TEXT,
  location TEXT,
  source TEXT NOT NULL DEFAULT 'system'
    CHECK (source IN ('buyer', 'seller', 'admin', 'system')),
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX shipment_events_shipment_idx
  ON public.shipment_events (shipment_id, occurred_at);

-- ---------------------------------------------------------------------------
-- Return requests
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.return_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID NOT NULL REFERENCES public.orders (id) ON DELETE RESTRICT,
  buyer_id UUID NOT NULL REFERENCES auth.users (id) ON DELETE RESTRICT,
  return_status TEXT NOT NULL DEFAULT 'requested'
    CHECK (return_status IN ('requested', 'under_review', 'approved', 'rejected', 'item_in_transit', 'item_received', 'inspection_required', 'completed', 'cancelled')),
  request_reason TEXT NOT NULL CHECK (char_length(request_reason) BETWEEN 1 AND 200),
  description TEXT,
  reviewed_by UUID REFERENCES auth.users (id),
  reviewed_at TIMESTAMPTZ,
  decision_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX return_requests_order_idx ON public.return_requests (order_id);
CREATE INDEX return_requests_buyer_idx ON public.return_requests (buyer_id, created_at DESC);

-- ---------------------------------------------------------------------------
-- Return items
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.return_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  return_request_id UUID NOT NULL REFERENCES public.return_requests (id) ON DELETE RESTRICT,
  order_item_id UUID NOT NULL REFERENCES public.order_items (id) ON DELETE RESTRICT,
  requested_quantity INTEGER NOT NULL CHECK (requested_quantity > 0),
  accepted_quantity INTEGER CHECK (accepted_quantity > 0),
  inspection_result TEXT,
  restock_decision TEXT CHECK (restock_decision IN ('restock', 'no_restock')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT return_qty_bounds CHECK (accepted_quantity IS NULL OR accepted_quantity <= requested_quantity)
);

CREATE INDEX return_items_request_idx ON public.return_items (return_request_id);

-- ---------------------------------------------------------------------------
-- Refunds (simulation-only in MVP; explicit execution mode)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.refunds (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  payment_id UUID NOT NULL REFERENCES public.payments (id) ON DELETE RESTRICT,
  order_id UUID NOT NULL REFERENCES public.orders (id) ON DELETE RESTRICT,
  return_request_id UUID REFERENCES public.return_requests (id) ON DELETE SET NULL,
  refund_reference TEXT NOT NULL,
  refund_amount BIGINT NOT NULL CHECK (refund_amount > 0),
  refund_status TEXT NOT NULL DEFAULT 'requested'
    CHECK (refund_status IN ('requested', 'approved', 'rejected', 'processed_simulated')),
  execution_mode TEXT NOT NULL DEFAULT 'simulated' CHECK (execution_mode IN ('simulated', 'real')),
  reason TEXT,
  approved_by UUID REFERENCES auth.users (id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX refunds_reference_uniq ON public.refunds (refund_reference);
CREATE UNIQUE INDEX refunds_payment_uniq ON public.refunds (payment_id);
CREATE INDEX refunds_order_idx ON public.refunds (order_id);

-- ---------------------------------------------------------------------------
-- Store-level discounts
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.discounts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  store_id UUID NOT NULL REFERENCES public.stores (id) ON DELETE CASCADE,
  discount_name TEXT NOT NULL CHECK (char_length(discount_name) BETWEEN 1 AND 120),
  discount_type TEXT NOT NULL CHECK (discount_type IN ('percentage', 'fixed_amount')),
  discount_value BIGINT NOT NULL CHECK (discount_value > 0),
  minimum_order_amount BIGINT CHECK (minimum_order_amount >= 0),
  maximum_discount_amount BIGINT CHECK (maximum_discount_amount > 0),
  starts_at TIMESTAMPTZ NOT NULL,
  ends_at TIMESTAMPTZ NOT NULL,
  usage_limit INTEGER CHECK (usage_limit > 0),
  discount_status TEXT NOT NULL DEFAULT 'active'
    CHECK (discount_status IN ('draft', 'active', 'paused', 'expired')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT discount_range CHECK (ends_at > starts_at),
  CONSTRAINT percentage_bounds CHECK (discount_type <> 'percentage' OR discount_value BETWEEN 1 AND 100)
);

CREATE INDEX discounts_store_idx ON public.discounts (store_id, discount_status, starts_at, ends_at);

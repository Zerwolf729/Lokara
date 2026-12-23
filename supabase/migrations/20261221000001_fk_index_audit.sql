-- 20261221000001_fk_index_audit.sql
-- Lokara Phase 03 performance remediation (PROJECT_GUIDANCE.md §10.1).
-- Adds FK index support only for columns observed in the actual schema.
-- No indexes are dropped; unused-index findings require workload evidence.
-- Re-runnable (IF NOT EXISTS). Verified against live catalog 2026-12-21.

-- inventory_balances (variant_id) - verified applied
CREATE INDEX IF NOT EXISTS inventory_balances_variant_idx
  ON public.inventory_balances (variant_id);

-- inventory_reservations (variant_id, order_id) - verified applied
CREATE INDEX IF NOT EXISTS inventory_reservations_variant_idx
  ON public.inventory_reservations (variant_id);
CREATE INDEX IF NOT EXISTS inventory_reservations_order_idx
  ON public.inventory_reservations (order_id);

-- stock_movements: only variant_id exists in schema (no order_id).
CREATE INDEX IF NOT EXISTS stock_movements_created_idx
  ON public.stock_movements (created_at DESC);

-- payment_attempts: attempt status lookups
CREATE INDEX IF NOT EXISTS payment_attempts_status_idx
  ON public.payment_attempts (attempt_status, created_at DESC);

-- payment_events: replay/event type lookups
CREATE INDEX IF NOT EXISTS payment_events_type_idx
  ON public.payment_events (event_type, received_at DESC);

-- admin_audit_logs: audit recency lookups
CREATE INDEX IF NOT EXISTS admin_audit_logs_created_idx
  ON public.admin_audit_logs (created_at DESC);

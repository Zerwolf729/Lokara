-- 20261222000001_revoke_residual_truncate_grants.sql
-- Lokara Phase 03 final audit: remove residual TRUNCATE grants that bypass RLS.
--
-- 20261219000004_privilege_harden revoked TRUNCATE on the 11 transaction
-- tables, but two gaps found by the 2026-12-22 independent audit:
--   1. `stores` and `store_members` still had TRUNCATE for authenticated.
--   2. anon still had TRUNCATE on the 6 transaction tables (inherited).
-- TRUNCATE ignores RLS and any SELECT policy — pure data destruction path.
-- All grants removed; app roles need no TRUNCATE on business tables.

REVOKE TRUNCATE ON public.stores FROM anon, authenticated;
REVOKE TRUNCATE ON public.store_members FROM anon, authenticated;

REVOKE TRUNCATE ON
  public.orders,
  public.order_items,
  public.order_status_events,
  public.payments,
  public.payment_attempts,
  public.payment_events,
  public.inventory_balances,
  public.inventory_reservations,
  public.stock_movements,
  public.refunds,
  public.admin_audit_logs
FROM anon, authenticated;

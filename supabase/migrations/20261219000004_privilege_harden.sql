-- 20261219000004_privilege_harden.sql
-- Lokara Phase 03 P0 privilege hardening (PROJECT_GUIDANCE.md §5.4/§5.5):
-- TRUNCATE on transaction/audit tables is granted to authenticated by default
-- bootstrap and BYPASSES RLS entirely. All trusted writes flow through
-- SECURITY DEFINER RPCs (owner postgres) or the service-role Edge Functions,
-- so client roles need no DML on these tables.
--
-- After this migration:
--   authenticated: SELECT only on all transaction/audit tables, plus the
--     explicit column UPDATE grants from 20261219000001 (orders:
--     order_status/buyer_note/updated_at; payments: updated_at) which remain.
--   service_role / postgres-owned RPCs: unchanged, retain full access.

REVOKE TRUNCATE ON public.orders,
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
  FROM authenticated;

REVOKE INSERT, UPDATE, DELETE ON public.orders,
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
  FROM authenticated;

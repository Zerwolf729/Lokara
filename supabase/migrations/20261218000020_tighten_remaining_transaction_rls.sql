-- 20261218000020_tighten_remaining_transaction_rls.sql
-- Lokara P0 remediation (PROJECT_GUIDANCE.md §6.2, continuation):
-- Remove remaining permissive direct client INSERT/UPDATE policies on
-- financial and lifecycle-sensitive tables. Writes to these tables go
-- through trusted RPCs (create_order_from_cart, initiate_payment,
-- process_payment_event) whose bodies enforce ownership and transitions.
DROP POLICY IF EXISTS orders_buyer_insert ON public.orders;
DROP POLICY IF EXISTS orders_buyer_update ON public.orders;
DROP POLICY IF EXISTS order_items_buyer_insert ON public.order_items;
DROP POLICY IF EXISTS payments_buyer_insert ON public.payments;
DROP POLICY IF EXISTS payment_events_buyer_insert ON public.payment_events;
DROP POLICY IF EXISTS inventory_reservations_buyer_insert ON public.inventory_reservations;

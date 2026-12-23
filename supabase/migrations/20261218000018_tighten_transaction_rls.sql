-- 20261218000018_tighten_transaction_rls.sql
-- Lokara P0 remediation (PROJECT_GUIDANCE.md §6.2):
-- Remove direct client UPDATE access to financial and lifecycle-sensitive
-- tables. Ownership-checked INSERT policies are kept because trusted
-- SECURITY INVOKER functions (create_order_from_cart, initiate_payment,
-- transition_order, process_payment_event) run with the caller's RLS in
-- force; their bodies enforce ownership and lifecycle transitions.

DO $$
BEGIN
  DROP POLICY IF EXISTS payments_buyer_update ON public.payments;
  DROP POLICY IF EXISTS inventory_reservations_buyer_update ON public.inventory_reservations;
END;
$$;

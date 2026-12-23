-- 20261221000005_critical_corrections_and_cron.sql
-- Lokara Phase 03 final critical corrections + pg_cron automation.
-- All changes idempotent / non-destructive.

-- ---------------------------------------------------------------------------
-- 1. adjust_inventory: enforce on_hand >= reserved_quantity, lock row first.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.adjust_inventory(
  p_variant UUID,
  p_quantity_delta INTEGER,
  p_reason TEXT,
  p_order_id UUID DEFAULT NULL
)
RETURNS INTEGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor UUID := (SELECT auth.uid());
  v_current INTEGER;
  v_reserved INTEGER;
  v_new INTEGER;
  v_reference_type TEXT;
  v_reference_id UUID;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;

  IF p_quantity_delta = 0 THEN
    RAISE EXCEPTION 'quantity delta must not be zero';
  END IF;

  IF p_reason IS NULL OR char_length(trim(p_reason)) = 0 THEN
    RAISE EXCEPTION 'reason required';
  END IF;

  IF NOT (
    private.has_app_role(v_actor, 'admin')
    OR EXISTS (
      SELECT 1 FROM public.product_variants pv
      JOIN public.products p ON p.id = pv.product_id
      WHERE pv.id = p_variant AND private.can_manage_store(v_actor, p.store_id)
    )
  ) THEN
    RAISE EXCEPTION 'not authorized to adjust inventory for this variant';
  END IF;

  -- Lock the balance row for the duration of the adjustment.
  SELECT b.on_hand_quantity, b.reserved_quantity
  INTO v_current, v_reserved
  FROM public.inventory_balances b
  WHERE b.variant_id = p_variant
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'inventory balance not found for variant';
  END IF;

  v_new := v_current + p_quantity_delta;
  IF v_new < 0 THEN
    RAISE EXCEPTION 'insufficient stock for adjustment';
  END IF;
  -- Never allow on_hand below reserved; reservations must be released first.
  IF v_new < v_reserved THEN
    RAISE EXCEPTION 'adjustment would leave on_hand below reserved (% < %): release reservations first',
      v_new, v_reserved;
  END IF;

  UPDATE public.inventory_balances
  SET on_hand_quantity = v_new, updated_at = now()
  WHERE variant_id = p_variant;

  IF p_order_id IS NOT NULL THEN
    v_reference_type := 'order';
    v_reference_id := p_order_id;
  ELSE
    v_reference_type := 'manual_adjustment';
  END IF;

  INSERT INTO public.stock_movements (
    variant_id, movement_type, quantity_delta,
    reference_type, reference_id, actor_id, reason
  ) VALUES (
    p_variant,
    CASE WHEN p_quantity_delta > 0 THEN 'initial_stock' ELSE 'manual_adjustment' END,
    p_quantity_delta,
    v_reference_type,
    v_reference_id,
    v_actor,
    p_reason
  );

  RETURN v_new;
END;
$$;

REVOKE ALL ON FUNCTION public.adjust_inventory FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.adjust_inventory TO authenticated;

-- ---------------------------------------------------------------------------
-- 2. verify_store: correct resubmission status mapping (resubmission_required
--    should NOT set store_status='draft' or verification_status='rejected').
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.verify_store(
  p_store_id UUID,
  p_decision TEXT,
  p_reason TEXT DEFAULT NULL
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_admin UUID := (SELECT auth.uid());
  v_store RECORD;
  v_verification UUID;
BEGIN
  IF v_admin IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;
  IF NOT private.has_app_role(v_admin, 'admin') THEN
    RAISE EXCEPTION 'admin role required';
  END IF;
  IF p_decision NOT IN ('approved', 'rejected', 'resubmission_required') THEN
    RAISE EXCEPTION 'invalid decision';
  END IF;

  SELECT * INTO v_store FROM public.stores WHERE id = p_store_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'store not found';
  END IF;

  SELECT id INTO v_verification FROM public.store_verifications
  WHERE store_id = p_store_id ORDER BY created_at DESC LIMIT 1;

  UPDATE public.stores SET
    verification_status = CASE p_decision
      WHEN 'approved' THEN 'verified'
      WHEN 'rejected' THEN 'rejected'
      ELSE 'resubmission_required'
    END,
    store_status = CASE p_decision
      WHEN 'approved' THEN 'active'
      WHEN 'resubmission_required' THEN 'pending_verification'
      ELSE 'draft'
    END,
    updated_at = now()
  WHERE id = p_store_id;

  IF v_verification IS NOT NULL THEN
    UPDATE public.store_verifications SET
      verification_status = CASE p_decision
        WHEN 'approved' THEN 'approved'
        WHEN 'rejected' THEN 'rejected'
        ELSE 'resubmission_required'
      END,
      reviewer_id = v_admin,
      reviewed_at = now(),
      rejection_reason = CASE WHEN p_decision = 'rejected' THEN p_reason ELSE NULL END,
      updated_at = now()
    WHERE id = v_verification;
  END IF;

  INSERT INTO public.admin_audit_logs (
    admin_id, action_type, target_type, target_id, reason
  ) VALUES (
    v_admin, 'verify_store', 'store', p_store_id,
    format('decision=%s reason=%s', p_decision, COALESCE(p_reason, ''))
  );

  INSERT INTO public.notifications (user_id, notification_type, title, body, reference_type, reference_id)
  VALUES (
    v_store.owner_id, 'store_verification', 'Verifikasi toko diperbarui',
    'Keputusan verifikasi toko Anda: ' || p_decision || '.',
    'store', p_store_id
  );

  RETURN TRUE;
END;
$$;

REVOKE ALL ON FUNCTION public.verify_store FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.verify_store TO authenticated;

-- ---------------------------------------------------------------------------
-- 3. simulate_refund: enforce cumulative partial-refund validation,
--    lock payment row, idempotency by (payment_id, refund_amount) for
--    partial refunds, and prevent duplicate identical refunds.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.simulate_refund(
  p_order_id UUID,
  p_refund_amount BIGINT,
  p_reason TEXT DEFAULT NULL,
  p_return_request_id UUID DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_admin UUID := (SELECT auth.uid());
  v_order RECORD;
  v_payment RECORD;
  v_already_refunded BIGINT;
  v_new_refund UUID;
BEGIN
  IF v_admin IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;
  IF NOT private.has_app_role(v_admin, 'admin') THEN
    RAISE EXCEPTION 'admin role required';
  END IF;

  SELECT * INTO v_order FROM public.orders WHERE id = p_order_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'order not found';
  END IF;

  SELECT * INTO v_payment FROM public.payments
  WHERE order_id = p_order_id AND payment_status = 'paid'
  ORDER BY created_at DESC LIMIT 1
  FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'no paid payment for this order';
  END IF;

  IF p_refund_amount <= 0 OR p_refund_amount > v_payment.amount THEN
    RAISE EXCEPTION 'refund amount must be positive and not exceed the paid amount';
  END IF;

  -- Cumulative refunded amount from processed simulated refunds.
  SELECT COALESCE(SUM(refund_amount), 0)
  INTO v_already_refunded
  FROM public.refunds
  WHERE payment_id = v_payment.id
    AND refund_status IN ('processed_simulated', 'completed');

  IF v_already_refunded + p_refund_amount > v_payment.amount THEN
    RAISE EXCEPTION 'cumulative refund exceeds paid amount (already refunded %)', v_already_refunded;
  END IF;

  -- Idempotency: exact duplicate request returns existing refund.
  SELECT id INTO v_new_refund
  FROM public.refunds
  WHERE payment_id = v_payment.id
    AND refund_amount = p_refund_amount
    AND refund_status IN ('processed_simulated', 'completed')
    AND COALESCE(return_request_id, NULL) IS NOT DISTINCT FROM p_return_request_id
    AND COALESCE(reason, '') IS NOT DISTINCT FROM COALESCE(p_reason, '')
  LIMIT 1;
  IF v_new_refund IS NOT NULL THEN
    RETURN v_new_refund;
  END IF;

  INSERT INTO public.refunds (
    payment_id, order_id, return_request_id, refund_reference,
    refund_amount, refund_status, execution_mode, reason, approved_by
  ) VALUES (
    v_payment.id, p_order_id, p_return_request_id,
    'RFD-' || v_order.order_number || '-' || substr(gen_random_uuid()::text, 1, 8),
    p_refund_amount, 'processed_simulated', 'simulated',
    COALESCE(p_reason, 'admin simulated refund'), v_admin
  )
  RETURNING id INTO v_new_refund;

  INSERT INTO public.admin_audit_logs (
    admin_id, action_type, target_type, target_id, reason
  ) VALUES (
    v_admin, 'simulate_refund', 'order', p_order_id, COALESCE(p_reason, 'simulated refund')
  );

  RETURN v_new_refund;
END;
$$;

REVOKE ALL ON FUNCTION public.simulate_refund FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.simulate_refund TO authenticated;

-- ---------------------------------------------------------------------------
-- 4. pg_cron: schedule release_expired_reservations every minute (idempotent).
-- ---------------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Remove any pre-existing jobs with this name (duplicate-safe).
DO $$
DECLARE
  v_job_id bigint;
BEGIN
  SELECT jobid INTO v_job_id FROM cron.job WHERE jobname = 'lokara_release_expired_reservations';
  IF v_job_id IS NOT NULL THEN
    PERFORM cron.unschedule(v_job_id);
  END IF;
END;
$$;

SELECT cron.schedule('lokara_release_expired_reservations', '* * * * *',
  $$SELECT public.release_expired_reservations();$$);

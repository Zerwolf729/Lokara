-- 20261220000003_payment_attempt_reservation.sql
-- Lokara Phase 03 payment race remediation (PROJECT_GUIDANCE.md §9.2):
-- atomic payment-attempt reservation so concurrent initiate-payment requests
-- cannot create duplicate provider transactions or exceed the attempt cap.
--
-- Single transaction:
--   1. Lock the payment row (FOR UPDATE) — serializes concurrent callers.
--   2. Idempotent replay: same (payment_id, request_idempotency_key) returns
--      the existing attempt instead of creating a new one.
--   3. Enforce the attempt cap (3 total attempts) transactionally.
--   4. Insert the attempt row before the external provider call, so a
--      crashed/retried request never double-fires the provider.
--
-- Buyer ownership is enforced inside the function, so it is safe to expose
-- to authenticated buyers. service_role remains usable for server recovery.
-- Idempotent: safe to re-run.

CREATE OR REPLACE FUNCTION public.reserve_payment_attempt(
  p_payment_id UUID,
  p_request_idempotency_key TEXT,
  p_provider TEXT DEFAULT 'midtrans'
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_buyer UUID := (SELECT auth.uid());
  v_payment RECORD;
  v_order RECORD;
  v_existing RECORD;
  v_attempts INTEGER;
  v_next_number INTEGER;
  v_attempt RECORD;
BEGIN
  IF p_request_idempotency_key IS NULL OR char_length(p_request_idempotency_key) = 0 THEN
    RAISE EXCEPTION 'request_idempotency_key required';
  END IF;

  IF v_buyer IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;

  SELECT * INTO v_payment
  FROM public.payments
  WHERE id = p_payment_id
  FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'payment not found';
  END IF;

  SELECT * INTO v_order
  FROM public.orders
  WHERE id = v_payment.order_id
  FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'payment order not found';
  END IF;

  IF v_order.buyer_id <> v_buyer THEN
    RAISE EXCEPTION 'payment does not belong to authenticated buyer';
  END IF;

  -- Idempotent replay: same key -> existing attempt, no duplicate creation.
  SELECT * INTO v_existing
  FROM public.payment_attempts
  WHERE payment_id = p_payment_id
    AND request_idempotency_key = p_request_idempotency_key
  LIMIT 1;
  IF FOUND THEN
    RETURN jsonb_build_object(
      'duplicate', TRUE,
      'attempt_id', v_existing.id,
      'attempt_number', v_existing.attempt_number,
      'attempt_status', v_existing.attempt_status,
      'provider_reference', v_existing.provider_reference,
      'request_reference', v_existing.request_reference
    );
  END IF;

  SELECT count(*), COALESCE(max(attempt_number), 0)
    INTO v_attempts, v_next_number
  FROM public.payment_attempts
  WHERE payment_id = p_payment_id;

  IF v_attempts >= 3 THEN
    RAISE EXCEPTION 'maximum payment attempts reached for this payment';
  END IF;

  v_next_number := v_next_number + 1;

  INSERT INTO public.payment_attempts (
    payment_id, attempt_number, request_idempotency_key,
    attempt_status, created_at, updated_at
  ) VALUES (
    p_payment_id, v_next_number, p_request_idempotency_key,
    'pending', now(), now()
  )
  RETURNING * INTO v_attempt;

  RETURN jsonb_build_object(
    'duplicate', FALSE,
    'attempt_id', v_attempt.id,
    'attempt_number', v_attempt.attempt_number,
    'attempt_status', v_attempt.attempt_status
  );
END;
$$;

REVOKE ALL ON FUNCTION public.reserve_payment_attempt FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.reserve_payment_attempt TO authenticated, service_role;

-- service_role posts the provider response back onto the reserved attempt.
GRANT UPDATE (provider_reference, attempt_status, request_reference, updated_at)
  ON public.payment_attempts TO service_role;

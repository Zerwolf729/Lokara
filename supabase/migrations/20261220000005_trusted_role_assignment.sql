-- 20261220000005_trusted_role_assignment.sql
-- Lokara Phase 03: trusted role assignment for test accounts.
--
-- Creates admin-guarded SECURITY DEFINER functions so roles can only be
-- granted through a trusted, audited administrative path (never through
-- user-editable metadata, per PROJECT_GUIDANCE.md §8.2 and §14 safety rules).
--
-- Two functions:
--   1. bootstrap_admin(p_user_id) — service_role only; used once to seed the
--      first admin. Idempotent.
--   2. assign_user_role(p_user_id, p_role, p_reason) — admin caller only.
--      Audited in admin_audit_logs.

CREATE OR REPLACE FUNCTION public.bootstrap_admin(p_user_id UUID)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF current_setting('role', true) <> 'service_role' THEN
    RAISE EXCEPTION 'service_role only';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM auth.users WHERE id = p_user_id) THEN
    RAISE EXCEPTION 'user not found';
  END IF;

  INSERT INTO public.user_roles (user_id, role)
  VALUES (p_user_id, 'admin')
  ON CONFLICT (user_id, role) WHERE revoked_at IS NULL DO NOTHING;

  RETURN TRUE;
END;
$$;

REVOKE ALL ON FUNCTION public.bootstrap_admin FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.bootstrap_admin TO service_role;

CREATE OR REPLACE FUNCTION public.assign_user_role(
  p_user_id UUID,
  p_role TEXT,
  p_reason TEXT DEFAULT NULL
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor UUID := (SELECT auth.uid());
  v_reason TEXT := p_reason;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'authentication required';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.user_roles
    WHERE user_id = v_actor AND role = 'admin' AND revoked_at IS NULL
  ) THEN
    RAISE EXCEPTION 'caller is not an admin';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM auth.users WHERE id = p_user_id) THEN
    RAISE EXCEPTION 'user not found';
  END IF;
  IF p_role NOT IN ('buyer', 'seller', 'admin') THEN
    RAISE EXCEPTION 'invalid role';
  END IF;

  IF v_reason IS NULL THEN
    v_reason := 'role assignment by admin';
  END IF;

  INSERT INTO public.admin_audit_logs (
    admin_id, action_type, target_type, target_id, after_snapshot, reason
  ) VALUES (
    v_actor, 'assign_role', 'user_role', p_user_id,
    jsonb_build_object('role', p_role), v_reason
  );

  INSERT INTO public.user_roles (user_id, role)
  VALUES (p_user_id, p_role)
  ON CONFLICT (user_id, role) WHERE revoked_at IS NULL DO NOTHING;

  RETURN TRUE;
END;
$$;

REVOKE ALL ON FUNCTION public.assign_user_role FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.assign_user_role TO authenticated, service_role;

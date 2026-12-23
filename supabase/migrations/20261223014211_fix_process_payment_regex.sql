-- 20261223014211_fix_process_payment_regex.sql
-- Lokara Phase 03 — CRIT-01 live fix (applied remotely 2026-12-23 via
-- Supabase MCP apply_migration, remote version 20261223014211, name
-- `fix_process_payment_regex`, project xjdninjkieutaqjswfdw).
--
-- The gross_amount guard in process_payment_event used a plain-quoted
-- pattern with a literal backslash-dot, which PostgreSQL reads as a
-- backslash + dot class and rejects decimal strings such as '100000.00'.
-- This migration rewrites the live function definition in place,
-- replacing the broken guard with a bracket-class literal-dot pattern.
--
-- Live-verified: '100000.00' now passes the guard; negative values are
-- still rejected by the subsequent positive-amount check.

DO $outer$
DECLARE v_def TEXT;
BEGIN
  SELECT pg_get_functiondef(p.oid) INTO v_def
  FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
  WHERE n.nspname = 'public' AND p.proname = 'process_payment_event';
  IF v_def IS NULL THEN
    RAISE EXCEPTION 'process_payment_event not found';
  END IF;
  v_def := replace(v_def, $q$'^[0-9]+(\.[0-9]+)?$'$q$, $q$'^[0-9]+([.][0-9]+)?$'$q$);
  IF position('[.]' IN v_def) = 0 THEN
    RAISE EXCEPTION 'regex replacement did not apply';
  END IF;
  EXECUTE v_def;
END
$outer$;

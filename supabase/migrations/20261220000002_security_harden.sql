-- 20261220000002_security_harden.sql
-- Lokara Phase 03 security hardening (PROJECT_GUIDANCE.md §6.5 Advisor findings).
-- Applied via Supabase MCP apply_migration to project xjdninjkieutaqjswfdw.
-- Scoped hardening only; no data mutation; Lokara-owned RPC grants untouched.

-- Fix: function_search_path_mutable WARN on private.update_updated_at_column.
ALTER FUNCTION private.update_updated_at_column() SET search_path = '';

-- Fix: anon/authenticated EXECUTE on system SECURITY DEFINER helpers.
-- Only these four functions were verified anon-executable with prosecdef=true.
REVOKE EXECUTE ON FUNCTION public.rls_auto_enable() FROM anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.st_estimatedextent(text, text, text, boolean) FROM anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.st_estimatedextent(text, text, text) FROM anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.st_estimatedextent(text, text) FROM anon, authenticated;

-- Fix: rls_disabled_in_public on public.spatial_ref_sys (PostGIS reference table).
-- No Lokara data; block client role access instead of enabling RLS on extension table.
REVOKE ALL ON TABLE public.spatial_ref_sys FROM anon, authenticated;

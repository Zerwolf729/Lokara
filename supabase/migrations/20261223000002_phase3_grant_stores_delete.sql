-- Phase 3: stores DELETE grant for authenticated role.
--
-- Applied remotely via MCP apply_migration on 2026-12-23 (migration name
-- `phase3_grant_stores_delete`, project xjdninjkieutaqjswfdw, result
-- success:true). This file documents the applied change so the local
-- migrations directory reflects the remote registry.
--
-- Purpose: allow authenticated actors to delete rows in public.stores.
-- RLS on stores still governs which rows are deletable; this grant only
-- removes the table-level privilege gap. No RLS policy is modified.

GRANT DELETE ON public.stores TO authenticated;

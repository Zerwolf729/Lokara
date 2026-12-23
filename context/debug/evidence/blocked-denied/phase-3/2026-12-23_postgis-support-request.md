# Support Request — PostGIS `supabase_admin` Owner Blocker

**Project:** Lokara (`xjdninjkieutaqjswfdw`, production)
**Date prepared:** 2026-12-23
**Owner/session:** project Owner / engineering session
**Approach:** dashboard SQL Editor as `supabase_admin` OR Supabase Support action

## 1. Asked action

Move PostGIS extension objects from schema `public` to schema `extensions` while preserving:
- `stores.location` column (`geography` type), its data, indexes, dependent views/functions, and application functionality
- All PostGIS columns/tables using `geometry`/`geography`
- Data API (anon/authenticated) behavior after schema move
- Security Advisor findings about `spatial_ref_sys` DML/TRUNCATE/TRIGGER/REFERENCES/MAINTAIN grants and `st_estimatedextent` EXECUTE

## 2. Evidence

- PostGIS v3.3.7 installed in schema `public` (owner `supabase_admin`).
- `public.spatial_ref_sys` — the one public table without RLS; owned by `supabase_admin`.
- `public.stores.location` uses `geography`; Lokara has a real PostGIS dependency.
- `st_estimatedextent` 3 overloads are SECURITY DEFINER and flagged for anon/authenticated execution.
- Verification queries (run as `postgres`):
  ```sql
  SELECT extname, extversion, extnamespace::regnamespace
  FROM pg_extension WHERE extname = 'postgis';
  SELECT table_schema, table_name, column_name, udt_name
  FROM information_schema.columns
  WHERE udt_name IN ('geometry','geography','raster');
  SELECT p.oid::regprocedure, p.proconfig
  FROM pg_proc p WHERE p.prosrc ~* '\m(st_\w+|geometry|geography)\M';
  ```
- `postgres` session revokes on these objects are no-ops (owner `supabase_admin`); platform documents Support move preserves objects in a transaction; self-managed drop/recreate destroys dependent PostGIS objects and is not appropriate for `stores.location`.

## 3. Risks / known limits

- Do NOT `SET ROLE supabase_admin`.
- Do NOT drop PostGIS or run `DROP EXTENSION postgis CASCADE`.
- Do NOT add unremovable trigger workarounds.
- Do NOT repeatedly retry RLS enablement or REVOKE as `postgres` (documented no-op).
- Supabase docs: moving PostGIS through Support preserves columns, data, indexes, dependent views in a transaction.

## 4. Verification after move

- `has_table_privilege('authenticated','public.spatial_ref_sys','DELETE')` = false (and DML/TRUNCATE/TRIGGER/REFERENCES).
- `has_table_privilege('authenticated','public.stores','SELECT')` = true (unchanged).
- `st_estimatedextent` EXECUTE not granted to anon/authenticated/PUBLIC.
- `st_distance` / `st_within` geography queries on `stores.location` return same results as before move.
- RLS policies on `stores` unchanged and passing acceptance tests.
- Security Advisor no longer flags `spatial_ref_sys` DML/TRUNCATE/trigger grants nor `st_estimatedextent` EXECUTE for anon/authenticated.

## 5. Classification

`BLOCKED_PLATFORM` — owner-level `supabase_admin` restriction; authorized alternatives exhausted (`execute_sql`, CLI, migration revokes all no-op as `postgres`). Ticket required before reclassification.

## 6. Ticket fields (prepared for submit)

- Title: Move PostGIS from `public` to `extensions` schema — Lokara project `xjdninjkieutaqjswfdw`
- Severity: security / platform-owned object access
- Body: include sections 1–4 above plus the PostgreSQL version and PostGIS columns inventory once `execute_sql`/CLI can run them.

-- 20261223000001_phase3_revoke_references_trigger_grants.sql
-- Lokara Phase 03 — revoke REFERENCES/TRIGGER/MAINTAIN from app roles on public tables.
--
-- Verified live 2026-12-23: information_schema.role_table_grants shows 44
-- REFERENCES and 44 TRIGGER grants each for anon and authenticated across
-- public tables. Neither privilege is needed by any application operation:
-- REFERENCES only supports foreign-key creation, TRIGGER only supports trigger
-- creation/ownership (app roles never own triggers), and MAINTAIN is not used.
-- Both bypass ordinary RLS column/row checks in some operational paths and are
-- default-granted broad privileges that should never reach app roles.
--
-- Idempotent. Keeps existing SELECT/INSERT/UPDATE/DELETE and all RLS policies.

REVOKE REFERENCES, TRIGGER, MAINTAIN ON ALL TABLES IN SCHEMA public
FROM anon, authenticated;

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
REVOKE REFERENCES, TRIGGER, MAINTAIN ON TABLES
FROM anon, authenticated;
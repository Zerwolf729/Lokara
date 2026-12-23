-- 01_foundation_extensions.sql
-- Lokara Phase 03 Database Migration: Extensions, Schemas, and Utilities

CREATE EXTENSION IF NOT EXISTS "pg_trgm";
CREATE EXTENSION IF NOT EXISTS "unaccent";
CREATE EXTENSION IF NOT EXISTS "postgis";

CREATE SCHEMA IF NOT EXISTS private;

-- Common updated_at trigger function
CREATE OR REPLACE FUNCTION private.update_updated_at_column()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$;

GRANT USAGE ON SCHEMA private TO postgres, service_role;
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;

-- Phase 3 verification queries (read-only)
-- 1. Process payment event: atomicity check - CTE structure and GET DIAGNOSTICS
SELECT p.proname,
       length(p.prosrc) AS src_len,
       (p.prosrc ~ 'WITH consumed') AS has_consumed_cte,
       (p.prosrc ~ 'GET DIAGNOSTICS') AS has_get_diagnostics,
       (p.prosrc ~ 'ROW_COUNT\(\)') AS has_row_count_func,
       (p.prosrc ~ 'v_needs_reconciliation') AS has_reconciliation_flag
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname = 'public'
  AND p.proname IN ('process_payment_event', 'simulate_order_cancellation', 'transition_order');

-- 2. Midtrans webhook fraud validation
SELECT p.proname,
       (p.prosrc ~ 'fraud_status') AS checks_fraud,
       (p.prosrc ~ 'deny') AS rejects_deny,
       (p.prosrc ~ 'challenge') AS handles_challenge,
       (p.prosrc ~ 'status_code.*200') AS requires_200,
       (p.prosrc ~ 'authorize.*pending') AS maps_authorize_to_pending
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname = 'public'
  AND p.proname IN ('initiate_payment', 'midtrans_webhook_handler', 'process_payment_event')
  AND p.prokind = 'f';

-- 3. Payment idempotency - unique constraints
SELECT c.conname, c.contype, pg_get_constraintdef(c.oid) AS def
FROM pg_constraint c
JOIN pg_class t ON t.oid = c.conrelid
JOIN pg_namespace n ON n.oid = t.relnamespace
WHERE n.nspname = 'public'
  AND t.relname = 'payments'
  AND c.contype = 'u';

-- 4. Admin audit log SELECT grant
SELECT has_table_privilege('authenticated', 'public.admin_audit_logs', 'SELECT') AS auth_select,
       has_table_privilege('anon', 'public.admin_audit_logs', 'SELECT') AS anon_select;

-- 5. SECURITY DEFINER functions audit
SELECT p.proname,
       p.prosecdef AS secdef,
       p.proconfig,
       p.proacl
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname = 'public'
  AND p.proname NOT IN ('st_estimatedextent', 'st_distance', 'st_area', 'st_length', 'st_transform')
  AND p.prosecdef = true
ORDER BY p.proname;

-- 6. PostGIS status
SELECT extname, extversion, extnamespace::regnamespace AS schema
FROM pg_extension WHERE extname = 'postgis';

SELECT n.nspname, c.relname
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public'
  AND c.relname IN ('spatial_ref_sys', 'geography_columns', 'geometry_columns');

-- 7. Stores table grants
SELECT grantee, privilege_type
FROM information_schema.table_privileges
WHERE table_schema = 'public'
  AND table_name = 'stores'
  AND grantee IN ('authenticated', 'anon', 'service_role')
ORDER BY grantee, privilege_type;

-- 8. RLS on all tables
SELECT schemaname, tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY rowsecurity, tablename;

-- 9. Payment table structure
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'payments'
ORDER BY ordinal_position;

-- 10. Edge Function versions
SELECT name, version, verify_jwt
FROM edge_functions
WHERE name IN ('initiate-payment', 'midtrans-webhook');

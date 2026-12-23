SELECT p.proname,
       length(p.prosrc) AS src_len,
       (p.prosrc ~ '\\\\.') AS has_double_backslash_dot,
       (p.prosrc ~ 'GRANT') AS unused,
       position('LEAST' IN p.prosrc) AS has_least
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname = 'public' AND p.proname = 'process_payment_event';

-- 20261221000008_cron_history_cleanup.sql
-- Lokara Phase 03: safe daily execution-history cleanup with documented retention.
-- Retention: 14 days of cron.job_run_details rows (documented in PROJECT_GUIDANCE.md §18.5).
-- Does NOT duplicate or modify the existing `lokara_release_expired_reservations` job.

CREATE OR REPLACE FUNCTION public.prune_cron_job_run_details(p_retention_days integer DEFAULT 14)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_pruned integer;
BEGIN
  IF p_retention_days < 1 THEN
    RAISE EXCEPTION 'retention must be at least 1 day, got %', p_retention_days;
  END IF;

  DELETE FROM cron.job_run_details
  WHERE end_time < now() - make_interval(days => p_retention_days);

  GET DIAGNOSTICS v_pruned = ROW_COUNT;
  RETURN v_pruned;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.prune_cron_job_run_details(integer) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.prune_cron_job_run_details(integer) TO service_role;

SELECT cron.schedule(
  'lokara_cron_history_cleanup',
  '15 3 * * *',
  $cron$SELECT public.prune_cron_job_run_details(14)$cron$
);

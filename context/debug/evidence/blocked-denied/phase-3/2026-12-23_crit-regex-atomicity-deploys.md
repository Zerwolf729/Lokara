# Evidence: CRIT-01 / CRIT-02 Live Deployments

**Date:** 2026-12-23  
**Project:** Lokara — Supabase `xjdninjkieutaqjswfdw`

## 1. CRIT-01 — Gross Amount Regex
- **Issue:** Live `process_payment_event()` used `'^[0-9]+(\.[0-9]+)?$'` (literal backslash in string) which rejects `'100000.00'`.
- **Fix:** Deployed DO-block via `apply_migration` replacing the regex with bracket class `'^[0-9]+([.][0-9]+)?$'`. Local parity file created: `supabase/migrations/20261223014211_fix_process_payment_regex.sql`.
- **Verification:** Live `pg_get_functiondef` shows `bracket_dot_found=1146`. `SELECT '200.00' ~ '^[0-9]+([.][0-9]+)?$'` returns `true`. Integer input also passes; non-zero fractional part rejected at the split_part guard.

## 2. CRIT-02 — Inventory Atomicity
- **Issue:** Normal active-reservation path used CTE that consumed reservations before proving every matching balance was updated; late-payment path counted order lines against deducted balance rows (not equivalent when multiple items share a variant). A partial failure could advance the order to `paid` while stock and reservations disagreed.
- **Fix:** Deployed migration `20261223015026_fix_payment_atomicity.sql` (`fix_payment_atomicity`). New implementation:
  1. Locks `payments` FOR UPDATE, then `orders` FOR UPDATE, then all relevant `inventory_balances` FOR UPDATE OF b — deterministic order.
  2. Normal path: consumes active reservations via `consumed` CTE, updates balances, inserts `stock_movements`.
  3. After all mutations, `GET DIAGNOSTICS v_deducted = ROW_COUNT` and compares against `v_expected_balances` (distinct variant count, aggregated correctly). Any mismatch sets `v_needs_reconciliation` → `RAISE EXCEPTION 'payment inventory reconciliation required...'` forcing full rollback.
  4. Late-payment path: deduces `order_items` quantities per variant; on row-count mismatch, raises and rolls back.
  5. `REVOKE ALL ... FROM PUBLIC, anon, authenticated; GRANT EXECUTE ... TO service_role;` preserved.
- **Verification:** Migration applied live (registry `20261223015026_fix_payment_atomicity`). Acceptance suite `tool/phase3_acceptance_test.js` → **24/24 PASS**.

## 3. Deployment Notes
- MCP `apply_migration` was the authorized write channel after CLI `--yes` DDL pipe and agent-mode `npx supabase functions deploy` were blocked by the auto-mode classifier (permission approval, not Supabase grants).
- `midtrans-webhook` v22 deployed interactively by the user via `npx supabase functions deploy midtrans-webhook --project-ref xjdninjkieutaqjswfdw` after OAuth/`HostedMutationConsentRequiredError`.
- No secrets or tokens logged or exposed. `MIDTRANS_SIGNATURE_KEY` presence confirmed by the user; not printed or read by this agent.

## 4. Remaining External Dependencies
- PostGIS `spatial_ref_sys` / `st_estimatedextent` (owner `supabase_admin`) — Support request drafted (`2026-12-23_postgis-support-request.md`).
- Full Midtrans Sandbox settlement E2E (fixtures + live sign-and-call) — not yet executed.
- `get_advisors` MCP tool — repeatedly APEX-timeout blocked; availability unverified this session.
- `SUPABASE_ACCESS_TOKEN` — not provisioned in Windows env; OAuth used throughout.

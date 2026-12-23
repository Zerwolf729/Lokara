# Evidence: MAJ-01 Webhook v22 Deployment & CRIT-01/CRIT-02 Fixes

**Date:** 2026-12-23  
**Project Ref:** `xjdninjkieutaqjswfdw`  
**Author:** Claude Code (Authenticated via OAuth Zerwolf729)

## Summary of Changes
1. **MAJ-01 (Webhook Fraud Validation):** `midtrans-webhook` Edge Function deployed as **v22** (ACTIVE 2026-12-23 02:47:25 UTC). Implemented strict validation for `fraud_status` (rejecting deny/challenge/unknown on settlement/capture, permitting empty/accept).
2. **CRIT-01 (Gross Amount Regex):** Deployed migration `20261223014211_fix_process_payment_regex.sql` with bracket-class regex `^[0-9]+([.][0-9]+)?$`. Live verified with `SELECT '200.00' ~ '...'` (true).
3. **CRIT-02 (Payment Atomicity):** Deployed migration `20261223015026_fix_payment_atomicity.sql`. Re-ordered row locking (`FOR UPDATE` on payments -> orders -> balances) and enforced strict `ROW_COUNT` reconciliation checks in `process_payment_event()`, throwing exceptions and triggering full transaction rollback on any stock deduction mismatch.
4. **SECURITY DEFINER Audit (MAJ-05):** Verified via live `pg_proc` query that all 14 application SECURITY DEFINER functions have `search_path=''` and proper `anon_exec=false` restrictions.

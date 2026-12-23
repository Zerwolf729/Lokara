
# PHASE 3 — SUPABASE ISSUES, REMEDIATION & FINAL HANDOFF

**Project:** Lokara  
**Supabase Project Ref:** `xjdninjkieutaqjswfdw`  
**Region:** `ap-southeast-1`  
**Last Live Review:** 2026-12-23  
**Scope:** Phase 3 backend completion and verification only. Do not implement Phase 4–6.

> **Authority:** This document is the operational reference for Phase 3 remediation. Preserve approved Phase 1–2 requirements, domain rules, and existing application behavior. Do not introduce unrelated redesigns.
>
> **Evidence rule:** Revalidate live state before making changes. A migration being applied, an Edge Function being ACTIVE, or a test passing alone does not prove complete end-to-end correctness.

---

## 1. Current Live Baseline

The Supabase project is `ACTIVE_HEALTHY`, running PostgreSQL `17.12.0.009`.

| Item | Latest observed state |
|---|---|
| Project | ACTIVE_HEALTHY |
| PostGIS | 3.3.7, installed in `public` |
| PostGIS dependency | `public.stores.location` uses `geography` |
| `spatial_ref_sys` | RLS disabled; platform-owned |
| `initiate-payment` | v20 ACTIVE, `verify_jwt=true` |
| `midtrans-webhook` | v22 ACTIVE, `verify_jwt=false` |
| CRIT-01 | RESOLVED |
| CRIT-02 | RESOLVED |
| CRIT-03 | ACCEPTED_PLATFORM_LIMITATION |
| MAJ-01–MAJ-07 | IMPLEMENTED / DEPLOYED |
| Local/remote migration parity | Requires final reconciliation |
| Midtrans Sandbox E2E | Pending |
| Full integration acceptance | Pending remaining evidence |

### Security Advisor snapshot

Latest live inspection reports:

- **1 Critical:** RLS disabled on `public.spatial_ref_sys`.
- **6 Warning categories:** PostGIS SECURITY DEFINER functions, Leaked Password Protection, Auth RLS initialization plans, application SECURITY DEFINER functions, PostGIS in `public`, and multiple permissive policies.
- **2 Info categories:** unindexed foreign keys and unused indexes.

The remaining Critical is the known PostGIS platform limitation. Do not reopen completed application Critical remediations because of this finding.

Advisor warnings are not automatically exploitable vulnerabilities. Review their actual ownership, grants, RLS behavior, and application impact before proposing changes.

---

## 2. Critical Issues — Final Status

### CRIT-01 — Payment Gross Amount Validation

**Status: RESOLVED / DEPLOYED / VERIFIED**

Migration: `20261223014211_fix_process_payment_regex.sql`

The live `process_payment_event()` uses the corrected expression:

```sql
v_gross !~ '^[0-9]+([.][0-9]+)?$'
```

The implementation validates:
- Positive gross amount.
- Valid numeric format.
- Zero-only fractional digits where required.
- Integer conversion and overflow.
- Exact payment amount.
- Currency when supplied.

Live verification confirms:
- `'200.00'` is accepted.
- `'100000'` is accepted.
- Non-zero fractional values are rejected.
- The bracket-class decimal expression avoids escaped-literal regex errors.

**Agent instructions:**
- Preserve the deployed implementation.
- Do not revert the regex.
- Do not rewrite the payment function without concrete evidence of a regression.
- Only make further changes if new reproducible failures are found.

### CRIT-02 — Payment and Inventory Transaction Atomicity

**Status: RESOLVED / DEPLOYED / VERIFIED**

Migration: `20261223015026_fix_payment_atomicity.sql`

The corrected implementation addresses both normal reservation and late-payment inventory paths.

Verified safeguards include:
- Consistent payment, order, reservation, and inventory locking.
- Aggregation by `variant_id` to handle multiple order items referencing the same variant.
- Validation of expected inventory balance rows and quantities.
- `GET DIAGNOSTICS ... ROW_COUNT` checks against expected row counts.
- Exceptions on unexpected row-count mismatches.
- Transaction rollback when validation or mutation fails.
- Inventory reservations, balances, stock movements, payment, and order transitions remain transactionally consistent.

The acceptance suite passed **24/24 tests**.

**Agent instructions:**
- Preserve the deployed atomicity implementation.
- Do not reintroduce the previous consume-before-validation CTE behavior.
- Do not compare unrelated order-item counts with distinct inventory balance counts.
- Do not mark payment/order as successful when inventory mutations are incomplete.
- Do not repeat completed implementation work without a reproducible defect.

**Remaining qualification:** Full live database concurrency and Midtrans Sandbox end-to-end evidence must remain separate from the 24/24 acceptance result.

### CRIT-03 — PostGIS `spatial_ref_sys` RLS

**Status: ACCEPTED_PLATFORM_LIMITATION**

Live observations:
- PostGIS 3.3.7 is installed in `public`.
- `public.spatial_ref_sys` is owned by `supabase_admin`.
- RLS is disabled.
- Security Advisor reports one remaining Critical.
- `public.stores.location` depends on PostGIS `geography`.

The user has explicitly decided not to request Supabase Support because of the project deadline and plan constraints.

**Final decision: Leave the existing PostGIS installation unchanged for this phase.**

Do not:
- Request or wait for Supabase Support.
- Retry owner-restricted `ALTER TABLE ... ENABLE ROW LEVEL SECURITY` or `REVOKE` operations.
- Attempt `SET ROLE supabase_admin`.
- Add trigger workarounds.
- Run `DROP EXTENSION postgis CASCADE`.
- Disable PostGIS or manually recreate its objects.
- Modify `stores.location`, spatial indexes, or dependent objects merely to clear Advisor warnings.

These actions risk breaking the application's geographic functionality and existing dependencies.

Document the remaining platform-owned finding as an accepted limitation. Revisit only if the platform provides a safe, supported migration path and the project owner explicitly authorizes it.

---

## 3. Major Issues — Final Status

All seven major remediation items have been implemented and deployed based on the latest implementation evidence.

### MAJ-01 — Midtrans Webhook Validation

**Status: IMPLEMENTED / DEPLOYED — Sandbox E2E pending**

Live function: `midtrans-webhook` v22 ACTIVE, `verify_jwt=false`.

Current safeguards:
- Validates Midtrans SHA-512 signatures.
- Maps `authorize` to `pending`, never directly to paid.
- Handles `settlement` and applicable `capture` events.
- Rejects invalid or non-accepted supplied fraud statuses.
- Validates successful status codes.
- Does not require `fraud_status` for payment methods where Midtrans legitimately omits it.

Preserve:
- Signature verification.
- Order/payment reference validation.
- Gross amount and currency checks.
- Provider transaction identity.
- Out-of-order notification protection.
- Idempotent event processing.

Do not map authorization to settlement. Do not silently use `"na"` as a successful provider transaction ID.

**Remaining test evidence:** Full authorized Midtrans Sandbox E2E, including signature validation, payment status combinations, duplicate notifications, and out-of-order events.

### MAJ-02 — Payment Initiation Idempotency

**Status: IMPLEMENTED / DEPLOYED**

Implemented safeguards:
- Persisted `payments.idempotency_key`.
- Unique order/idempotency constraint.
- Partial unique index for one active payment per order.
- Order locking with `FOR UPDATE`.
- Same-key replay handling.
- `ON CONFLICT DO NOTHING` race fallback.

Relevant objects:
- `payments_order_idempotency_uniq`
- `payments_order_active_uniq`

Preserve historical failed/expired payment records and valid retry behavior. Do not replace the partial unique constraint with unconditional `UNIQUE(order_id)`.

### MAJ-03 — Refund Lifecycle

**Status: IMPLEMENTED / DEPLOYED**

Implemented safeguards:
- Removed the one-refund-per-payment uniqueness restriction.
- Added a non-unique payment lookup index.
- Supports multiple partial refunds.
- Locks order and payment during refund processing.
- Enforces cumulative refunds not exceeding the paid amount.
- Updates payment states to `partially_refunded` or `refunded` appropriately.

Refunds remain simulation-only because Lokara uses Midtrans Sandbox.

Do not implement production refund settlement or automatically restock inventory merely because a refund was simulated. Stock return must follow the approved return/acceptance lifecycle.

### MAJ-04 — Admin Audit Log Access

**Status: RESOLVED / VERIFIED**

Implemented:
- `GRANT SELECT ON public.admin_audit_logs TO authenticated`.
- Admin-only RLS policy remains enforced.
- Non-admin users and anonymous users cannot read admin audit records.

Acceptance evidence:
- Admin read access works.
- Buyer access returns HTTP 200 with an empty result.
- Anonymous access remains denied.

Never grant `SELECT` to `anon` or weaken the admin-only RLS policy.

### MAJ-05 — Application SECURITY DEFINER Review

**Status: REVIEWED / IMPLEMENTED**

All 14 application SECURITY DEFINER functions were reviewed.

Verified safeguards include:
- `search_path=''`.
- Expected function ownership.
- No anonymous execution for reviewed application functions.
- Limited execution grants.
- Authorization and resource ownership checks.

Security Advisor may still report authenticated execution for intentionally exposed application RPC functions. This is not automatically a vulnerability.

**Agent instructions:**
- Do not revoke execution from all functions indiscriminately.
- Do not switch every function to `SECURITY INVOKER`.
- Preserve intentionally required authenticated RPC behavior.
- Review actual authorization and function logic before changing grants.
- Treat the three PostGIS `st_estimatedextent` overloads separately as platform-related findings.

### MAJ-06 — Webhook Event Idempotency

**Status: IMPLEMENTED / DEPLOYED**

The event-processing path uses insert-first event claiming:

```sql
ON CONFLICT (provider, provider_event_id) DO NOTHING
```

The unique event identity prevents duplicate event insertion and repeated payment/inventory mutations.

Preserve:
- The unique provider/event constraint.
- Duplicate-event detection.
- Safe concurrent webhook handling.
- No repeated inventory mutation for duplicate events.

Do not restore a check-then-insert-only implementation that permits concurrent duplicate processing.

### MAJ-07 — `_t_regex(text)` Helper

**Status: RESOLVED**

The helper was reviewed and its usage/dependencies were checked.

Implemented safeguards:
- Corrected regex behavior.
- Fixed `search_path`.
- Execution revoked from `PUBLIC`, `anon`, and `authenticated`.
- No remaining application dependents were identified.

Do not recreate or expose this helper without a demonstrated application requirement.

---

## 4. Remaining Security Advisor Findings

Treat these as review/optimization items, not automatic reasons to reopen Phase 3 remediation.

| Finding | Latest observed state | Treatment |
|---|---|---|
| RLS Disabled in Public | 1 Critical: PostGIS | ACCEPTED_PLATFORM_LIMITATION |
| Extension in Public | 1 Warning: PostGIS | ACCEPTED_PLATFORM_LIMITATION |
| Anonymous SECURITY DEFINER | 3 PostGIS overloads | Review as platform-related |
| Authenticated SECURITY DEFINER | 14 application functions | Reviewed; preserve intentional RPC grants |
| Leaked Password Protection | 1 Warning | ACCEPTED_PLAN_LIMITATION |
| Auth RLS Initialization Plan | 13 policies | Performance optimization |
| Multiple Permissive Policies | 27 policy findings | Preserve intended access semantics |
| Unindexed Foreign Keys | 26 Info findings | Optional performance review |
| Unused Indexes | 37 Info findings | Optional performance review |

### Important rules

- Leaked Password Protection is intentionally disabled because of the current plan limitation. Do not make a plan upgrade a Phase 3 prerequisite.
- Optimize RLS initialization using `(select auth.uid())` or equivalent only when behavior remains identical.
- Multiple permissive policies use combined access semantics. Never merge or remove them without role-based equivalence tests.
- Do not drop indexes solely because Advisor labels them unused. Review query patterns, constraints, and workload first.
- Do not perform mass remediation solely to achieve zero Advisor warnings.

---

## 5. Local and Remote Migration Reconciliation

**Status: FINAL RECONCILIATION REQUIRED**

The latest remote migration registry includes:

```text
20261223014211_fix_process_payment_regex
20261223015026_fix_payment_atomicity
20261223043719_phase3_maj_remediation
20261223043847_phase3_maj_remediation_schema
20261223044710_phase3_maj_remediation_functions
20261223044727_phase3_maj_remediation_process_event
20261223050009_phase3_maj_remediation_tregex_grant
```

Other relevant remote entries include:

```text
20261222121555_phase3_critical_major_corrections
20261222151406_phase3_revoke_references_trigger_grants
20261222162913_phase3_grant_stores_delete
```

The presence of these remote entries does not by itself prove that local migration files and live schema are identical.

**Required reconciliation:**
1. Inspect all local migration filenames and SQL contents.
2. Compare them with the remote migration registry.
3. Inspect actual live functions, triggers, policies, grants, indexes, and constraints.
4. Identify duplicate timestamps, renamed files, missing migrations, and historical registry discrepancies.
5. Verify deployed Edge Function source against local source.
6. Document any intentional differences.

Useful commands, subject to installed CLI support:

```bash
supabase --version
supabase migration --help
supabase migration list --remote
supabase db diff --linked
supabase db pull --remote
```

Important:
- `supabase migration repair` changes migration history; it does not execute SQL.
- Never alter migration history merely to make local and remote lists look identical.
- Never apply a migration without reviewing its SQL, affected objects, backup/rollback plan, and authorization.
- Avoid concurrent migration pushes.

---

## 6. Supabase MCP, CLI, and Blocked Operations

### MCP authentication and permissions

- Read the installed Supabase skill before any Supabase operation.
- Confirm the active project ref is `xjdninjkieutaqjswfdw`.
- Confirm the actual MCP authentication method and enabled feature groups.
- Use the project-scoped PAT only through secure supported configuration.
- Never print, echo, log, commit, or request secret values.
- Do not broaden project or organization access unnecessarily.

### MCP denied or missing tools

1. Inspect the exact tool, error, project scope, and permission requirement.
2. Determine whether the denial comes from Supabase permissions or the agent's approval/auto-mode classifier.
3. Do not bypass approval controls.
4. After 2–3 repeated failures, stop retrying the same operation.
5. Use another legitimate authorized method when available.
6. Record the sanitized error, root cause, attempts, and remaining dependency.

### SQL/APEX timeout

- Separate connection timeout from SQL permission and execution errors.
- Start with a minimal read-only query.
- Split large queries into smaller operations.
- Check CLI support before using `supabase db query`.
- Do not repeatedly retry the same timeout.
- Never expose database passwords or secrets.

### Migration execution blocked

- Check the exact permission and approval boundary.
- Do not repeatedly invoke a deterministically denied migration operation.
- Use a user-approved execution path only after reviewing SQL and rollback safety.
- Never use migration repair as a substitute for executing SQL.

### Edge Function deployment blocked

Preserve the current authentication configuration:

| Function | `verify_jwt` |
|---|---|
| `initiate-payment` | `true` |
| `midtrans-webhook` | `false` |

The webhook authenticates provider callbacks through Midtrans signature verification.

Never retrieve or expose secret values. Deploy only explicitly authorized functions; do not prune or overwrite unrelated functions.

### Missing Sandbox fixtures

- Use synthetic, clearly identified test data.
- Use authorized Midtrans Sandbox accounts.
- Never fabricate successful payment evidence.
- Never use production customer data for testing.
- Record exactly which fixture or owner action is missing.

---

## 7. Remaining Phase 3 Acceptance Checklist

### Completed remediation

- [x] CRIT-01 — Gross amount regex corrected, deployed, and verified.
- [x] CRIT-02 — Normal and late payment inventory atomicity corrected; acceptance suite 24/24.
- [x] CRIT-03 — PostGIS limitation documented and accepted by project owner; no destructive workaround or Support request.
- [x] MAJ-01 — Midtrans webhook v22 deployed with signature, fraud, and payment-status safeguards.
- [x] MAJ-02 — Payment initiation idempotency and active-payment uniqueness implemented.
- [x] MAJ-03 — Partial refund lifecycle implemented; Sandbox-only scope preserved.
- [x] MAJ-04 — Admin audit log SELECT grant and admin-only RLS verified.
- [x] MAJ-05 — All 14 application SECURITY DEFINER functions reviewed.
- [x] MAJ-06 — Duplicate webhook event claiming made concurrency-safe.
- [x] MAJ-07 — `_t_regex` helper resolved and execution restricted.

### Remaining verification / handoff items

- [ ] Reconcile local migrations with the remote registry and actual live schema.
- [ ] Verify local Edge Function source against deployed `initiate-payment` v20 and `midtrans-webhook` v22.
- [ ] Run or confirm final RLS and Storage ownership checks.
- [ ] Verify cron configuration and expected behavior.
- [ ] Confirm privilege protections remain intact.
- [ ] Run Flutter analysis and relevant application tests.
- [ ] Run remaining backend integration tests.
- [ ] Complete authorized Midtrans Sandbox E2E with recorded evidence.
- [ ] Record whether full live concurrency and rollback E2E have been completed.
- [ ] Update `PROJECT_GUIDANCE.md` and `PROGRESS_TRACKER.md`.

### Status vocabulary

Use these statuses consistently:

- `OPEN`
- `IN_PROGRESS`
- `FIXED_LOCAL`
- `DEPLOYED`
- `VERIFIED`
- `ACCEPTED_PLATFORM_LIMITATION`
- `ACCEPTED_PLAN_LIMITATION`
- `ACCEPTED_EXCEPTION`
- `BLOCKED_TEST_FIXTURE`

Do not use `BLOCKED_PLATFORM` to imply that a Support request is pending. The PostGIS decision is an accepted limitation, not an outstanding Support ticket.

Do not claim full end-to-end verification merely because a migration applied, a function is ACTIVE, or a unit/acceptance test passed.

---

## 8. Agent Execution Rules and Final Handoff

### Required workflow

1. Read this guide, `PROJECT_GUIDANCE.md`, `PROGRESS_TRACKER.md`, relevant specifications, and the mandatory Supabase skill.
2. Recheck the live Supabase state before proposing any database changes.
3. Preserve all completed CRIT-01, CRIT-02, and MAJ-01–MAJ-07 implementations.
4. Keep CRIT-03 as `ACCEPTED_PLATFORM_LIMITATION`; do not request Support or attempt destructive PostGIS changes.
5. Focus remaining work on migration/source reconciliation and outstanding test evidence.
6. Fix only reproducible defects. Do not reopen completed issues based solely on Advisor warnings.
7. Update this guide, `PROJECT_GUIDANCE.md`, and `PROGRESS_TRACKER.md` with consistent statuses and evidence.
8. Clearly distinguish deployed implementation, verified behavior, pending E2E, and accepted limitations.

### Security and efficiency rules

- Never weaken RLS or grant broad public access.
- Never expose secrets or credentials.
- Never bypass agent approval controls.
- Never fake test results or modify migration history to hide drift.
- Never mass-revoke SECURITY DEFINER grants or mass-edit RLS policies without proving behavior equivalence.
- Batch independent read-only checks.
- Avoid repeated attempts after deterministic failures.
- Continue independent authorized work when one tool is blocked.
- Preserve approved Phase 1–2 domain and product behavior.
- Do not start Phase 4–6 implementation.

### Final handoff report

Provide:
1. Completed issue IDs and their final statuses.
2. Exact local files and functions changed.
3. Relevant migration versions and deployed Edge Function versions.
4. Tests executed and their actual results.
5. Live Supabase evidence.
6. Remaining E2E/parity dependencies.
7. Accepted limitations and explicit owner decisions.
8. Precise next actions for Phase 3 closure and Phase 4 readiness.

**Phase 3 completion must be evidence-based. Do not reopen resolved Critical/Major remediation without new evidence, and do not misrepresent remaining verification work as completed.**

---

## 9. Official References

- PostGIS Security Advisor: https://supabase.com/kb/troubleshooting/security-advisor-flags-spatial_ref_sys-and-other-postgis-objects-in-the-public-schema-f9d408
- Supabase MCP: https://supabase.com/docs/guides/ai-tools/mcp
- Database migrations: https://supabase.com/docs/guides/deployment/database-migrations
- RLS performance: https://supabase.com/docs/guides/database/postgres/row-level-security
- Supabase access control: https://supabase.com/docs/guides/platform/access-control
- Midtrans HTTP notifications: https://docs.midtrans.com/docs/https-notification-webhooks
- Midtrans notification handling: https://docs.midtrans.com/reference/handling-notifications

# LOKARA — PROJECT PROGRESS TRACKER

> This file records the verified development status of Lokara.
> Update it whenever implementation, verification, blockers, decisions, or phase status changes.
> Keep every status evidence-based. Never mark work as completed without verification.

**Last Updated:** 2026-12-23

---

## 1. Current Project Status

- **Active Phase:** Phase 03 — Database and Backend.
- **Overall Status:** Phase 03 implementation and remediation are substantially complete; final verification and documentation reconciliation remain.
- **Backend:** Supabase project `Lokara` is `ACTIVE_HEALTHY`.
- **Database:** PostgreSQL 17.12.0.009, region `ap-southeast-1`.
- **Current Priority:** Complete Phase 03 verification, reconcile local and remote state, and establish a reliable backend handoff for Phase 04.
- **Deferred:** Phase 04–06 implementation must not start until explicitly authorized.

### Phase Summary

| Phase | Scope | Current Status |
|---|---|---|
| Phase 01 | Foundation Requirements | ANALYSIS_COMPLETE |
| Phase 02 | Domain and Data Model | ANALYSIS_COMPLETE |
| Phase 03 | Database and Backend | IMPLEMENTATION_COMPLETE — FINAL VERIFICATION PENDING |
| Phase 04 | UI/UX Design System | NOT_STARTED |
| Phase 05 | Feature Implementation | NOT_STARTED |
| Phase 06 | Quality, Integration and Release | NOT_STARTED |

**Important:** Analysis completion, implementation completion, Product Owner approval, and final verification are different milestones. Do not treat them as interchangeable.

---

## 2. Current Goal

**Objective:** Finalize Phase 03 by verifying the Supabase implementation, reconciling repository and remote state, resolving remaining actionable issues, and documenting the verified backend contracts.

**Scope:**
- Supabase schema, migrations, and database functions.
- RLS policies, grants, and database security.
- Authentication and authorization.
- Storage policies and ownership.
- Edge Functions and webhook processing.
- Payment and inventory transaction integrity.
- Cron and other configured backend services.
- Flutter-to-Supabase integration contracts.
- Documentation and verification evidence.

**Expected Outcome:**
- No unresolved Critical application-level security or integrity issue.
- All major backend issues have verified remediation.
- Local migrations and remote migration history are reconciled.
- Local Edge Function source and deployed versions are checked for parity.
- RLS, Storage, Auth, and database permissions are verified.
- Backend integration tests and remaining E2E tests are documented accurately.
- Phase 03 documentation is consistent and ready for Phase 04 handoff.

---

## 3. Completed Work

### 3.1 Phase 01 — Foundation Requirements

**Status:** ANALYSIS_COMPLETE

- Created all 12 analysis deliverables under `context/specification-analysis/phase-01-foundation/`.
- Documented functional and non-functional requirements.
- Created stakeholder and role analysis.
- Catalogued 30 features and their priorities.
- Documented 10 user journeys and 22 business rules.
- Created requirement traceability and acceptance criteria.
- Recorded open questions, assumptions, conflicts, and product decisions.
- Completed the validation report.
- Fixed master specification defects ISS-P01-001 through ISS-P01-004.
- Corrected REA research attribution, feature identifiers, decision-register counts, and traceability inconsistencies.

**Key files:**
- `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md`
- `context/specification-analysis/phase-01-foundation/`
- `context/PROJECT_GUIDANCE.md`

### 3.2 Phase 02 — Domain and Data Model

**Status:** ANALYSIS_COMPLETE

- Created all 11 analysis deliverables under `context/specification-analysis/phase-02-domain/`.
- Created all six conceptual Mermaid diagrams.
- Documented domain boundaries, aggregates, entities, value objects, and relationships.
- Defined important domain lifecycles and invariants.
- Created requirement-to-domain traceability.
- Recorded unresolved domain questions and assumptions.
- Completed the validation report.
- All 22 specification checklist items passed; exit criteria 1–7 passed, while Product Owner review was previously recorded as pending.

**Key files:**
- `context/specs-feature/02_DOMAIN_DATA_MODEL.md`
- `context/specification-analysis/phase-02-domain/`
- `context/PROJECT_GUIDANCE.md`

### 3.3 Phase 03 — Supabase Backend

**Status:** Major implementation and remediation completed; final verification pending.

#### Critical Issues

| ID | Issue | Status | Evidence / Notes |
|---|---|---|---|
| CRIT-01 | Payment amount validation regex | RESOLVED | Migration `20261223014211_fix_process_payment_regex.sql` deployed. Decimal and integer validation checked; invalid fractional values rejected. |
| CRIT-02 | Payment and inventory atomicity | RESOLVED | Migration `20261223015026_fix_payment_atomicity.sql` deployed. Transaction locks, expected row-count validation, and rollback protection implemented. Acceptance tests: 24/24 passed. |
| CRIT-03 | PostGIS `spatial_ref_sys` RLS finding | ACCEPTED_PLATFORM_LIMITATION | PostGIS is installed in `public`; table ownership prevents safe remediation through the available access. Product Owner rejected a Support request. No destructive workaround is authorized. |

**CRIT-02 verification limitation:** The 24/24 acceptance tests do not prove complete live concurrency, rollback, or payment-provider E2E behavior.

#### Major Issues

| ID | Issue | Status | Notes |
|---|---|---|---|
| MAJ-01 | Payment workflow and Sandbox integration | IMPLEMENTED / NEEDS_E2E | Payment workflow exists; complete Midtrans Sandbox E2E remains pending. |
| MAJ-02 | Payment idempotency | IMPLEMENTED | Idempotency key and uniqueness protections added; payment initiation handles replay and race conditions. |
| MAJ-03 | Cumulative refund handling | IMPLEMENTED | Multiple partial refunds supported; payment status transitions updated. |
| MAJ-04 | Admin audit log access | RESOLVED | Authenticated SELECT grant with admin-only RLS; buyer access returns no rows. |
| MAJ-05 | Application SECURITY DEFINER functions | AUDITED / HARDENED | All 14 application functions audited; empty search paths, ownership, execution privileges, and intended grants reviewed. |
| MAJ-06 | Webhook event idempotency | IMPLEMENTED | Insert-first conflict handling prevents duplicate provider events from being processed as new events. |
| MAJ-07 | `_t_regex` helper function | RESOLVED | Zero dependents confirmed; regex rewritten, search path hardened, and execution revoked from PUBLIC, anon, and authenticated. |

#### Webhook Status

- Midtrans webhook deployment: v22 ACTIVE (2026-12-23).
- `verify_jwt=false` is configured for the provider webhook endpoint.
- Signature verification is mandatory.
- Fraud status handling rejects deny, challenge, and unknown statuses for settlement/capture.
- Authorization events remain pending rather than being treated as successful settlement.
- Full Midtrans Sandbox E2E is still pending.

---

## 4. Supabase Security and Platform Findings

Latest recorded Security Advisor snapshot: **1 Critical, 6 Warning, 2 Info categories**.

### 4.1 Critical Finding

- `public.spatial_ref_sys` has RLS disabled.
- The table belongs to the PostGIS extension installed in `public`.
- PostGIS is required by `public.stores.location` (`geography`).
- This is recorded as `ACCEPTED_PLATFORM_LIMITATION`.

**Mandatory restrictions:**
- Do not request Supabase Support migration.
- Do not attempt owner-only table changes.
- Do not use `SET ROLE supabase_admin`.
- Do not use trigger workarounds.
- Do not drop, disable, or recreate PostGIS.
- Never use `DROP EXTENSION CASCADE`.
- Do not modify `stores.location`, its indexes, or dependent objects to suppress the finding.

Preserve the working PostGIS installation and document the limitation.

### 4.2 Warning Findings

| Finding | Current Assessment |
|---|---|
| PostGIS SECURITY DEFINER functions executable by anon | Three extension-related overloads; inspect extension ownership and intended grants before changing anything. |
| Application SECURITY DEFINER functions | All 14 application functions audited and hardened; do not repeat completed remediation without new evidence. |
| Leaked Password Protection disabled | Accepted Free-plan limitation. |
| Auth RLS initialization plan | 13 findings; assess actual query patterns and impact before remediation. |
| Multiple permissive policies | 27 findings; inspect policy overlap and effective access before consolidation. |
| Extension in public | PostGIS placement; accepted platform limitation. |

### 4.3 Informational Findings

- 26 unindexed foreign keys.
- 37 unused indexes.

These are optimization findings, not automatically security vulnerabilities.

Do not mass-create indexes or remove indexes without query-plan, workload, and dependency evidence.

---

## 5. Remaining Work and Verification

The following items require evidence before Phase 03 can be declared fully verified.

| ID | Task | Priority | Status |
|---|---|---|---|
| V-01 | Reconcile local migration files with remote migration history | Critical | NEEDS_VERIFICATION |
| V-02 | Compare local Edge Function source with deployed versions | High | NEEDS_VERIFICATION |
| V-03 | Verify RLS policies and effective access using appropriate test accounts | High | NEEDS_VERIFICATION |
| V-04 | Verify Storage bucket configuration, ownership, and policies | High | NEEDS_VERIFICATION |
| V-05 | Verify Auth configuration and redirect behavior | High | NEEDS_VERIFICATION |
| V-06 | Verify database grants and privilege boundaries | High | NEEDS_VERIFICATION |
| V-07 | Verify cron jobs and scheduled backend operations | Medium | NEEDS_VERIFICATION |
| V-08 | Run available Flutter/backend integration tests | High | NEEDS_VERIFICATION |
| V-09 | Run live payment and webhook Sandbox E2E | High | PENDING |
| V-10 | Run live concurrency and transaction rollback tests | High | PENDING |
| V-11 | Review remaining actionable Security Advisor findings | Medium | IN_PROGRESS |
| V-12 | Complete Phase 03 documentation reconciliation | High | IN_PROGRESS |

### Important Migration Rules

- Do not assume local and remote migrations are identical because their counts match.
- Compare migration filenames, timestamps, contents, and remote migration history.
- Investigate duplicate or mismatched migration records before making changes.
- Do not run `migration repair` merely to force matching histories.
- Never reset or overwrite the remote database to resolve migration-history differences.
- Preserve existing deployed migrations and production data.

### Edge Function Rules

- Compare local source with the deployed version.
- Verify configuration, secrets, JWT settings, and endpoint behavior.
- Do not expose secrets in logs, reports, or committed files.
- Do not claim source/deployment parity without comparing the actual code.

---

## 6. Open Blockers and Accepted Limitations

| ID | Item | Status | Required Action |
|---|---|---|---|
| BLK-01 | PostGIS `spatial_ref_sys` RLS finding | ACCEPTED_PLATFORM_LIMITATION | Preserve the existing extension and document the limitation. |
| BLK-02 | Migration history reconciliation | OPEN | Establish verified local/remote parity. |
| BLK-03 | Edge Function source/deployment parity | OPEN | Compare local source against deployed versions. |
| BLK-04 | Midtrans Sandbox E2E | OPEN | Complete payment, callback, webhook, and failure-path testing. |
| BLK-05 | Live concurrency and rollback testing | OPEN | Verify transactional behavior against the remote environment safely. |
| BLK-06 | Remaining RLS and access-control verification | OPEN | Validate effective permissions and policies. |

Do not reopen issues already resolved unless new evidence demonstrates regression.

---

## 7. Architecture and Product Decisions

The following decisions remain mandatory constraints for implementation:

- Flutter and Dart for the client application.
- Supabase for Auth, PostgreSQL, RLS, Storage, and Edge Functions.
- Drift/SQLite for offline-first local persistence.
- Riverpod for state management.
- GoRouter for navigation.
- Feature-first and layered architecture.
- Modular monolith; do not introduce unnecessary microservices.
- Midtrans Snap Sandbox only for academic project payment testing.
- No production payment mode or real settlement integration.
- Seller-defined flat-rate shipping.
- Manual shipment tracking.
- Local pickup according to the approved product scope.
- Buyer and Seller capabilities coexist within one account.
- One primary active Store per Seller.
- Admin is a platform-level role.
- Indonesian is the primary language; English is secondary.
- Currency: IDR.

Do not silently change approved product or architecture decisions.

---

## 8. Testing and Verification Summary

| Area | Latest Recorded Result | Remaining Requirement |
|---|---|---|
| Phase 01 analysis | Validation completed | Owner approval status must remain explicit. |
| Phase 02 analysis | 22 checklist items passed; exit criteria 1–7 passed | Owner review/approval status must remain explicit. |
| CRIT-01 | Resolved and deployed | Regression coverage. |
| CRIT-02 | Acceptance tests 24/24 passed | Live concurrency and rollback E2E. |
| Application SECURITY DEFINER functions | 14 functions audited | Recheck only if code or privileges change. |
| `_t_regex` | Hardened and execution revoked | Regression check if reused. |
| Midtrans webhook | v22 ACTIVE | Full Sandbox E2E. |
| Migration history | Not yet fully reconciled | Local/remote comparison. |
| Edge Functions | Deployment exists | Source/deployment parity. |
| RLS and Storage | Implemented; final verification pending | Effective-access tests. |
| Flutter/backend integration | Partial evidence | Complete applicable integration tests. |

**Testing rule:** Record the exact command, environment, result, and relevant evidence. A local unit test is not proof of successful remote integration.

---

## 9. Next Actions — Priority Order

1. Complete migration history reconciliation without modifying valid remote history.
2. Verify local Edge Function source against deployed versions.
3. Complete RLS, grants, Auth, and Storage verification.
4. Review remaining actionable Security Advisor findings.
5. Verify cron and scheduled backend operations.
6. Run applicable Flutter/backend integration tests.
7. Complete Midtrans Sandbox E2E.
8. Complete live transaction concurrency and rollback verification.
9. Reconcile `03_DATABASE_BACKEND.md`, `PROJECT_GUIDANCE.md`, and this tracker.
10. Produce the Phase 03 final verification report and handoff.

Do not start Phase 04–06 implementation as part of these tasks.

---

## 10. Documentation Ownership and Synchronization

Keep these files consistent:

| File | Responsibility |
|---|---|
| `context/PROJECT_GUIDANCE.md` | Agent operating rules, project decisions, issues, and engineering constraints. |
| `context/PROGRESS_TRACKER.md` | Actual progress, verification results, blockers, and next actions. |
| `context/debug/PHASE_3_ISSUES_SOLUTIONS.md` | Detailed Phase 03 issue analysis, remediation, and verification guidance. |
| `context/specs-feature/03_DATABASE_BACKEND.md` | Authoritative database and backend specification. |
| `context/AGENTS.md` | Agent tools, plugins, skills, and MCP usage instructions. |

Documentation rules:

- The master specifications define the intended system.
- The debug guide records technical issues and remediation.
- The tracker records current status and evidence.
- Project Guidance defines operational constraints.
- Do not duplicate large technical explanations across documents.
- Use references to the authoritative document when details already exist.
- Update all affected documents when a verified decision or implementation status changes.

---

## 11. Phase 03 Completion Criteria

Phase 03 can be marked `COMPLETED` only when:

- Critical application-level security and transaction-integrity issues are resolved.
- Accepted platform limitations are explicitly documented.
- Major backend remediations are verified.
- Local and remote migration histories are reconciled.
- Local Edge Function source and deployed versions are reconciled.
- RLS, grants, Auth, and Storage access boundaries are verified.
- Payment and webhook behavior passes the required Sandbox tests.
- Transaction integrity has adequate integration and concurrency evidence.
- Applicable backend and Flutter integration tests pass.
- Database/backend specifications and operational documentation are consistent.
- All remaining limitations and deferred tests are documented.

A platform limitation accepted by the Product Owner does not need to be falsely marked as resolved.

---

## 12. Progress Update Rules

Update this tracker whenever:

- A meaningful implementation task starts or finishes.
- A verification result changes.
- A defect or blocker is discovered or resolved.
- A Product Owner decision is confirmed.
- A migration or Edge Function is deployed.
- A phase changes status.
- Work is handed off.

For every update:

1. Record the date.
2. Identify the affected task or issue.
3. State the actual change.
4. Record verification evidence.
5. Update the relevant status.
6. Update dependent documentation.
7. Preserve unresolved blockers and accepted limitations.

Never:
- Claim tests passed without executing them.
- Claim deployment succeeded without deployment evidence.
- Claim migration parity based only on migration counts.
- Mark pending E2E tests as completed.
- Reopen already resolved issues without new evidence.
- Remove blockers to make project progress appear better.
- Perform destructive database operations to suppress dashboard warnings.

---

## 13. Current Handoff

**Current working focus:** Phase 03 final verification and documentation reconciliation.

**Primary entry points:**
- `context/PROJECT_GUIDANCE.md`
- `context/debug/PHASE_3_ISSUES_SOLUTIONS.md`
- `context/specs-feature/03_DATABASE_BACKEND.md`
- `context/PROGRESS_TRACKER.md`

**Important constraints:**
- Preserve the existing Supabase project and data.
- Do not request Supabase Support for the PostGIS finding.
- Do not drop, disable, or recreate PostGIS.
- Do not repeat completed CRIT-01, CRIT-02, or MAJ-01–MAJ-07 remediation without new evidence.
- Do not claim complete E2E or migration parity without proof.
- Do not start Phase 04–06 implementation without explicit authorization.

**Next actionable task:** Continue the remaining Phase 03 verification items in §5, update this tracker with evidence, and prepare a concise Phase 03 final handoff report.
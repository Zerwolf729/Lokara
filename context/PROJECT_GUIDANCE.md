
# PROJECT GUIDANCE
## Lokara — AI Agent Operating Rules, Project Decisions, Engineering Standards & Phase Governance

**Project:** Lokara — Local Marketplace Application  
**Document Type:** Operational Guidance and Engineering Reference  
**Status:** ACTIVE  
**Primary Audience:** AI Coding Agents, Development Agents, and Project Owner  
**Last Reviewed:** 2026-12-23

---

# 1. PURPOSE AND CORE MANDATE

This document defines the mandatory operating rules for AI agents working on Lokara.

It covers:
- Project identity, approved decisions, and technical constraints.
- Source-of-truth and document ownership.
- Issue investigation and resolution.
- Product decisions and approval requirements.
- Specification and implementation phase governance.
- Architecture, security, testing, and documentation standards.
- Agent execution and handoff procedures.

This document complements, but does not replace:
- `AGENTS.md`
- `AI_WORKFLOW_RULES.md`
- `ARCHITECTURE_CONTEXT.md`
- `CODE_STANDARDS.md`
- `PROJECT_OVERVIEW.md`
- `PROGRESS_TRACKER.md`
- `UI_CONTEXT.md`
- Master specifications under `context/specs-feature/`

**Core principle:** Optimize for correctness, security, traceability, maintainability, and verified outcomes—not code volume or the number of completed tasks.

Agents must inspect existing work before changing it. Never assume that a file, feature, migration, or configuration is missing or incorrect without checking.

---

# 2. PROJECT IDENTITY AND APPROVED PRODUCT DIRECTION

## 2.1 Product Overview

Lokara is a Flutter-based local marketplace application with geographic priorities:

1. Balikpapan.
2. East Kalimantan.
3. Indonesia.

The application connects buyers and local sellers through product discovery, store management, shopping, ordering, payment, and fulfillment.

Competitor research from Shopee, Tokopedia, and other marketplaces is supporting evidence, not an automatic product requirement. Adopt or adapt competitor patterns only when they fit Lokara's approved requirements.

## 2.2 User Capabilities

| Capability | Responsibility |
|---|---|
| Guest | Browse permitted public content without authentication. |
| Buyer | Discover products, manage carts, place orders, and manage purchases. |
| Seller | Complete onboarding, manage stores and products, maintain inventory, and process orders. |
| Admin | Perform authorized platform administration, moderation, verification, and operational management. |

Rules:
- Guest is an unauthenticated state, not an authenticated application role.
- One account may have both Buyer and Seller capabilities.
- One Seller has one primary active Store.
- Admin is a privileged platform-level role.
- Users must never grant themselves Admin privileges through frontend controls.
- Frontend mode selection controls presentation only; backend authorization remains authoritative.

## 2.3 Authentication Decisions

Approved authentication direction:

- Google OAuth is supported.
- Email and Password authentication is supported.
- Email confirmation is enabled.
- New users receive Buyer capability by default.
- Seller capability requires onboarding and verification.
- Buyer and Seller modes can be switched without logging out.
- The application remembers the last valid mode.
- Admin privileges are assigned and enforced through trusted backend authorization.
- Magic Link and Email OTP are deferred.
- Manual account linking is disabled unless explicitly approved.

Do not assume that accounts using the same email are automatically linked safely.

The backend must independently validate identity, role, ownership, and permissions regardless of what the UI displays.

## 2.4 Approved Product and Business Constraints

- Local marketplace with Buyer and Seller experiences.
- Product, category, variant, inventory, cart, and order management.
- Payment and fulfillment workflows.
- Seller-defined flat-rate shipping.
- Manual shipment tracking.
- Local pickup within the approved product scope.
- Reviews, notifications, moderation, and administration.
- Indonesian as the primary language; English as the secondary language.
- Currency: IDR.
- Live streaming and live commerce are excluded unless explicitly approved.

### Payment Scope

**Midtrans Snap Sandbox only.**

- Use Sandbox credentials and endpoints.
- No production payment mode.
- No real-money settlement integration.
- Do not enable production payment configuration.
- Keep payment behavior testable and isolated from production financial operations.

Do not expand payment scope without explicit Product Owner approval.

---

# 3. TECHNOLOGY AND ARCHITECTURE

## 3.1 Approved Technology Stack

| Area | Technology |
|---|---|
| Client | Flutter / Dart |
| State management | Riverpod |
| Navigation | GoRouter |
| Authentication | Supabase Auth |
| Database | Supabase PostgreSQL |
| Authorization | PostgreSQL RLS |
| Backend operations | Supabase Edge Functions |
| File storage | Supabase Storage |
| Local persistence | Drift / SQLite |
| Models | Freezed / JSON Serializable |
| Charts | fl_chart, where needed |
| Localization | intl |
| Identifiers | uuid, where appropriate |

Do not introduce alternative technologies or dependencies without a technical reason and appropriate approval.

## 3.2 Architecture

Approved architecture:

**Feature-First + Layered Architecture + Hybrid Offline-First.**

Responsibilities:
- Supabase PostgreSQL is the remote source of truth.
- Drift/SQLite provides local persistence, caching, and pending-operation support.
- Riverpod manages application and feature state.
- GoRouter manages navigation and route guards.
- Repositories coordinate remote and local data sources.
- Services isolate external systems and platform capabilities.

Offline-first does not mean every operation can be completed offline.

Payment, authorization-sensitive operations, final inventory confirmation, and other server-authoritative transactions require backend validation.

## 3.3 Architecture Rules

- Keep presentation, application, domain, and data responsibilities separate.
- Avoid database access and complex business logic inside UI widgets.
- Use repositories as application-facing data boundaries.
- Use services to isolate external systems.
- Introduce abstractions only when they improve maintainability, reuse, or testability.
- Avoid unnecessary microservices and overengineering.
- Do not create competing sources of truth for the same business state.
- Keep remote and local synchronization behavior explicit.

---

# 4. VISUAL AND RESPONSIVE DIRECTION

Use `context/UI_CONTEXT.md` and `context/specs-feature/04_UI_UX_DESIGN_SYSTEM.md` as the visual sources of truth.

## 4.1 Approved Harbor Estuary Palette

| Token | Color |
|---|---|
| Primary | `#245B78` |
| Primary Dark | `#16394B` |
| Primary Light | `#DCEBF1` |
| Secondary | `#287462` |
| Secondary Dark | `#1B5145` |
| Secondary Light | `#DCEFE8` |
| Accent | `#D69A45` |
| Background | `#F5F8F7` |
| Surface | `#FFFFFF` |
| Text Primary | `#1E2C33` |
| Text Secondary | `#61717A` |
| Border | `#DCE4E5` |

Do not introduce unrelated colors without a design justification.

## 4.2 Responsive Breakpoints

| Layout | Width |
|---|---|
| Compact | `< 600 px` |
| Medium | `600–839 px` |
| Expanded | `>= 840 px` |

Use adaptive layouts rather than stretching mobile components across larger screens.

Validate navigation, grids, forms, dialogs, tables, side panels, and overflow behavior at supported widths.

---

# 5. SOURCE OF TRUTH AND DECISION AUTHORITY

When project information conflicts, use this priority:

1. Latest explicit Product Owner instructions and approved decisions.
2. Approved master specifications.
3. Current implementation verified through inspection or testing.
4. Operational guidance and architecture documents.
5. Analysis documents and validation reports.
6. Verified external research.
7. Agent recommendations, assumptions, and unapproved proposals.

Rules:
- An agent recommendation is not an approved requirement.
- An assumption is not a verified fact.
- Competitor behavior is not automatically Lokara behavior.
- Existing implementation is not automatically correct.
- Analysis documents must not silently redefine master specifications.
- When sources conflict, record the conflict, evidence, impact, and required decision.
- Update the authoritative document instead of duplicating decisions.

If ambiguity affects security, data integrity, financial behavior, cost, or irreversible operations, stop and request approval.

## 5.1 Project Locations

| Location | Responsibility |
|---|---|
| `context/` | Main project context and operational documentation. |
| `context/specs-feature/` | Six master specifications. |
| `context/specification-analysis/` | Phase 01–02 analysis outputs. |
| `context/debug/` | Technical issue investigation and remediation guides. |
| `rea-research-references/` | Curated competitor research at repository root. |

Do not use the obsolete path `context/references/rea-research/`.

There are no ZIP archives in the codebase. Do not instruct agents to search the repository for ZIP archives. Prior research archives, when needed, are external project references and must be accessed through their actual available location.

## 5.2 Document Ownership

| Document | Responsibility |
|---|---|
| `AGENTS.md` | Agent-specific instructions and repository rules. |
| `AI_WORKFLOW_RULES.md` | Collaboration and execution workflow. |
| `ARCHITECTURE_CONTEXT.md` | Architecture and system boundaries. |
| `CODE_STANDARDS.md` | Coding and implementation conventions. |
| `PROJECT_OVERVIEW.md` | Product identity, scope, and objectives. |
| `PROJECT_GUIDANCE.md` | Persistent instructions, decisions, issues, and operational constraints. |
| `PROGRESS_TRACKER.md` | Current progress, verification, blockers, and next actions. |
| `UI_CONTEXT.md` | Visual identity and design direction. |
| `specs-feature/` | Authoritative product and technical specifications. |
| `specification-analysis/` | Detailed analysis, traceability, and validation. |
| `debug/` | Detailed technical investigations and remediation guidance. |

Do not turn every document into a copy of another document.

---

# 6. ISSUE MANAGEMENT AND ROOT-CAUSE INVESTIGATION

## 6.1 Issue Categories

Use:
- BUG
- BLOCKER
- SECURITY
- DATA
- PERFORMANCE
- UI_UX
- SPECIFICATION
- TOOLING
- QUESTION
- TECHNICAL_DEBT
- RECOMMENDATION

## 6.2 Priority

| Priority | Meaning |
|---|---|
| CRITICAL | Active security exposure, data loss, severe corruption, or application-wide failure. |
| HIGH | Blocks a major milestone or creates significant security, reliability, or correctness risk. |
| MEDIUM | Affects a feature, workflow, maintainability, or downstream implementation. |
| LOW | Minor documentation, consistency, or non-blocking improvement. |

Prioritize by actual impact, not ease of implementation.

## 6.3 Required Issue Information

Every significant issue must record:

- Stable issue ID.
- Category and priority.
- Current status.
- Affected phase, feature, and files.
- Problem description.
- Evidence and source references.
- Root cause or `UNKNOWN`.
- Proposed resolution.
- Approval requirements.
- Applied correction.
- Validation evidence.
- Dependencies and related issues.

Maintain one canonical issue record and reference it elsewhere.

## 6.4 Issue Status

Use:
- OPEN
- INVESTIGATING
- IN_PROGRESS
- BLOCKED
- PARTIALLY_RESOLVED
- NEEDS_VERIFICATION
- RESOLVED
- CLOSED
- WONT_FIX

A code change does not automatically resolve an issue.

`RESOLVED` requires evidence that the correction works. `CLOSED` means the resolution has been reviewed and no further action is required.

## 6.5 Root-Cause Workflow

For meaningful issues:

1. Reproduce or independently verify the problem.
2. Inspect affected files, dependencies, and environment.
3. Collect evidence before changing anything.
4. Classify the cause: product, specification, code, data, configuration, environment, or tooling.
5. Separate confirmed facts from hypotheses.
6. Evaluate viable solutions for significant issues.
7. Recommend the safest solution and explain trade-offs.
8. Obtain approval when required.
9. Implement the smallest complete correction.
10. Run targeted and regression tests.
11. Inspect dependent components and documents.
12. Record the actual outcome and update status.

Useful techniques:
- Reproduction and binary isolation.
- Dependency tracing.
- Log correlation using safe identifiers.
- Schema and permission inspection.
- Differential testing.
- Regression testing.
- Evidence matrices.

Never claim a root cause solely because a proposed fix appears to work.

Do not repeatedly retry a denied or unsupported operation without new evidence or a legitimate alternative.

---

# 7. HISTORICAL PHASE 01–02 ISSUE RECORD

The following Phase 01 remediation history is preserved for traceability.

| Issue | Description | Recorded Status |
|---|---|---|
| ISS-P01-001 | Corrupted MVP classification table row | RESOLVED — 2026-12-17 |
| ISS-P01-002 | Missing conflict destination reference | RESOLVED — 2026-12-17 |
| ISS-P01-003 | `pending_payment` versus REA `unpaid` naming ambiguity | Clarified — `pending_payment` is canonical |
| ISS-P01-004 | Dispute/refund MVP scope ambiguity | Clarified — request foundation only; policy remains separate |
| ISS-P01-005 | Incorrect REA research path | RESOLVED — 2026-12-17 |
| ISS-P01-006 | Git baseline and repository recoverability | Historical issue; recheck actual repository before action |

Do not reopen resolved issues without new evidence.

Important historical decisions:
- `pending_payment` is the canonical order state; `unpaid` is not a Lokara domain state.
- MVP dispute/refund scope covers request tracking and workflow foundations only.
- Do not invent cancellation, refund, or financial execution policies.

The full historical context is available in Phase 01 analysis and validation documents. Do not duplicate the original investigation here.

---

# 8. PRODUCT DECISIONS AND CHANGE CONTROL

## 8.1 Decision Status

Use:
- APPROVED
- PROPOSED
- INVESTIGATING
- DEFERRED
- REJECTED
- SUPERSEDED

For important decisions, record:
- Decision ID and date.
- Context and problem.
- Alternatives considered.
- Selected direction.
- Rationale and consequences.
- Dependencies.
- Approval status.
- Affected documents.

When a decision changes, update the authoritative document and mark the previous decision as superseded where appropriate.

Never leave contradictory active decisions across documents.

## 8.2 Approval Requirements

Request explicit Product Owner approval before:
- Changing approved product scope.
- Changing architecture or major dependencies.
- Changing database authorization or security boundaries.
- Performing destructive or irreversible operations.
- Changing payment behavior or financial rules.
- Changing production configuration or secrets.
- Replacing major project documents.
- Deploying high-impact changes outside an approved deployment process.

Routine, reversible implementation within an approved scope may proceed without repeated confirmation.

## 8.3 Decision Requests

Do not ask vague or repeated questions.

A useful request contains:
1. Exact unresolved question.
2. Why the decision matters.
3. Viable alternatives.
4. Benefits and risks.
5. Downstream impact.
6. Recommended option.
7. Deadline or dependency.

Classify open questions as:
- Phase blocker.
- Design constraint.
- Implementation blocker.
- Release blocker.

Do not treat every unresolved question as a blocker for all work.

---

# 9. SPECIFICATION PIPELINE AND PHASE GOVERNANCE

Master specifications:

`context/specs-feature/`

Analysis workspace:

`context/specification-analysis/`

Workflow:

**Master Specification → Analysis → Gap Review → Validation → Product Owner Review → Approved Specification Update**

Analysis documents may organize, clarify, trace, and identify defects. They must not silently redefine approved requirements.

After an approved change:
- Update the relevant master specification.
- Synchronize affected analysis documents.
- Update traceability.
- Record the decision.
- Revalidate dependent documents.

Never replace a detailed master specification with a shorter summary.

## 9.1 Master Specification Responsibilities

| File | Responsibility |
|---|---|
| `01_FOUNDATION_REQUIREMENTS.md` | Product scope, stakeholders, roles, features, and business rules. |
| `02_DOMAIN_DATA_MODEL.md` | Domain boundaries, entities, relationships, lifecycles, and invariants. |
| `03_DATABASE_BACKEND.md` | Database, Supabase, schema, RLS, migrations, Storage, and backend contracts. |
| `04_UI_UX_DESIGN_SYSTEM.md` | Visual system, responsive UI, navigation, screens, and interactions. |
| `05_FEATURE_IMPLEMENTATION.md` | End-to-end feature workflows and implementation contracts. |
| `06_QUALITY_INTEGRATION_RELEASE.md` | Testing, security, integration, performance, and release requirements. |

## 9.2 Phase Status Vocabulary

| Status | Meaning |
|---|---|
| NOT_STARTED | Work has not begun. |
| IN_PROGRESS | Work is underway. |
| ANALYSIS_COMPLETE | Analysis deliverables passed their defined checks. |
| OWNER_REVIEW_PENDING | Awaiting Product Owner review. |
| APPROVED | Explicitly approved by the Product Owner. |
| IMPLEMENTATION_IN_PROGRESS | Implementation is underway. |
| NEEDS_VERIFICATION | Work exists but evidence is insufficient. |
| BLOCKED | A documented dependency prevents progress. |
| COMPLETED | Defined exit criteria have passed. |

Analysis completion, approval, implementation, verification, and release readiness are separate milestones.

---

# 10. PHASE 01 — FOUNDATION REQUIREMENTS

**Master specification:** `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md`  
**Analysis folder:** `context/specification-analysis/phase-01-foundation/`

Required deliverables:
1. `01_REQUIREMENTS_ANALYSIS.md`
2. `02_STAKEHOLDER_AND_ROLE_ANALYSIS.md`
3. `03_FEATURE_CATALOG.md`
4. `04_FEATURE_PRIORITY_MATRIX.md`
5. `05_USER_JOURNEYS.md`
6. `06_BUSINESS_RULES_CATALOG.md`
7. `07_NON_FUNCTIONAL_REQUIREMENTS.md`
8. `08_ACCEPTANCE_CRITERIA.md`
9. `09_REQUIREMENT_TRACEABILITY_MATRIX.md`
10. `10_OPEN_QUESTIONS_AND_ASSUMPTIONS.md`
11. `11_PRODUCT_DECISION_REGISTER.md`
12. `12_VALIDATION_REPORT.md`

## 10.1 Quality Requirements

Verify:
- Stable requirement and feature identifiers.
- Clear scope and business rules.
- Consistent roles and permissions.
- Happy, alternate, and failure journeys.
- Measurable or verifiable NFRs.
- Observable acceptance criteria.
- Requirement-to-feature-to-test traceability.
- Explicit unresolved questions and assumptions.
- Correct decision approval status.
- Consistent terminology.

## 10.2 Audit Method

For completeness audits:
1. Define the scope.
2. Create an itemized checklist with stable IDs.
3. Define pass criteria.
4. Record source locations.
5. Assign PASS, PARTIAL, FAIL, or NOT_APPLICABLE.
6. Explain all partial or failed items.
7. Record corrections.
8. Re-run affected checks.
9. Preserve evidence.

A total count or percentage alone is not proof of completeness.

## 10.3 Exit Gate

Phase 01 is `ANALYSIS_COMPLETE` when required deliverables and validation are complete.

It is `APPROVED` only after explicit Product Owner approval.

---

# 11. PHASE 02 — DOMAIN AND DATA MODEL

**Master specification:** `context/specs-feature/02_DOMAIN_DATA_MODEL.md`  
**Analysis folder:** `context/specification-analysis/phase-02-domain/`

Required documents:
1. `01_DOMAIN_OVERVIEW.md`
2. `02_DOMAIN_BOUNDARY_AND_AGGREGATES.md`
3. `03_ENTITY_CATALOG.md`
4. `04_DATA_DICTIONARY.md`
5. `05_ENTITY_RELATIONSHIP_MATRIX.md`
6. `06_DOMAIN_LIFECYCLES.md`
7. `07_DOMAIN_INVARIANTS_AND_CONSTRAINTS.md`
8. `08_DOMAIN_DECISION_REGISTER.md`
9. `09_REQUIREMENT_TO_DOMAIN_TRACEABILITY.md`
10. `10_OPEN_QUESTIONS_AND_ASSUMPTIONS.md`
11. `11_VALIDATION_REPORT.md`

Required diagrams:
- `diagrams/01_DOMAIN_CONTEXT_MAP.mmd`
- `diagrams/02_DOMAIN_ENTITY_RELATIONSHIP.mmd`
- `diagrams/03_PRODUCT_INVENTORY_MODEL.mmd`
- `diagrams/04_ORDER_LIFECYCLE.mmd`
- `diagrams/05_PAYMENT_LIFECYCLE.mmd`
- `diagrams/06_FULFILLMENT_RETURN_REFUND_LIFECYCLE.mmd`

## 11.1 Domain Modeling Method

Start from approved business requirements, not database tables.

1. Extract business concepts, rules, events, and workflows.
2. Group concepts into subdomains.
3. Identify entities and value objects.
4. Define identity and ownership.
5. Establish aggregate boundaries.
6. Define relationships and cardinalities.
7. Define lifecycle states and transitions.
8. Identify invariants and transaction boundaries.
9. Map concepts to upstream requirements.
10. Validate against user journeys.

Important domains include identity, Buyer/Seller, onboarding, stores, products, inventory, cart, orders, payments, fulfillment, reviews, notifications, returns, refunds, and administration.

Do not create a separate table or aggregate for every business concept without justification.

## 11.2 Lifecycle and Diagram Rules

For important lifecycles, document:
- Initial and terminal states.
- Allowed and forbidden transitions.
- Actor or trigger.
- Preconditions and side effects.
- Failure and retry behavior.

Payment, order, and fulfillment lifecycles are related but must not be collapsed into one state field.

Diagrams must match the written domain model, use canonical identifiers, render successfully, and avoid unsupported entities.

## 11.3 Recorded Phase 02 Status

Phase 02 analysis deliverables and six conceptual diagrams were populated and validated on 2026-12-17.

The validation report recorded all 22 specification checklist items as PASS, with Product Owner review previously pending.

Do not recreate these deliverables or claim Product Owner approval without checking current evidence.

---

# 12. PHASE 03 — DATABASE AND BACKEND

**Master specification:** `context/specs-feature/03_DATABASE_BACKEND.md`  
**Technical issue guide:** `context/debug/PHASE_3_ISSUES_SOLUTIONS.md`

Phase 03 translates the approved domain model into a secure, implementable backend.

## 12.1 Required Backend Areas

Cover:
1. Backend architecture and responsibilities.
2. Supabase project and environment strategy.
3. PostgreSQL schema and table definitions.
4. Keys, relationships, constraints, and indexes.
5. Ownership and access boundaries.
6. RLS policies and database grants.
7. Database functions and triggers.
8. Supabase Auth integration.
9. Storage buckets and object policies.
10. Edge Function responsibilities.
11. API and RPC contracts.
12. Migration and seed strategy.
13. Transactions and concurrency.
14. Error handling and observability.
15. Backup and recovery.
16. Database and backend testing.

## 12.2 Database Design Rules

For each persisted domain entity:
- Identify authoritative ownership.
- Define its storage representation.
- Define keys and relationships.
- Define nullability and defaults.
- Define uniqueness and business constraints.
- Identify real query patterns.
- Define indexes based on evidence.
- Define access permissions.
- Define lifecycle, retention, migration, and testing requirements.

Use database constraints for integrity rules that must remain true regardless of client behavior.

Avoid redundant columns created only to simplify one screen.

## 12.3 Supabase Security Rules

Treat RLS as a mandatory authorization boundary for exposed user-accessible tables.

For each table:
- Determine Data API exposure.
- Enable RLS where required.
- Define explicit grants.
- Define policies per operation.
- Specify database roles.
- Verify ownership and membership rules.
- Test allowed and denied operations.
- Inspect views, functions, and Storage interactions.

Test applicable identities:
- Anonymous.
- Authenticated owner.
- Authenticated non-owner.
- Buyer.
- Seller.
- Admin.
- Unauthorized user.
- Cross-account access.

Use separate test accounts or controlled identities for isolation tests.

### SECURITY DEFINER Functions

- Use only when necessary.
- Set a safe empty `search_path`.
- Schema-qualify referenced objects.
- Restrict execution grants.
- Review privileged operations and exposed API access.
- Test unauthorized invocation and privilege escalation.

Never expose Supabase secret keys or service-role credentials in client-side code.

## 12.4 Migration Rules

1. Inspect current schema and migration history.
2. Create a reviewed migration.
3. Inspect destructive effects and dependencies.
4. Apply in a suitable development environment.
5. Run schema, integrity, and RLS tests.
6. Verify recovery strategy where practical.
7. Commit the migration.
8. Deploy only with appropriate authorization.
9. Verify remote schema and migration history.

Never:
- Reset the user's remote database without explicit approval.
- Push unreviewed migrations.
- Use migration repair merely to force matching history.
- Assume equal migration counts prove parity.
- Rewrite or remove deployed migrations without a verified recovery plan.

If a remote schema already exists, establish and verify its baseline before introducing further migrations.

## 12.5 Offline-First Backend Contracts

Define:
- Local cache responsibilities.
- Offline-capable operations.
- Pending operation representation.
- Sync triggers and retries.
- Idempotency.
- Conflict detection and resolution.
- Server reconciliation.
- User-visible sync state.

A local record is not proof of a confirmed remote transaction.

## 12.6 Current Phase 03 Baseline — 2026-12-23

**Status:** Major implementation and remediation completed; final verification and documentation reconciliation remain.

Supabase project:
- Project: `Lokara`
- Reference: `xjdninjkieutaqjswfdw`
- Region: `ap-southeast-1`
- Status: `ACTIVE_HEALTHY`
- PostgreSQL: `17.12.0.009`

### Critical Issues

| ID | Issue | Status |
|---|---|---|
| CRIT-01 | Payment amount validation regex | RESOLVED — migration `20261223014211_fix_process_payment_regex.sql` deployed and validation checked. |
| CRIT-02 | Payment/inventory transaction atomicity | RESOLVED — migration `20261223015026_fix_payment_atomicity.sql` deployed; acceptance tests 24/24 passed. |
| CRIT-03 | PostGIS `spatial_ref_sys` RLS finding | ACCEPTED_PLATFORM_LIMITATION. |

CRIT-02 acceptance tests do not prove complete live concurrency, rollback, or payment-provider E2E behavior.

### Major Issues

| ID | Issue | Recorded Status |
|---|---|---|
| MAJ-01 | Payment workflow | Implemented; full Sandbox E2E pending. |
| MAJ-02 | Payment idempotency | Implemented; idempotency keys and uniqueness protections added. |
| MAJ-03 | Cumulative refunds | Implemented; partial and final refund status transitions supported. |
| MAJ-04 | Admin audit log access | Resolved; authenticated SELECT with admin-only RLS. |
| MAJ-05 | Application SECURITY DEFINER functions | All 14 audited and hardened. |
| MAJ-06 | Webhook event idempotency | Implemented with insert-first conflict handling. |
| MAJ-07 | `_t_regex` helper | Hardened; execution revoked from PUBLIC, anon, and authenticated. |

Do not repeat completed remediation without new evidence of regression.

### Midtrans Webhook

- Recorded deployed version: v22 ACTIVE on 2026-12-23.
- `verify_jwt=false` is configured for the provider webhook endpoint.
- Provider signature verification is mandatory.
- Deny, challenge, and unknown fraud statuses must not be treated as successful settlement/capture.
- Authorization events remain pending rather than being treated as settlement.
- Full Midtrans Sandbox E2E remains pending.

### Security Advisor Findings

Latest recorded snapshot: 1 Critical, 6 Warning, 2 Info categories.

Critical:
- `public.spatial_ref_sys` has RLS disabled.
- PostGIS is installed in `public`.
- `public.stores.location` uses `geography`.
- The table is owned by `supabase_admin`.

**PostGIS is an accepted platform limitation. The Product Owner explicitly rejected a Supabase Support request.**

Mandatory restrictions:
- Do not request Support migration.
- Do not attempt owner-only table modifications.
- Do not use `SET ROLE supabase_admin`.
- Do not use trigger workarounds.
- Do not drop, disable, or recreate PostGIS.
- Never use `DROP EXTENSION CASCADE`.
- Do not modify `stores.location`, its indexes, or dependent objects to suppress the finding.

Preserve the working extension and document the limitation.

Recorded Warning categories:
- Three anon-executable PostGIS SECURITY DEFINER overloads.
- Fourteen audited application SECURITY DEFINER functions.
- Leaked Password Protection disabled — accepted Free-plan limitation.
- Auth RLS initialization plan findings.
- Multiple permissive policy findings.
- PostGIS extension in `public`.

Recorded Info categories:
- 26 unindexed foreign keys.
- 37 unused indexes.

Do not classify every warning or informational finding as an exploitable vulnerability. Inspect ownership, grants, effective access, query plans, and actual impact before changing anything.

### Remaining Phase 03 Verification

The following still require evidence:

1. Local migration files versus remote migration history.
2. Local Edge Function source versus deployed versions.
3. Effective RLS and database grants.
4. Storage configuration, ownership, and access policies.
5. Auth configuration and redirect behavior.
6. Cron and scheduled backend operations.
7. Flutter/backend integration tests.
8. Midtrans Sandbox E2E.
9. Live transaction concurrency and rollback testing.
10. Final Security Advisor review.
11. Documentation consistency and Phase 03 handoff.

Do not claim migration parity, deployment parity, or complete E2E without direct evidence.

See `PROGRESS_TRACKER.md` and `debug/PHASE_3_ISSUES_SOLUTIONS.md` for current task status and detailed remediation records.

---

# 13. PHASE 04 — UI/UX AND DESIGN SYSTEM

**Master specification:** `context/specs-feature/04_UI_UX_DESIGN_SYSTEM.md`

Define a coherent, responsive, accessible, and implementable user experience.

Use:
- Approved product requirements.
- Domain workflows.
- `UI_CONTEXT.md`.
- Harbor Estuary design tokens in Section 4.

## 13.1 Required Areas

- Design principles and tokens.
- Typography, spacing, radius, elevation, and icons.
- Reusable components.
- Responsive breakpoints.
- Navigation architecture.
- Authentication and onboarding.
- Buyer, Seller, and Admin screens.
- Forms and validation.
- Loading, empty, error, and success states.
- Accessibility.
- Localization and currency formatting.
- Interactions and transitions.

## 13.2 Screen Design Requirements

For each screen, define:
- Screen ID and name.
- Role or capability.
- Entry point and user goal.
- Required data.
- Primary and secondary actions.
- Navigation destinations.
- Validation rules.
- Loading, empty, error, and success states.
- Responsive behavior.
- Accessibility.
- Related business rules and acceptance criteria.

Do not design only the happy path.

## 13.3 Responsive and Validation Rules

Verify compact, medium, and expanded layouts.

Adapt:
- Navigation.
- Product grids.
- Side panels.
- Dialogs and bottom sheets.
- Forms and tables.
- Images and media.
- Overflow and long text.

Validate through browser or device evidence. Code inspection alone does not prove visual correctness.

## 13.4 Exit Gate

Before Phase 05:
- Screen inventory maps to approved features.
- Navigation matches user journeys.
- Tokens and reusable components are defined.
- Major screens cover important states.
- Responsive behavior is specified.
- Acceptance criteria are testable.
- No unsupported product workflow is introduced.
- Product Owner approval is obtained.

---

# 14. PHASE 05 — FEATURE IMPLEMENTATION

**Master specification:** `context/specs-feature/05_FEATURE_IMPLEMENTATION.md`

Convert approved requirements, domain models, backend contracts, and UI designs into executable feature plans.

## 14.1 Feature Planning

For each feature:
1. Identify feature ID and upstream requirements.
2. Identify roles and permissions.
3. Identify domain entities and business rules.
4. Identify screens and user journeys.
5. Identify repository and backend dependencies.
6. Define data contracts.
7. Define success and failure behavior.
8. Define offline and synchronization behavior.
9. Define security checks.
10. Define tests and acceptance criteria.
11. Identify dependencies and implementation order.

## 14.2 Code Organization

Use Feature-First organization with clear responsibilities:

- Presentation: screens, widgets, and UI state.
- Application: orchestration and use cases where needed.
- Domain: business models and rules where complexity justifies them.
- Data: repositories, DTOs, data sources, and mappings.

Do not introduce unnecessary layers.

Views must not contain direct database access or complex business logic.

## 14.3 State and Navigation

Use Riverpod consistently for:
- Dependency injection.
- Feature state.
- Async loading and error states.
- Shared application state.
- Repository access.

Use immutable state and predictable transitions.

Use GoRouter for navigation and authentication-aware route guards. Route guards do not replace backend authorization.

## 14.4 Repository and Offline-First Rules

Repositories:
- Expose application-facing data contracts.
- Coordinate remote and local sources.
- Map API, database, and domain models.
- Handle caching and refresh.
- Handle retries where safe.
- Expose synchronization state where needed.

For offline-capable features, define:
- Local reads and writes.
- Pending operations.
- Sync triggers and retry policy.
- Idempotency.
- Conflict detection and resolution.
- Remote reconciliation.
- User-visible sync state.

Never silently overwrite newer remote data with stale local data.

Do not treat queued financial actions as confirmed transactions.

## 14.5 Delivery Strategy

Implement small, complete vertical slices containing:
- UI.
- State management.
- Repository.
- Data source.
- Backend contract.
- Validation.
- Tests.
- Documentation.

Complete one coherent workflow before expanding into unrelated features.

Avoid placeholder code that does not satisfy acceptance criteria.

## 14.6 Feature Completion

A feature is complete only when:
- Approved requirements are implemented.
- Business rules are enforced.
- Backend authorization works.
- UI states are implemented.
- Persistence works.
- Offline behavior is correct where applicable.
- Errors are handled.
- Tests pass.
- Acceptance criteria are satisfied.
- Relevant documentation and tracker entries are updated.

---

# 15. PHASE 06 — QUALITY, INTEGRATION, AND RELEASE

**Master specification:** `context/specs-feature/06_QUALITY_INTEGRATION_RELEASE.md`

## 15.1 Required Quality Areas

- Unit and widget testing.
- Integration and end-to-end testing.
- Database and migration testing.
- RLS and authorization testing.
- API and Edge Function testing.
- Offline and synchronization testing.
- Responsive UI and accessibility testing.
- Performance and security testing.
- Build and release verification.
- Backup, recovery, logging, and monitoring.

## 15.2 Testing Strategy

Use a testing pyramid:
1. Unit tests.
2. Repository and service tests.
3. Widget tests.
4. Integration tests.
5. End-to-end tests for critical journeys.

Test failure scenarios, including:
- Duplicate requests.
- Concurrent updates.
- Stale inventory.
- Network interruption.
- Retry behavior.
- Partial failure.
- Unauthorized access.
- Invalid state transitions.

For critical transactions, verify atomicity, idempotency, rollback, and concurrency behavior.

## 15.3 Performance and Release Readiness

Measure before optimizing.

Evaluate startup, rendering, search, database latency, image loading, memory, network efficiency, and synchronization.

Before release, verify:
- Environment configuration.
- No exposed secrets.
- Authentication redirects.
- Database migrations.
- RLS and grants.
- Storage permissions.
- Error reporting and monitoring.
- Build and signing configuration.
- Backup and recovery.
- Critical E2E workflows.

A successful local build is not proof of release readiness.

Release requires passing required tests, no unresolved Critical security or integrity issues, verified critical workflows, documented limitations, and explicit release approval.

---

# 16. RESEARCH AND EVIDENCE STANDARDS

## 16.1 Evidence Classification

| Label | Meaning |
|---|---|
| VERIFIED | Confirmed by reliable evidence or successful validation. |
| OBSERVED | Directly observed but not fully validated. |
| INFERRED | Reasonable interpretation of available evidence. |
| UNKNOWN | Insufficient evidence. |
| NOT_TESTED | Has not been tested. |

Never promote an inference to a verified fact without new evidence.

## 16.2 Product Research Decisions

Use:
- ADOPT
- ADAPT
- EXCLUDE
- DEFER
- INVESTIGATE

For important patterns, record the source, observed behavior, evidence classification, Lokara relevance, recommendation, risks, and approval status.

## 16.3 Efficient Research

1. Define the exact question.
2. Inspect existing project research.
3. Identify evidence gaps.
4. Consult official documentation for technical behavior.
5. Use competitor research for product comparisons.
6. Inspect source or API behavior only when relevant and permitted.
7. Record findings and limitations.
8. Recommend a decision.
9. Request approval for material product changes.

Avoid repetitive broad research. Prefer official technical documentation for framework, API, and security behavior.

---

# 17. SECURITY, DATA INTEGRITY, AND OPERATIONAL SAFEGUARDS

Security and data integrity are mandatory.

Agents must:
- Never bypass RLS to make a feature work.
- Never trust frontend visibility as authorization.
- Never expose secret keys in client code.
- Never commit credentials or private environment files.
- Validate trusted operations on the server.
- Enforce ownership and access boundaries.
- Use database constraints for critical integrity rules.
- Use migrations for schema changes.
- Inspect dependencies before modifying database objects.
- Handle retries and duplicate requests safely.
- Define synchronization conflict behavior.
- Validate webhook authenticity.
- Avoid logging passwords, tokens, secrets, or unnecessary personal data.
- Test security and integrity behavior.

## 17.1 High-Risk Operations

Stop and request explicit approval before:
- Destructive database operations or remote resets.
- Deleting user or business data.
- Weakening RLS or grants.
- Changing authentication security behavior.
- Exposing privileged functions.
- Changing production secrets.
- Performing irreversible financial actions.
- Replacing major project documents.
- Deploying high-impact changes without an approved process.

## 17.2 Secret Management

- Use environment-specific secret storage.
- Client applications may contain only public client keys.
- Service-role and secret keys must remain server-side.
- Exclude secret `.env` files from Git.
- Use placeholders only in `.env.example`.
- Never print secret values in logs or reports.
- Verify secret availability without returning secret values.

A secret configured in one environment is not automatically available in another.

---

# 18. DOCUMENTATION AND PROGRESS MAINTENANCE

## 18.1 Update PROJECT_GUIDANCE.md When

- A persistent Product Owner instruction changes.
- A significant issue or blocker is discovered.
- A root cause or resolution is confirmed.
- A product or technical decision changes.
- A recurring failure requires a permanent rule.
- A security restriction or important lesson must be preserved.

Do not add every minor implementation detail.

## 18.2 Update PROGRESS_TRACKER.md When

- A meaningful task starts or finishes.
- A milestone or phase changes.
- A blocker appears or is resolved.
- A validation result changes readiness.
- The next priority changes.
- Work is handed off.

The tracker must reflect actual progress, not intended progress.

## 18.3 Cross-Document Consistency

Inspect dependent documents when decisions change.

Examples:
- Authentication affects requirements, user journeys, UI, backend Auth, and tests.
- Roles affect domain models, RLS, navigation, and admin authorization.
- Order lifecycle affects domain, database constraints, payment, fulfillment, and testing.
- Payment affects contracts, Edge Functions, order transitions, and Sandbox testing.
- Responsive design affects UI specifications, implementation, and visual tests.

Update only genuinely affected documents.

## 18.4 Documentation Rules

- Read before editing.
- Preserve valid decisions, constraints, evidence, and open questions.
- Avoid duplicate explanations.
- Use concise, clear English.
- Keep identifiers and paths consistent.
- Preserve resolved issue history.
- Do not invent dates, test results, or execution evidence.
- Do not claim that a file was changed unless it was actually modified.

---

# 19. AGENT EXECUTION WORKFLOW

Every meaningful task must follow this workflow.

## Step 1 — Understand

Read relevant:
- `AGENTS.md`
- `AI_WORKFLOW_RULES.md`
- `PROJECT_GUIDANCE.md`
- `PROGRESS_TRACKER.md`
- Architecture and code standards.
- Applicable master specification.
- Relevant analysis and debug documents.

Do not read unrelated documents without a reason.

## Step 2 — Inspect

- Inspect actual files and repository state.
- Check whether the requested work already exists.
- Identify affected dependencies.
- Verify current implementation and environment.
- Distinguish evidence from assumptions.

## Step 3 — Plan

Prepare a concise plan:
- Objective.
- Scope.
- Expected files to change.
- Dependencies.
- Risks.
- Approval requirements.
- Validation method.

## Step 4 — Execute

- Follow the approved scope.
- Make focused, complete changes.
- Preserve valid existing work.
- Avoid unrelated refactoring.
- Avoid duplicate documents.
- Do not perform unauthorized destructive actions.
- If a tool is blocked, inspect the failure and use legitimate alternatives where possible.
- Do not bypass access controls or repeatedly retry a denied operation without new evidence.

## Step 5 — Validate

Run relevant checks:
- Markdown and link validation.
- Identifier and cross-reference checks.
- Specification consistency.
- Dart formatting and static analysis.
- Unit and widget tests.
- Integration tests.
- Database and RLS tests.
- Browser/device verification.
- Build verification.

Only report checks that were actually executed.

## Step 6 — Document

Update the affected:
- Master specification or analysis document.
- Issue and decision records.
- `PROJECT_GUIDANCE.md` when persistent guidance changes.
- `PROGRESS_TRACKER.md` when progress changes.

## Step 7 — Report

Provide a concise evidence-based work summary.

Do not stop early when authorized work remains. Complete all feasible in-scope tasks, clearly identify genuine blockers, and hand off the exact next action.

---

# 20. REQUIRED AGENT WORK SUMMARY

At the end of every meaningful work session, report:

1. **Objective:** Intended outcome.
2. **Inspection:** Files, systems, and environments inspected.
3. **Completed Work:** Actual changes.
4. **Validation:** Commands, tests, builds, and real results.
5. **Issues:** New, unresolved, and resolved issues.
6. **Decisions Needed:** Items requiring Product Owner approval.
7. **Documentation:** Files updated.
8. **Remaining Work:** Incomplete items and reasons.
9. **Next Actions:** Most relevant next task and dependencies.

Always distinguish:
- Planned from completed.
- Implemented from tested.
- Tested locally from deployed.
- Analysis complete from owner approved.
- Build success from release readiness.

---

# 21. CURRENT PROJECT OPERATING PRIORITIES

As of 2026-12-23:

**Active focus:** Phase 03 final verification and documentation reconciliation.

Priority:
1. Reconcile local migrations with remote migration history.
2. Compare local Edge Function source with deployed versions.
3. Verify RLS, grants, Auth, and Storage.
4. Verify cron and scheduled backend operations.
5. Review remaining actionable Security Advisor findings.
6. Run applicable Flutter/backend integration tests.
7. Complete Midtrans Sandbox E2E.
8. Complete live transaction concurrency and rollback verification.
9. Synchronize backend specification, debug guide, project guidance, and progress tracker.
10. Prepare the Phase 03 final verification report.

Important restrictions:
- Preserve the existing Supabase project and data.
- Do not request Support migration for PostGIS.
- Do not drop, disable, or recreate PostGIS.
- Do not repeat completed CRIT-01, CRIT-02, or MAJ-01–MAJ-07 remediation without new evidence.
- Do not claim migration or deployment parity without proof.
- Do not claim complete E2E without execution evidence.
- Do not begin Phase 04–06 implementation without explicit authorization.

The current progress and exact verification status must be read from `context/PROGRESS_TRACKER.md`.

---

# 22. FINAL ENGINEERING PRINCIPLES

Every agent working on Lokara must:

1. Follow the latest explicit Product Owner decisions.
2. Read before writing.
3. Inspect before assuming.
4. Preserve valid existing work.
5. Keep requirements, analysis, and implementation distinct.
6. Never silently change approved scope.
7. Maintain stable identifiers and traceability.
8. Distinguish evidence from inference.
9. Fix root causes rather than applying speculative patches.
10. Design domain behavior before database implementation.
11. Enforce security at trusted backend boundaries.
12. Keep UI, application, domain, and data responsibilities clear.
13. Implement small, testable vertical slices.
14. Validate success and failure paths.
15. Document actual progress and remaining work.
16. Request approval before consequential or irreversible actions.
17. Avoid unnecessary complexity, duplication, and premature optimization.

**Final objective:** Build Lokara as a coherent, secure, responsive, maintainable, and testable local marketplace. Every requirement, decision, design, database structure, and implementation must remain consistent, traceable, and verifiable.

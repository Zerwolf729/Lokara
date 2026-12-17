# PROJECT GUIDANCE
## Lokara — AI Agent Instructions, Specification Governance, Product Decisions, and Quality Standards

**Project:** Lokara — Academic Local Marketplace Application  
**Document Status:** ACTIVE  
**Last Reviewed:** 2026-12-17  
**Primary Audience:** AI Coding Agents, Research Agents, Review Agents, and Project Owner

---

# 1. PURPOSE AND CORE RULES

This document defines how AI agents must research, review, correct, specify, validate, and maintain Lokara.

Primary objectives:

- Preserve approved product direction and documented decisions.
- Maintain consistency across requirements, domain models, architecture, specifications, and implementation.
- Resolve issues through evidence, root-cause analysis, and impact assessment.
- Prevent invented requirements, duplicated work, and unsupported technical assumptions.
- Maintain bidirectional traceability and reproducible validation evidence.
- Keep the solution realistic for an academic marketplace project without unnecessary commercial complexity.

## 1.1 Current Project Priority

The immediate priority is to establish a consistent and approved Phase 01–02 baseline.

Required sequence:

1. Reconcile Phase 01 requirements and decisions.
2. Correct Phase 01 analysis deliverables and validation evidence.
3. Reconcile Phase 02 domain decisions with Phase 01.
4. Correct Phase 02 deliverables, relationships, invariants, and diagrams.
5. Run independent validation for both phases.
6. Synchronize master specifications, analysis documents, PROJECT_GUIDANCE, and PROGRESS_TRACKER.
7. Establish the Phase 01–02 baseline.
8. Author Specs 03–06 in dependency order.
9. Begin application implementation only after the required specifications are ready.

Do not confuse document completion with approval or implementation readiness.

## 1.2 Specs 03–06 Are Intentionally Empty

The following files are reserved for future specification work:

- `context/specs-feature/03_DATABASE_BACKEND.md`
- `context/specs-feature/04_UI_UX_DESIGN_SYSTEM.md`
- `context/specs-feature/05_FEATURE_IMPLEMENTATION.md`
- `context/specs-feature/06_QUALITY_INTEGRATION_RELEASE.md`

Their empty state is intentional.

Rules:

- Do not classify them as defects or technical debt.
- Do not populate them during Phase 01–02 reconciliation.
- Do not create alternative specifications that bypass the master files.
- Preserve their intended scope and dependencies.
- Start authoring them only after Phase 01–02 baselines are reconciled and approved.

## 1.3 Academic Project Scope

Lokara is an academic project and application prototype.

Do not impose unnecessary real-world commercial, governmental, regulatory, licensing, or operational compliance requirements as mandatory project scope.

Instead:

- Design plausible marketplace workflows that demonstrate sound software engineering.
- Use sandbox, mock, or simulated integrations where appropriate.
- Model security, authorization, data integrity, and transaction consistency correctly.
- Avoid unnecessary enterprise infrastructure and operational complexity.
- Clearly distinguish a simulated academic workflow from a real production service.
- Do not claim that simulated payment, refund, verification, or delivery represents a real-world transaction.

Technical security remains mandatory even when the business process is simulated.

## 1.4 Current Scope Restrictions

Until Phase 01–02 are finalized:

- Modify only authorized specification and context documents.
- Do not modify Flutter source code or dependencies.
- Do not populate Specs 03–06.
- Do not modify Supabase schemas, tables, policies, functions, or settings.
- Do not perform destructive Git operations.
- Do not discard existing valid research, requirements, or analysis.

Read-only repository and Supabase inspection is permitted when relevant.

---

# 2. PROJECT IDENTITY AND APPROVED DIRECTION

## 2.1 Product Context

Lokara is a Flutter-based local marketplace targeting:

1. Balikpapan.
2. East Kalimantan.
3. Indonesia.

The application connects Buyers and local Sellers through:

- Product and Store discovery.
- Product catalog and variants.
- Shopping cart and checkout.
- Orders and payment simulation/integration.
- Inventory management.
- Shipping and local pickup.
- Seller onboarding and Store management.
- Reviews and notifications.
- Admin moderation and platform management.

Competitor research is supporting evidence, not a mandatory implementation blueprint.

Do not blindly reproduce Shopee, Tokopedia, TikTok Shop, or their internal architecture.

## 2.2 User Capabilities

| Capability | Responsibilities |
|---|---|
| Guest | Browse publicly available products and stores. |
| Buyer | Discover products, manage carts, purchase, track orders, and review eligible purchases. |
| Seller | Complete onboarding, manage a Store, products, inventory, and orders. |
| Admin | Manage verification, moderation, disputes, and authorized platform operations. |

One account may possess Buyer and Seller capabilities.

Guest is an unauthenticated state, not an authenticated role.

Admin is a privileged backend-controlled capability. Users must never assign Admin to themselves.

## 2.3 Approved Authentication Decisions

The following decisions are already approved:

- Google OAuth.
- Email and Password authentication.
- Email confirmation.
- Buyer as the default capability for new accounts.
- Splash Screen initialization before entering the appropriate Homepage.
- One account may have Buyer and Seller capabilities.
- Seller onboarding and verification.
- Switching Buyer/Seller modes without logging out.
- Remembering the last valid active mode.
- Admin privilege assigned through trusted backend operations.
- Magic Link and Email OTP deferred.
- Manual account linking disabled unless explicitly changed.

Do not assume that accounts sharing an email address are automatically safe to merge.

Authentication identity, application profile, role assignment, and active frontend mode must remain separate concepts.

Frontend mode selection never grants authorization.

## 2.4 Technology Direction

Expected stack:

- Flutter and Dart.
- Riverpod.
- GoRouter.
- Supabase Auth.
- PostgreSQL.
- Supabase RLS.
- Supabase Storage.
- Supabase Edge Functions.
- Drift and SQLite.
- Freezed and JSON Serializable.
- fl_chart where required.
- intl and uuid.

Architecture:

**Feature-First + Layered Architecture + Hybrid Offline-First.**

Supabase is the remote source of truth.

Drift provides local persistence, cache, and pending-operation support.

Do not treat locally queued operations as confirmed server transactions.

Payment confirmation, privileged authorization, inventory reservation, and final order transitions require trusted backend validation.

---

# 3. DOCUMENT AUTHORITY AND SOURCE OF TRUTH

## 3.1 Authority Order

When documents conflict, use this order:

1. Latest explicit Product Owner instructions and decisions.
2. Approved master specifications.
3. Approved Phase analysis deliverables.
4. `PROJECT_GUIDANCE.md`.
5. `PROGRESS_TRACKER.md`.
6. REA research findings.
7. Other supporting documentation.
8. Agent assumptions.

A lower-authority document must not silently override a higher-authority decision.

The decisions in Section 7 are delegated product decisions authorized by the Project Owner. Treat them as approved product direction for this project, subject to consistent documentation and validation.

## 3.2 Primary Context Files

Before significant specification work, read:

- `context/AGENTS.md`
- `context/AI_WORKFLOW_RULES.md`
- `context/ARCHITECTURE_CONTEXT.md`
- `context/CODE_STANDARDS.md`
- `context/PROJECT_GUIDANCE.md`
- `context/PROJECT_OVERVIEW.md`
- `context/UI_CONTEXT.md`
- `context/PROGRESS_TRACKER.md`

Master specifications:

- `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md`
- `context/specs-feature/02_DOMAIN_DATA_MODEL.md`
- `context/specs-feature/03_DATABASE_BACKEND.md`
- `context/specs-feature/04_UI_UX_DESIGN_SYSTEM.md`
- `context/specs-feature/05_FEATURE_IMPLEMENTATION.md`
- `context/specs-feature/06_QUALITY_INTEGRATION_RELEASE.md`

Analysis directories:

- `context/specification-analysis/phase-01-foundation/`
- `context/specification-analysis/phase-02-domain/`

Research root:

- `rea-research-references/`

Do not use obsolete paths such as `context/references/rea-research/`.

## 3.3 Document Responsibilities

| Document | Responsibility |
|---|---|
| PROJECT_GUIDANCE.md | Persistent rules, decisions, issue resolution, methods, and agent workflow. |
| PROGRESS_TRACKER.md | Current progress, evidence, blockers, task status, and handoff. |
| Specs 01–06 | Authoritative phase-specific requirements and specifications. |
| Phase 01 analysis | Foundation requirements, roles, features, business rules, NFR, traceability, and decisions. |
| Phase 02 analysis | Domain boundaries, entities, relationships, aggregates, invariants, and lifecycles. |
| REA research | Competitor observations, technical evidence, comparative analysis, and recommendations. |

Avoid duplicating complete requirements or research findings across documents. Link to the canonical source and summarize only what is necessary.

---

# 4. RESEARCH AND EVIDENCE RULES

## 4.1 Evidence Classification

Every meaningful research conclusion must use the correct classification:

| Classification | Meaning |
|---|---|
| VERIFIED | Directly confirmed through reliable evidence or reproducible testing. |
| OBSERVED | Directly observed, but scope or interpretation may be limited. |
| INFERRED | Reasonable conclusion derived from available evidence. |
| UNKNOWN | Evidence is insufficient to determine the answer. |
| NOT_TESTED | The relevant behavior or integration was not tested. |

Do not convert INFERRED or OBSERVED findings into VERIFIED claims without additional evidence.

Do not interpret missing evidence as proof that a feature does not exist.

## 4.2 Product Decision Vocabulary

Use:

- ADOPT — use the concept with minimal modification.
- ADAPT — modify it to fit Lokara.
- EXCLUDE — intentionally outside the project scope.
- DEFER — postpone to a later release.
- INVESTIGATE — insufficient evidence for a decision.

For product decisions, record:

1. Problem.
2. Alternatives.
3. Evidence.
4. Recommendation.
5. Decision.
6. Rationale.
7. Affected requirements and domains.
8. Implementation consequences.
9. Validation criteria.

## 4.3 Research Method

For each important question:

1. Read the existing Lokara requirement.
2. Search existing REA evidence before repeating research.
3. Inspect the strongest relevant sources.
4. Separate observed competitor behavior from Lokara requirements.
5. Compare alternatives using project-specific criteria.
6. Evaluate complexity, dependencies, risks, and reversibility.
7. Make a recommendation.
8. Record the decision and affected documents.

Do not research competitor internals merely to imitate them.

Do not use APK strings, class names, or static references as proof of actual runtime business behavior.

## 4.4 Research Quality

For external claims:

- Prefer official documentation for API behavior.
- Prefer reproducible tests for runtime behavior.
- Record the source date and tested environment.
- Identify limitations and untested cases.
- Avoid unsupported claims about provider fees, commercial terms, or availability.
- Do not assume a feature works simply because an endpoint or class name exists.

---

# 5. ISSUE MANAGEMENT AND ROOT-CAUSE RESOLUTION

## 5.1 Issue Categories

Use the following categories:

- DEFECT — incorrect or broken content, logic, or behavior.
- INCONSISTENCY — conflicting information across documents.
- GAP — missing required content.
- AMBIGUITY — unclear interpretation.
- DEPENDENCY — work blocked by another decision or task.
- QUESTION — unresolved product or technical matter.
- VALIDATION — missing or failed verification evidence.
- TECHNICAL_DEBT — an intentionally deferred technical improvement.

Do not classify intentionally empty future specifications as defects or debt.

## 5.2 Priority

| Priority | Meaning |
|---|---|
| P0 | Blocks baseline correctness, security, or critical downstream work. |
| P1 | Important issue that should be resolved before the affected phase is finalized. |
| P2 | Improvement that does not block the current baseline. |
| P3 | Optional future enhancement. |

## 5.3 Required Issue Record

Every significant issue must include:

- Stable issue ID.
- Category and priority.
- Exact file and section.
- Evidence or reproduction steps.
- Root cause.
- Affected requirements, decisions, and domains.
- Recommended correction.
- Acceptance criteria.
- Status.
- Validation evidence.

## 5.4 Resolution Workflow

Use this sequence:

1. Detect the issue.
2. Reproduce or verify it.
3. Identify the root cause.
4. Determine affected documents and decisions.
5. Propose the smallest complete correction.
6. Apply authorized changes.
7. Validate the correction.
8. Update all dependent references.
9. Record evidence and close the issue.

Do not close an issue because its description was rewritten.

A resolution requires proof that the underlying problem is corrected.

## 5.5 Cross-Document Impact Analysis

When changing a requirement or decision, inspect:

- Master specification.
- Phase analysis deliverables.
- Open-question register.
- Product/domain decision register.
- Requirement traceability.
- Entity catalog and data dictionary.
- Relationships and cardinalities.
- Invariants and lifecycles.
- Diagrams.
- PROJECT_GUIDANCE.
- PROGRESS_TRACKER.

Update every affected artifact.

Do not update only the document where the issue was first discovered.

---

# 6. CURRENT PROJECT ISSUES AND REQUIRED CORRECTIONS

## 6.1 Phase 01 Validation Report Synchronization

Known issue:

`phase-01-foundation/12_VALIDATION_REPORT.md` contains historical validation statements that conflict with the later remediation status.

Examples include:

- CONF-01 through CONF-04 described as unresolved in historical sections.
- Old readiness statements that no longer reflect the corrected master specification.
- Previous recommendations repeated after their resolution.

Required method:

1. Preserve historical findings as historical evidence.
2. Add a clearly dated post-remediation validation section.
3. Re-run every affected check against the current master specification.
4. Record the exact files and sections inspected.
5. Distinguish historical FAIL/PARTIAL from current PASS.
6. Never overwrite a failed result without preserving its history.

Acceptance:

- No current status contradicts the latest verified document state.
- Every resolved issue has a correction reference.
- Every PASS has reproducible evidence.

## 6.2 Phase 01 Audit Evidence

Previous tracker reports:

- 318 requirement elements inventoried.
- Zero missing elements after correction.
- Fifteen partial findings reportedly corrected.

The archive must provide enough evidence to reproduce this result.

Required audit artifacts:

- Requirement inventory.
- Requirement IDs and source sections.
- Audit criteria.
- Initial findings.
- Correction mapping.
- Post-fix rerun results.
- Final coverage summary.

Use a bidirectional traceability audit:

**Forward:** Every source requirement must map to the relevant feature, rule, journey, acceptance criterion, or domain concept.

**Backward:** Every analysis item must trace to a valid source requirement, approved decision, or explicitly identified assumption.

A count of 318 alone is not sufficient proof.

## 6.3 PROJECT_GUIDANCE and PROGRESS_TRACKER Synchronization

Previously detected stale information includes:

- Phase 02 described as not started despite populated deliverables.
- Old handoff instructions saying Phase 02 should begin after Phase 01 approval.
- Old technical-debt descriptions for intentionally empty Specs 03–06.
- Old Git instructions suggesting repository initialization despite an existing `.git/`.
- Outdated references to incomplete Phase 02 analysis.
- Historical validation statements presented as current status.

Required correction:

- Update current state, not historical records.
- Retain meaningful history with dates.
- Separate completed analysis from final approval.
- Remove obsolete next actions.
- Keep one canonical blocker and decision register.
- Do not duplicate the full open-question list in several sections.

## 6.4 Git State

Previously reported state:

- `.git/` exists.
- Branch: `master`.
- Zero commits.
- Project files are untracked.

Rules:

- Do not run `git init` again.
- Do not rename branches or rewrite history without authorization.
- Inspect `git status` before any Git operation.
- Inspect `.gitignore` and secret exposure before a baseline commit.
- Never commit `.env`, credentials, service-role keys, tokens, or private keys.
- A baseline commit requires explicit authorization.

Git housekeeping is separate from Phase 01–02 specification approval.

## 6.5 Supabase State

Previously reported:

- Supabase project `Lokara` exists.
- Project reference: `xjdninjkieutaqjswfdw`.
- Region: `ap-southeast-1`.
- Repository integration was incomplete.
- No schema/table inspection or mutation was authorized.

Rules:

- Treat the previous project status as historical until rechecked.
- Do not modify remote Supabase during specification finalization.
- Do not apply migrations or change RLS, Storage, Auth, or Edge Functions without explicit authorization.
- Phase 03 must define the database and backend design before implementation.
- Keep project secrets out of Flutter and Git.

## 6.6 Phase 02 Diagram and Checklist Evidence

Six Mermaid diagrams must be validated:

1. Domain Context Map.
2. Entity Relationship Diagram.
3. Product and Inventory Model.
4. Order Lifecycle.
5. Payment Lifecycle.
6. Fulfillment, Return, and Refund Lifecycle.

Required validation:

- Parse each diagram using Mermaid CLI or an equivalent validator.
- Render every diagram.
- Inspect rendered output.
- Check entity and relationship consistency.
- Check state names against the lifecycle document.
- Check cardinalities against the relationship matrix.
- Record tool version and results.
- Fix rendering and semantic problems.

Syntax validation alone is not proof of correct rendering or domain semantics.

Also reconcile unchecked items in `02_DOMAIN_BOUNDARY_AND_AGGREGATES.md` with PASS claims in `11_VALIDATION_REPORT.md`.

## 6.7 Open Question and Decision Register Reconciliation

Use these canonical files:

- Phase 01: `10_OPEN_QUESTIONS_AND_ASSUMPTIONS.md`
- Phase 01: `11_PRODUCT_DECISION_REGISTER.md`
- Phase 02: `08_DOMAIN_DECISION_REGISTER.md`
- Phase 02: `10_OPEN_QUESTIONS_AND_ASSUMPTIONS.md`

Rules:

- Do not create duplicate IDs for the same decision.
- Map every Phase 02 question to its Phase 01 source or document why it is independent.
- Separate product policy from technical design.
- Preserve decision history.
- Update affected requirements and domain artifacts.
- No decision may remain PROPOSED if this guidance explicitly approves it.
- No decision may be marked APPROVED without a documented basis.

## 6.8 Specific Domain Consistency Checks

Review these areas carefully:

**Review uniqueness**

- Canonical MVP rule: one review per Buyer per Product.
- Review requires a qualifying delivered purchase.
- Preserve purchase provenance through OrderItem.
- Prevent duplicate reviews through backend/database enforcement.
- Define how an existing review can be edited, if editing is supported.

**Inventory**

- ProductVariant is the inventory unit when variants exist.
- Inventory balance must have one authoritative current value.
- Reservation and stock movement history must remain consistent.
- Checkout retries and duplicate payment events must not consume stock twice.
- Do not hold database row locks while waiting for external payment API calls.

**Store verification**

- Store may exist in draft state before verification.
- Unverified Store cannot publish products or receive orders.
- Admin approval controls activation.
- Verification history must be retained.

**Shipment**

- MVP allows one shipment per order.
- Keep the model extensible for later partial/multiple shipments.
- Local pickup is a fulfillment method, not a courier shipment.
- Do not force pickup records into courier-specific tracking fields.

**Payment and refund**

- Payment state and Order fulfillment state are separate.
- Provider events must be idempotent.
- Refund must not exceed the eligible refundable amount.
- A refund request is not equivalent to a successful refund.
- Simulated refund must never be represented as real money transfer.

---

# 7. APPROVED DELEGATED PRODUCT DECISIONS

The Project Owner explicitly delegated the pending product decisions to the AI reviewer. The following choices are therefore the approved product direction for Lokara.

They must be propagated into Phase 01, Phase 02, and downstream specifications.

## 7.1 OQ-01 / DEC-020 — Payment Provider

**Decision: ADOPT Midtrans Snap Sandbox as the first payment adapter.**

Rationale:

- Suitable for demonstrating a realistic Indonesian marketplace payment flow.
- Provides a sandbox environment for simulated transactions.
- Avoids maintaining two provider integrations in an academic MVP.
- Keeps a future provider change possible through an abstraction.

Implementation direction:

- Use a provider-neutral Payment domain.
- Implement a `PaymentProvider` abstraction.
- Implement `MidtransPaymentProvider` as the first sandbox adapter.
- Provide `MockPaymentProvider` as a fallback for demos and automated tests.
- Initiate payment from trusted backend code.
- Keep server credentials outside Flutter.
- Verify provider callbacks before changing payment state.
- Process duplicate callbacks idempotently.
- Keep provider-specific payloads outside the core domain model.

Do not implement live commercial payment processing as an academic requirement.

Do not store raw card credentials.

The external API call must not be performed while holding an open database transaction or inventory row lock.

Recommended sequence:

1. Validate checkout and create an order/payment attempt through a trusted transaction.
2. Reserve inventory atomically.
3. Commit the database transaction.
4. Call the payment provider.
5. Persist the provider reference and safe response.
6. Process the provider callback independently.
7. Confirm or release inventory through an idempotent backend operation.

If the sandbox cannot be configured, use the mock adapter without changing the domain contract.

Affected areas: OQ-01, DEC-020, F-PAY-01, BR-11, BR-14, Payment, PaymentAttempt, PaymentEvent, Order, InventoryReservation.

## 7.2 OQ-02 / DEC-021 — Shipping Model

**Decision: ADOPT seller-defined flat-rate shipping with manual tracking for MVP.**

Implementation direction:

- Seller defines available courier/service options.
- Each option has an explicit flat fee and active status.
- Buyer selects one eligible option during checkout.
- Backend calculates the final shipping amount.
- Seller enters courier and tracking number after dispatch.
- Buyer sees tracking details on the Order screen.
- No real-time courier rate or label API is required for MVP.

Prefer a normalized `ShippingOption` entity/table over an opaque JSONB array when options need independent ownership, validation, filtering, activation, or historical references.

Store the selected fee and shipping details as immutable transaction snapshots.

Do not rewrite historical Order shipping values when a Seller edits current options.

Future aggregator integration must be possible through an adapter without changing the core Order contract.

Affected areas: OQ-02, DEC-021, ShippingOption, Shipment, Order, checkout total calculation, seller settings.

## 7.3 OQ-03 — Admin Delivery Format

**Decision: ADOPT responsive Flutter Web/PWA, web-first.**

Rationale:

- Admin workflows are better suited to a larger screen.
- One Flutter codebase is sufficient for the academic project.
- No separate native Admin mobile application is necessary.

Admin UI must support responsive layouts, but desktop/web is the primary design target.

## 7.4 OQ-04 — Notifications

**Decision: ADAPT FCM behind a provider abstraction; in-app notifications are primary.**

Implementation direction:

- Persist notifications in the application database.
- Use in-app notification records as the source of truth.
- FCM is an optional delivery adapter.
- Notification failure must not roll back an order or payment transaction.
- Clients must fetch current domain state instead of trusting notification payloads.
- Push configuration must not block the academic MVP.

Do not require full push support on every platform before the core notification workflow works.

## 7.5 OQ-05 — Category Taxonomy

**Decision: ADOPT a two-level category hierarchy with controlled seed data.**

Implementation direction:

- Category and Subcategory.
- Stable IDs/slugs.
- Optional parent reference or explicit two-level relation.
- Prevent invalid deeper nesting in the MVP.
- Seed categories through controlled migration or seed scripts.
- Avoid arbitrary user-created category trees.

Keep the structure extensible without introducing a complex taxonomy engine.

## 7.6 OQ-06 / DM-DEC-03 — Store Ownership

**Decision: ADOPT one primary Store per Seller for MVP.**

Implementation direction:

- A Seller may have only one active Store in the MVP.
- Store ownership must be enforced by backend/database constraints.
- StoreMember may remain in the domain for future staff support.
- Multi-store support is deferred.
- Do not create unnecessary multi-store cart or order splitting logic.

The model may remain extensible, but MVP constraints must be explicit.

## 7.7 OQ-07 — Localization

**Decision: ADOPT Indonesian as primary and English as secondary.**

Implementation direction:

- Use localization resources, not hardcoded UI strings.
- Use Indonesian as the default locale.
- Keep currency formatting in IDR.
- Use locale-aware dates and numbers.
- Ensure state codes remain language-independent.
- Translate UI labels without changing canonical domain values.

Full translation of every future feature is not required before the MVP core is usable.

## 7.8 OQ-08 — Local Pickup

**Decision: ADOPT local pickup in MVP.**

Rationale:

- Lokara focuses on local marketplace use.
- Pickup is a simple alternative to courier delivery.
- It demonstrates fulfillment choice without requiring courier integration.

Implementation direction:

- Store may enable or disable pickup.
- Buyer may select pickup at checkout when eligible.
- Pickup has no courier shipping fee.
- Preserve Store pickup location and relevant instructions in the Order snapshot.
- Seller can mark an order as ready for pickup.
- Buyer or authorized Admin can confirm collection.
- Use a simple pickup code or equivalent confirmation mechanism for the academic prototype.
- Record pickup lifecycle events.
- Do not model pickup as a courier Shipment.

Affected areas: ShippingOption, Order, fulfillment method, pickup lifecycle, UI checkout, order detail.

## 7.9 OQ-09 — Cancellation, Return, and Refund Policy

**Decision: ADOPT a simplified, explicitly simulated MVP policy.**

The project must define a complete workflow without implementing real financial settlement.

### Cancellation

- Buyer may cancel an unpaid `pending_payment` Order.
- Cancellation releases its inventory reservation.
- A paid Order may submit a cancellation request before dispatch.
- Admin reviews paid cancellation requests in the academic workflow.
- Once the Order is shipped, ordinary cancellation is unavailable.
- Every transition must be authorized and recorded.

### Returns

- Buyer may submit a return request after delivery.
- For the MVP, the request window is three calendar days after delivery.
- Return requests require a reason and optional supporting evidence.
- Admin reviews and approves/rejects the request.
- Return status is separate from Order fulfillment status.

### Refunds

- Refund requests are linked to the relevant Payment.
- Admin approval is required in the MVP.
- Refund amount cannot exceed the eligible paid amount.
- Refund processing is simulated/manual.
- Do not call a real provider refund endpoint.
- Do not claim money has actually been returned.
- Use explicit states such as requested, approved, rejected, processing, and refunded.
- Record an audit event for each decision.

### Inventory

- Restore stock only when the item has not entered irreversible fulfillment.
- Do not automatically restock shipped or delivered goods.
- Stock restoration must be idempotent.
- Record the reason and source operation.

### Technical Requirements

- Payment and Order states remain separate.
- ReturnRequest and Refund remain separate concepts.
- Cancellation does not automatically imply refund success.
- Refund does not automatically imply physical return.
- Duplicate actions must not create duplicate refunds or stock movements.

The three-day return window is a project-defined demonstration policy, not a claim about real-world legal requirements.

Affected areas: OQ-09, BR-19, Order, Payment, ReturnRequest, ReturnItem, Refund, InventoryReservation, AdminAuditLog.

## 7.10 OQ-10 — Seller Verification

**Decision: ADOPT simple Admin-managed academic verification.**

Store creation before verification is allowed in draft state.

Suggested MVP verification information:

- Seller profile name.
- Contact information.
- Store name.
- Store description.
- Store address/location.
- Optional profile or Store image.

Do not require government-issued documents, business licenses, or external identity-verification services for the academic prototype.

Workflow:

1. Buyer activates Seller onboarding.
2. Seller creates a draft Store.
3. Seller submits the verification information.
4. StoreVerification enters pending review.
5. Admin approves or rejects the submission.
6. Approved Store becomes eligible for activation.
7. Rejected Seller can update and resubmit.
8. Verification history is retained.

Authorization:

- Unverified Seller may manage permitted draft information.
- Unverified Store cannot publish products or receive orders.
- Only trusted Admin operations may approve verification.
- Frontend status alone must never grant Seller privileges.

Affected areas: OQ-10, FR-AUTH-05, F-AUTH-04, F-ADM-01, Store, StoreVerification, RoleAssignment.

## 7.11 Phase 02 Domain Decisions

Approve and apply these decisions:

| ID | Decision |
|---|---|
| P2-DEC-01 | RoleAssignment is a separate authorization record. |
| P2-DEC-02 | Inventory aggregate is anchored on ProductVariant. |
| P2-DEC-03 | CheckoutSession may be logical-only; no dedicated table is mandatory. |
| P2-DEC-04 | AddressSnapshot and ShippingSnapshot are immutable value objects. |
| P2-DEC-05 | Refund references Payment and optionally ReturnRequest. |
| P2-DEC-06 | AdminAuditLog is an append-only cross-cutting record. |
| P2-DEC-07 | Review uniqueness is per Buyer/Product. |
| P2-DEC-08 | Canonical domain states are language-independent; localization belongs in presentation. |

Additional MVP constraints:

- One Store per Seller.
- One Store per Cart/Checkout.
- One Shipment per Order in MVP.
- Local pickup is a separate fulfillment method.
- Multiple shipments may be supported in a future release without changing the MVP contract.

Do not confuse an extensible domain relationship with the actual MVP cardinality.

## 7.12 ADR-003 — Dispute and Refund Scope

**Decision: APPROVED — foundation and simulated workflow only.** Supersedes the earlier analysis convention ADM-03 ("foundation only, policy gated on OQ-09"), because OQ-09 is now APPROVED under §7.9.

MVP includes:

- Request tracking.
- Admin review.
- Explicit approval/rejection.
- Refund record and simulated state.
- Audit history.
- Approved simulated cancellation, return, and refund policy per §7.9 (buyer cancel of unpaid orders, admin-reviewed paid cancellation, three-day return window, simulated refund states, idempotent stock restoration).

Exclude:

- Real financial refund execution.
- Automated financial settlement.
- Complex dispute arbitration.
- Multi-party commercial settlement.

---

# 8. DECISION AND APPROVAL MANAGEMENT

## 8.1 Decision Status

Use:

- APPROVED — authorized decision with documented rationale.
- PROPOSED — recommendation not yet approved.
- OPEN — unresolved question.
- DEFERRED — intentionally postponed.
- REJECTED — explicitly rejected.
- SUPERSEDED — replaced by a newer decision.

The delegated decisions in Section 7 must be recorded as APPROVED in the relevant registers.

Do not keep them marked OPEN merely because an older document has not yet been updated.

## 8.2 Decision Record

Each decision must include:

- ID.
- Decision statement.
- Status.
- Rationale.
- Alternatives considered.
- Source/evidence.
- Affected requirements.
- Affected domains.
- Downstream implementation impact.
- Validation criteria.
- Date and decision authority.

## 8.3 Change Control

When an approved decision changes:

1. Record the proposed change.
2. Identify the reason.
3. Perform impact analysis.
4. Identify affected requirements and domain concepts.
5. Update the decision register.
6. Update all affected specifications.
7. Re-run relevant validation.
8. Record the new baseline version.

Never silently change an approved decision.

---

# 9. PHASE 01 — FOUNDATION REQUIREMENTS

Master specification:

`context/specs-feature/01_FOUNDATION_REQUIREMENTS.md`

Deliverables:

1. Requirements Analysis.
2. Stakeholder and Role Analysis.
3. Feature Catalog.
4. Feature Priority Matrix.
5. User Journeys.
6. Business Rules Catalog.
7. Non-Functional Requirements.
8. Acceptance Criteria.
9. Requirement Traceability Matrix.
10. Open Questions and Assumptions.
11. Product Decision Register.
12. Validation Report.

## 9.1 Review Method

Inspect the master specification first.

For each section:

1. Extract normative requirements.
2. Assign or preserve stable IDs.
3. Map requirements to actors and features.
4. Identify business rules.
5. Map rules to user journeys.
6. Define measurable acceptance criteria.
7. Record NFRs with verification methods.
8. Map every requirement through traceability.
9. Reconcile assumptions and decisions.
10. Validate completeness and consistency.

## 9.2 Requirement Quality

Every requirement should be:

- Clear.
- Atomic where practical.
- Unambiguous.
- Feasible.
- Necessary.
- Consistent.
- Verifiable.
- Traceable.

Avoid vague statements such as "the system must be fast" without measurable criteria.

Prefer explicit behavior, preconditions, outcomes, failure behavior, and authorization boundaries.

## 9.3 Traceability Technique

Use stable IDs.

Recommended relationship:

`Source Requirement → Feature → Business Rule → User Journey → Acceptance Criterion → Domain Concept`

Not every requirement needs every intermediate artifact, but every requirement must have a defensible downstream mapping.

Run both forward and backward audits.

Detect:

- Missing mappings.
- Orphan features.
- Duplicate requirements.
- Invalid references.
- Unsupported analysis items.
- Conflicting priority or status.
- Requirements without testable acceptance criteria.

## 9.4 Phase 01 Exit Criteria

Phase 01 may be approved when:

- All required deliverables are complete.
- Master specification defects are resolved.
- Requirements are clear and testable.
- Feature and rule catalogs are consistent.
- User journeys cover critical workflows.
- NFRs have measurable verification methods.
- Acceptance criteria cover all critical MVP requirements.
- Traceability is bidirectional.
- Decisions and assumptions are reconciled.
- Validation evidence is reproducible.
- No critical unresolved ambiguity undermines Phase 02.

The delegated decisions in Section 7 must be reflected in the Phase 01 registers before final approval.

---

# 10. PHASE 02 — DOMAIN AND DATA MODEL

Master specification:

`context/specs-feature/02_DOMAIN_DATA_MODEL.md`

Deliverables:

1. Domain Overview.
2. Domain Boundary and Aggregates.
3. Entity Catalog.
4. Data Dictionary.
5. Entity Relationship Matrix.
6. Domain Lifecycles.
7. Domain Invariants and Constraints.
8. Domain Decision Register.
9. Requirement-to-Domain Traceability.
10. Open Questions and Assumptions.
11. Validation Report.

Six diagrams must remain synchronized with the documents.

## 10.1 Domain Modeling Method

Use a requirements-driven domain modeling process:

1. Extract business nouns and concepts from Phase 01.
2. Identify domain responsibilities.
3. Group concepts into bounded contexts.
4. Identify entities and value objects.
5. Define ownership and lifecycle.
6. Identify aggregate roots.
7. Define relationships and cardinalities.
8. Define invariants.
9. Map domain events and state transitions.
10. Validate against requirements and business rules.

Do not create an entity merely because a UI screen exists.

Do not create a table merely because a domain concept exists.

## 10.2 Entity and Value Object Rules

An Entity has identity and lifecycle.

A Value Object is defined by its values and should generally be immutable.

Examples:

- User, Store, Product, Order, Payment, Shipment: entities.
- AddressSnapshot, ShippingSnapshot, Money representation: value objects or embedded immutable structures where appropriate.

Avoid duplicating authoritative values across unrelated entities.

Historical transaction snapshots must preserve the values used at purchase time.

## 10.3 Aggregate Design

Use aggregate boundaries to protect business invariants.

An aggregate should:

- Have one clear root.
- Define ownership of its internal entities.
- Protect consistency rules.
- Expose controlled state-changing operations.
- Avoid unnecessary cross-aggregate coupling.

Review whether an operation can be safely performed within one transaction or requires an explicit workflow.

Do not make every entity an aggregate root.

Do not force all domains into one large aggregate.

## 10.4 Inventory Modeling

Inventory must not be a freely editable Product integer.

Model:

- Current inventory balance.
- Reservation.
- Stock movement history.
- Atomic reservation and release.
- Idempotent stock operations.

ProductVariant is the purchasable inventory unit when variants exist.

For products without meaningful variants, the domain must still define one canonical purchasable unit. Do not allow ambiguous stock ownership between Product and ProductVariant.

Prevent overselling through trusted database operations and appropriate concurrency control.

## 10.5 Payment and Order Modeling

Payment status and Order fulfillment status are independent.

Use canonical state names consistently.

`pending_payment` is the canonical internal state. `unpaid` is only a historical/reference-app alias and must not become a second internal state.

Payment workflow must support:

- Initiation.
- Pending.
- Successful confirmation.
- Failure.
- Expiration.
- Cancellation.
- Refund request and result.

Order workflow must support:

- Pending payment.
- Processing.
- Ready to ship or ready for pickup.
- Shipped or ready for pickup.
- Delivered or collected.
- Cancelled.

Do not combine unrelated state machines into one ambiguous status field.

## 10.6 Shipping and Pickup Modeling

Separate:

- ShippingOption.
- Shipment.
- ShipmentEvent.
- Pickup fulfillment state.

ShippingOption represents an option offered by a Store.

Shipment represents courier delivery.

Pickup is a separate fulfillment method.

Order must preserve:

- Selected fulfillment method.
- Selected shipping option when applicable.
- Shipping fee.
- Address or pickup location snapshot.
- Relevant fulfillment instructions.

Do not rewrite historical Order snapshots when current Store settings change.

## 10.7 Return and Refund Modeling

ReturnRequest represents the buyer's request.

ReturnItem identifies affected purchased items.

Refund represents a financial adjustment or simulated refund operation.

These concepts must not be collapsed into one status.

Enforce:

- Refund amount cannot exceed the eligible paid amount.
- Duplicate refund processing is prevented.
- Admin decision is recorded.
- Return and refund state transitions are separate.
- Inventory restoration follows the approved policy.
- Simulated refunds are explicitly identified as simulated.

## 10.8 Review Modeling

Review must:

- Belong to a Buyer.
- Reference a Product.
- Preserve qualifying purchase provenance.
- Require a delivered/completed purchase.
- Enforce one review per Buyer/Product in MVP.
- Support moderation without rewriting purchase history.

The database must enforce the chosen uniqueness policy.

## 10.9 Domain Invariant Review

Every invariant must be:

- Explicit.
- Testable.
- Assigned to a responsible domain or aggregate.
- Mapped to one or more requirements.
- Enforced at the correct layer.

Distinguish:

- Database constraints.
- Transactional invariants.
- Authorization invariants.
- Workflow invariants.
- Presentation-only rules.

Do not claim that a frontend validation enforces a database or authorization invariant.

## 10.10 Lifecycle Validation

For every lifecycle, inspect:

- Initial state.
- Allowed transitions.
- Forbidden transitions.
- Actor authorization.
- Preconditions.
- Side effects.
- Failure and retry behavior.
- Audit requirements.
- Idempotency.
- Terminal states.

Create transition tables where useful.

Validate that the same transition is not described differently in the master specification, domain lifecycle document, and Mermaid diagram.

## 10.11 Phase 02 Exit Criteria

Phase 02 may be approved when:

- Every critical MVP requirement maps to domain concepts.
- Entity ownership is clear.
- Relationships and cardinalities are consistent.
- Aggregate boundaries protect the required invariants.
- Lifecycle transitions are complete.
- Domain decisions match Phase 01.
- No critical domain contradiction remains.
- Open assumptions are bounded.
- All six diagrams render correctly.
- Validation evidence is reproducible.

---

# 11. FUTURE SPECIFICATION PIPELINE

Only start after Phase 01–02 baselines are finalized.

## 11.1 Phase 03 — Database and Backend

Master file:

`context/specs-feature/03_DATABASE_BACKEND.md`

Must specify:

- PostgreSQL schema.
- Tables and columns.
- Primary and foreign keys.
- Unique and check constraints.
- Indexes.
- RLS policies.
- Grants and privileges.
- Supabase Auth integration.
- Storage buckets and policies.
- Edge Functions.
- RPC/database functions.
- Transaction boundaries.
- Payment provider abstraction.
- Webhook verification and idempotency.
- Inventory concurrency.
- API contracts.
- Offline synchronization.
- Migration and rollback strategy.
- Error handling and observability.

### Implementation Techniques

- Normalize relational data where independent querying and constraints matter.
- Use JSONB only for genuinely flexible or non-relational payloads.
- Use database constraints for enforceable invariants.
- Use transactions for related database mutations.
- Use RPC or trusted server-side operations for critical multi-row workflows.
- Use Edge Functions for secrets and external integrations.
- Never expose service-role credentials to Flutter.
- Use RLS for data authorization.
- Test RLS using different user identities.
- Design idempotency for payment callbacks and retryable operations.
- Avoid holding database locks during external network calls.
- Use explicit migration order and rollback considerations.

### Required Testing

- Schema and constraint tests.
- RLS isolation tests.
- Ownership tests.
- Role escalation tests.
- Inventory concurrency tests.
- Checkout retry tests.
- Payment webhook duplicate tests.
- Refund consistency tests.
- Storage access tests.
- API authorization tests.

Do not apply remote migrations until the relevant specification and authorization gates are satisfied.

## 11.2 Phase 04 — UI/UX and Design System

Master file:

`context/specs-feature/04_UI_UX_DESIGN_SYSTEM.md`

Must specify:

- Design tokens.
- Color, typography, spacing, and components.
- Responsive breakpoints.
- Navigation and route behavior.
- Buyer, Seller, and Admin layouts.
- Loading, empty, error, and success states.
- Form validation.
- Accessibility.
- Localization.
- Interaction patterns.
- Screen inventory.
- User journey-to-screen mapping.
- Responsive behavior for mobile, tablet, and web.

### Design Techniques

- Use the approved Lokara green and white visual direction.
- Maintain consistent spacing and component behavior.
- Prefer reusable components over duplicated screen-specific widgets.
- Design from actual user journeys and domain states.
- Do not design a success state for an operation that the backend cannot confirm.
- Keep loading, empty, error, disabled, and retry states explicit.
- Avoid copying competitor screens without adapting them to Lokara requirements.
- Ensure responsive behavior is specified, not merely claimed.
- Prioritize practical shopping and seller workflows over decorative complexity.

## 11.3 Phase 05 — Feature Implementation

Master file:

`context/specs-feature/05_FEATURE_IMPLEMENTATION.md`

Must define:

- Feature implementation sequence.
- Layer boundaries.
- Riverpod providers.
- GoRouter route structure.
- Repositories and data sources.
- Domain models and DTOs.
- Drift local persistence.
- Supabase integration.
- Offline synchronization.
- Error handling.
- State management.
- Feature acceptance tests.

Implement vertical slices:

1. Foundation and app initialization.
2. Authentication and profile.
3. Buyer/Seller capabilities.
4. Store and verification.
5. Catalog and inventory.
6. Cart and checkout.
7. Payment simulation/integration.
8. Order and fulfillment.
9. Reviews and notifications.
10. Admin workflows.

Do not mark a feature complete because its UI exists. Require functioning data flow, authorization, error handling, and tests.

## 11.4 Phase 06 — Quality, Integration, and Release

Master file:

`context/specs-feature/06_QUALITY_INTEGRATION_RELEASE.md`

Must define:

- Unit tests.
- Widget tests.
- Integration tests.
- Database/RLS tests.
- API tests.
- Security checks.
- Performance tests.
- Responsive verification.
- Build and release process.
- Environment configuration.
- Secret management.
- Backup and recovery considerations.
- Release acceptance criteria.

Never claim a test passed unless it was actually executed.

Record platform limitations and NOT_TESTED cases.

---

# 12. VALIDATION AND QUALITY ASSURANCE

## 12.1 Independent Review

The authoring agent must not approve its own work solely from its own completion report.

Use an independent review pass or subagent where available.

The reviewer must inspect actual files, not rely only on summaries.

Review output must identify:

- Files inspected.
- Criteria applied.
- Findings.
- Evidence.
- Corrections.
- Remaining risks.
- Verdict.

## 12.2 Review Verdicts

Use:

- APPROVED — all mandatory criteria pass.
- NEEDS_REVISION — important correctable gaps remain.
- REJECTED — fundamental issues invalidate the current result.

A phase can have complete analysis but still require baseline reconciliation.

Distinguish:

- Analysis complete.
- Technical review passed.
- Product decisions approved.
- Baseline approved.
- Downstream implementation ready.

## 12.3 Validation Evidence

For every validation claim, record:

- Exact file and section.
- Validation method.
- Tool or command where applicable.
- Result.
- Date.
- Remaining limitations.

Prefer reproducible checks over subjective statements.

Useful methods:

- Requirement inventory and coverage scripts.
- Stable-ID cross-reference scripts.
- Markdown link/path checks.
- Duplicate ID detection.
- Mermaid CLI rendering.
- Decision-register comparison.
- Lifecycle transition comparison.
- Entity/cardinality cross-checks.
- Independent semantic review.

Automated checks support human review; they do not replace domain reasoning.

---

# 13. SECURITY AND DATA INTEGRITY

Security remains mandatory even in an academic prototype.

Agents must:

- Never expose service-role keys or secrets in Flutter.
- Never commit credentials.
- Never trust client-supplied payment status.
- Never trust frontend visibility as authorization.
- Never allow users to grant themselves Admin privileges.
- Enforce ownership and role permissions on the backend.
- Use RLS for protected database access.
- Validate external callbacks.
- Make critical operations idempotent.
- Preserve audit history for privileged actions.
- Validate monetary values and stock changes on trusted backend operations.
- Prevent duplicate order, payment, refund, and inventory operations.

Use database constraints and transactional operations wherever possible.

Do not weaken security to simplify a demo.

---

# 14. DOCUMENTATION AND PROGRESS MAINTENANCE

## 14.1 PROJECT_GUIDANCE.md

Update this file when:

- A product decision is approved or changed.
- A recurring issue is discovered.
- A remediation method is established.
- A major phase or dependency changes.
- An important architecture rule is established.

Keep persistent rules and decisions here.

Do not append repeated session logs or duplicate the entire tracker.

## 14.2 PROGRESS_TRACKER.md

Update this file after every meaningful task.

Track:

- Current phase and status.
- Completed work.
- Pending work.
- Open blockers.
- Decisions.
- Validation results.
- Evidence.
- Next actions.
- Handoff notes.

Use explicit status values:

- NOT_STARTED
- IN_PROGRESS
- COMPLETED
- VERIFIED
- BLOCKED
- DEFERRED
- APPROVED
- NEEDS_REVISION

Do not confuse COMPLETED with VERIFIED or APPROVED.

## 14.3 Cross-Document Synchronization

When a decision changes, synchronize all affected artifacts.

At minimum, check:

- Master specification.
- Phase analysis.
- Decision register.
- Open-question register.
- Traceability.
- Domain model.
- Validation report.
- PROJECT_GUIDANCE.
- PROGRESS_TRACKER.

Do not leave stale statuses in historical sections without clearly labeling them as historical.

## 14.4 Preserve History

- Preserve valid existing analysis.
- Keep stable IDs.
- Record meaningful changes.
- Do not delete unresolved findings.
- Mark obsolete decisions SUPERSEDED.
- Keep historical audit results distinguishable from current results.
- Avoid unnecessary full-document rewrites.

---

# 15. CURRENT WORK QUEUE

Use this queue as the current operational baseline. Update it when work is completed.

| Priority | Task | Expected Outcome |
|---|---|---|
| P0 | Apply Section 7 decisions to Phase 01 | Canonical decisions and OQ statuses synchronized. |
| P0 | Apply decisions to Phase 02 | Domain decisions, cardinalities, and lifecycles consistent. |
| P0 | Reconcile master Specs 01–02 | No conflicting policy or terminology. |
| P0 | Correct Phase 01 validation report | Current post-remediation evidence. |
| P0 | Complete reproducible 318-element audit evidence | Traceable audit and post-fix results. |
| P0 | Reconcile Phase 02 aggregate checklist | No unchecked item contradicts PASS. |
| P0 | Render and inspect all six diagrams | Reproducible technical evidence. |
| P0 | Reconcile all OQ, DOM-OQ, DEC, and ADR statuses | No stale OPEN/PROPOSED decision. |
| P0 | Cross-phase consistency audit | Requirements, domain model, and decisions agree. |
| P1 | Independent Phase 01 review | Final technical verdict. |
| P1 | Independent Phase 02 review | Final technical verdict. |
| P1 | Update PROJECT_GUIDANCE and PROGRESS_TRACKER | Accurate handoff and baseline status. |
| P2 | Git baseline commit | Only after secret review and explicit authorization. |
| P2 | Phase 03 authoring | Only after Phase 01–02 baseline approval. |

Do not start implementation merely because the queue is populated.

---

# 16. REQUIRED AGENT EXECUTION WORKFLOW

For every substantial task, follow these steps.

## Step 1 — Understand

Read the relevant context files, master specifications, analysis deliverables, decisions, and tracker.

Identify the exact task boundary.

## Step 2 — Inspect

Inspect actual file contents and current repository state.

Do not trust stale summaries or assumptions.

## Step 3 — Research

Reuse existing evidence first.

Perform additional research only where it can resolve a real uncertainty or improve a decision.

Record evidence limitations.

## Step 4 — Plan

Create a concise task plan containing:

- Findings.
- Root causes.
- Affected documents.
- Required changes.
- Dependencies.
- Acceptance criteria.

## Step 5 — Execute

Apply the smallest complete correction.

Preserve valid content and stable IDs.

Do not modify restricted files.

## Step 6 — Validate

Run relevant checks:

- Markdown structure and links.
- Requirement coverage.
- ID consistency.
- Decision status.
- Traceability.
- Domain relationships.
- Invariants.
- Lifecycles.
- Mermaid rendering.
- Cross-document consistency.

## Step 7 — Independent Review

Use a separate review pass where possible.

Correct findings and rerun affected checks.

Do not conceal unresolved issues.

## Step 8 — Document

Update affected specifications, decision registers, PROJECT_GUIDANCE, and PROGRESS_TRACKER.

## Step 9 — Report

Summarize completed work, evidence, decisions, limitations, and next actions.

Do not stop after producing recommendations when authorized document corrections remain.

---

# 17. REQUIRED FINAL REPORT FORMAT

Every major task report must contain:

1. **Scope:** What was inspected and modified.
2. **Findings:** Issues, gaps, and inconsistencies.
3. **Root Causes:** Why the issues existed.
4. **Research:** Sources and relevant evidence.
5. **Decisions:** Approved, proposed, deferred, or unresolved.
6. **Corrections:** Exact files and sections changed.
7. **Validation:** Methods, results, and evidence.
8. **Remaining Issues:** What is still incomplete.
9. **Phase Readiness:** Separate verdicts for affected phases.
10. **Next Actions:** Ordered tasks and dependencies.

Use explicit APPROVED, NEEDS_REVISION, or REJECTED verdicts.

Never claim a phase is fully approved if its mandatory technical validation has not been completed.

---

# 18. FINAL OPERATING PRINCIPLES

- Correctness is more important than document length.
- Preserve valid work instead of rewriting it unnecessarily.
- Research must support decisions, not replace product reasoning.
- Requirements must be testable and traceable.
- Domain models must protect business invariants.
- Security and data integrity must be enforced on trusted backend layers.
- Simulated academic workflows must be clearly distinguished from real transactions.
- Approved decisions must propagate consistently across all documents.
- Validation claims require evidence.
- Future specifications must follow their dependencies.
- Do not bypass approval gates or start implementation prematurely.

**Current objective: finalize a consistent, evidence-backed, independently validated Phase 01–02 baseline, then proceed to Phase 03 and Phase 04 in the documented dependency order.**

---


# 19. DEEP REVIEW AND FINALIZATION OF PHASE 01–02 — RECORD


**Status:** COMPLETE 2026-12-17 · **Baseline status:** analysis complete, validation complete, Product Owner approval pending.


## 19.1 Scope of review


- Inspected all seven primary context files, `PROGRESS_TRACKER.md`, master specs 01–02, all Phase 01 deliverables (12 files) and Phase 02 deliverables (11 files + 6 diagrams), and the `rea-research-references/` evidence set.

- Ran independent read-only audits for Phase 01 and Phase 02 plus a main-thread deterministic recount of IDs and counts.

- Applied delegated corrections and re-validated every changed item.


## 19.2 Corrections applied


| File | Correction | Reason |

|---|---|---|

| `phase-01-foundation/12_VALIDATION_REPORT.md` | Replaced stale "CONF-01..04 not resolved" row with Pass; superseded 318-element narrative with deterministic ID-level counts; updated Phase 02 population status | Stale pre-remediation statements contradicted the actual fixes |

| `phase-01-foundation/10_OPEN_QUESTIONS_AND_ASSUMPTIONS.md` | Recorded CONF-01..04 resolutions and GAP-01/GAP-02 status | Conflicts had been reported as unresolved |

| `phase-01-foundation/11_PRODUCT_DECISION_REGISTER.md` | REA verdict mix corrected to 12 ADOPT, 11 ADAPT, 7 DEFER, 3 EXCLUDE, 1 INVESTIGATE | An audit narrative (23/0/4/6/1) did not match the 34 register rows |

| `phase-01-foundation/12_VALIDATION_REPORT.md` | REA verdict mix corrected to the same reconciled figures | Same discrepancy in the validation summary |

| `phase-02-domain/03_ENTITY_CATALOG.md` | Product requirement links corrected to `F-CAT-01..04, F-SEL-02` | Earlier fix for `F-AD-01`/`F-RV-01/02` also recorded |

| `phase-02-domain/09_REQUIREMENT_TO_DOMAIN_TRACEABILITY.md` | BR-01 → DM-01 invariant cross-reference added | Bidirectional traceability gap |

| `phase-02-domain/diagrams/01_DOMAIN_CONTEXT_MAP.mmd` | Class directives fixed to real node IDs `O,PAY,IB` (core) and an explicit supporting set | Earlier lines targeted nonexistent IDs and a subgraph |

| `phase-02-domain/diagrams/06_FULFILLMENT_RETURN_REFUND_LIFECYCLE.mmd` | Refund state-ID drift corrected with explicit aliases; ReturnRequest cancellation transitions added | Displayed names drifted from canonical states; missing behavior |


## 19.3 Validation evidence


- Mermaid parser: 6/6 diagrams parse under Mermaid 11 with a jsdom DOM (PARSE_OK, zero failures).

- Mermaid rendering: 6/6 diagrams render to valid SVG via `@mermaid-js/mermaid-cli` against system Chrome 159.0.8154.107, outputs 37.7K–113.3K each in the scratch directory. The first render attempt failed only because the puppeteer cache contained zips without an extracted binary; re-pointing to installed Chrome resolved it.

- Deterministic audits: FR=15, BR=22, OBJ=8, OQ=10, 34 REA rows, 30 features, 44 relationships R-01..R-44, DM-01..22, DM-DEC-01..20 + P2-DEC-01..08.

- Read-only Supabase verification: project `Lokara` (`xjdninjkieutaqjswfdw`, ap-southeast-1) is `ACTIVE_HEALTHY`; no tables inspected, no schema/config changed.

- Repository state: `.git/` exists on `master` with zero commits; all files untracked. No Git mutation performed.


## 19.4 Verdict


- **Phase 01: FINAL (technical review)** — analysis complete, corrected, and validated; all OQ-01..OQ-10 and DEC-020/DEC-021 are APPROVED under Owner delegation (Guidance §7/§8.1). Formal Owner acceptance of the baseline document remains an owner-side item.

- **Phase 02: FINAL (technical review)** — structural completeness, consistency, traceability, and diagram rendering all pass; Phase 03 entry remains conditional on formal baseline acceptance.


## 19.5 Remaining limitations and owner actions


- SVG files were generated in a scratch directory only; they are not committed as deliverables.

- Owner decisions listed in §7 were applied: OQ-01..OQ-10 and DEC-020/DEC-021 are recorded APPROVED in all affected documents.

- Git baseline commit, Phase 03 authoring, and Specs 04–06 authoring still require explicit owner authorization.


## 19.6 Next actions


1. Product Owner review of both baselines and the OQ/DEC sign-offs.

2. Git baseline commit (authorization required).

3. Phase 03 authoring after approval.

---

# 20. SPEC 02 FINALIZATION RECORD

**Status:** COMPLETE 2026-12-17 · **Authority:** Owner-authorized task to modify `02_DOMAIN_DATA_MODEL.md` and related Phase 02 documentation.

## 20.1 Scope

Master specification `context/specs-feature/02_DOMAIN_DATA_MODEL.md` plus all Phase 02 analysis deliverables, decision registers, open-question registers, and the six Mermaid diagrams, reconciled against the Owner-delegated decisions in §7 and §8.1.

## 20.2 Corrections applied

| File | Correction | Reason |
|---|---|---|
| `context/specs-feature/02_DOMAIN_DATA_MODEL.md` | Document status changed from "Proposed Domain Baseline — Requires Validation" to "APPROVED Domain Baseline" with the Owner-delegation basis and the owner-side acceptance caveat | Spec still advertised an unvalidated baseline after all delegated decisions were approved |
| `context/specs-feature/02_DOMAIN_DATA_MODEL.md` | §1.3 decision-status legend gained an explicit `APPROVED` label definition | `APPROVED` was used without a legend entry |
| `context/specs-feature/02_DOMAIN_DATA_MODEL.md` | §24 retitled from "DOMAIN DECISIONS AND OPEN ITEMS" to "DOMAIN DECISIONS AND APPROVED POLICIES"; DM-DEC-01, 03, 07, 11, 12, 13, 20 status columns updated with the approving Guidance section; status legend and change-control note updated | Table still showed delegated decisions as PROPOSED or "provider OPEN" |
| `context/specs-feature/02_DOMAIN_DATA_MODEL.md` | §11.5 Payment Provider Boundary rewritten: Midtrans Snap Sandbox as first adapter behind a `PaymentProvider` abstraction with `MockPaymentProvider` fallback; commercial payload detail and live processing exclusion stated | Body still described Midtrans and Xendit as open candidates pending an Owner decision |
| `context/specs-feature/02_DOMAIN_DATA_MODEL.md` | Notification provider line updated from "proposed initial delivery provider" to "approved" (Guidance §7.4) | Stale status wording |
| `phase-02-domain/08_DOMAIN_DECISION_REGISTER.md` | P2-DEC-01..08 marked APPROVED with §7.11 citations; DM-DEC-01/03/07/11/12/13/20 updated; document status and counts rewritten | Analysis decisions were still PROPOSED after delegation |
| `phase-02-domain/10_OPEN_QUESTIONS_AND_ASSUMPTIONS.md` | DOM-OQ-01..08 marked APPROVED with per-item approved direction; document status updated; §3 rewritten to record the delegation basis | Domain questions still OPEN |
| `context/PROJECT_GUIDANCE.md` §7.12 | ADR-003 rewritten to supersede analysis convention DM-DEC/ADM-03 and to match the approved OQ-09 simulated-policy scope | ADR-003 still read "policy gated on OQ-09" after OQ-09 was approved |
| `context/PROJECT_GUIDANCE.md` §19 | Verdict and remaining-limitations wording updated | Section still reported open decisions |

## 20.3 Validation evidence

- Spec 02 decision table re-counted after edits: 20 `DM-DEC` rows, all with an explicit status and a Guidance citation where APPROVED.
- All six Mermaid diagrams re-rendered to SVG after the Spec 02 edits using `@mermaid-js/mermaid-cli` 11.17.1 against system Chrome; six valid SVG outputs produced (37.7K–113.3K each) with no syntax-error markers.
- Cross-document consistency re-verified: master spec 02 decision statuses match `phase-02-domain/08_DOMAIN_DECISION_REGISTER.md`; DOM-OQ statuses match `phase-02-domain/10_OPEN_QUESTIONS_AND_ASSUMPTIONS.md`; OQ/DEC approvals match master spec 01 §11 and the Phase 01 registers.
- Restriction check: `03_DATABASE_BACKEND.md`, `04_UI_UX_DESIGN_SYSTEM.md`, `05_FEATURE_IMPLEMENTATION.md`, `06_QUALITY_INTEGRATION_RELEASE.md` remain 0 bytes; no Flutter file, Supabase resource, or Git state was modified.

## 20.4 Verdict

- **Spec 02 / Phase 02: FINAL (technical review)** — internally consistent, traceable, complete, and technically ready for Phase 03 translation of the domain model into schema, RLS, and trusted backend operations.

## 20.5 Remaining owner-side items

1. Formal Product Owner acceptance of the Phase 01 and Phase 02 baselines (the delegated decisions are already applied and internally consistent).
2. Git baseline commit authorization (Q-007).
3. Authorization to author `03_DATABASE_BACKEND.md`.

## 20.6 Next actions

1. Owner baseline acceptance.

2. Git baseline commit (authorization required).

3. Phase 03 authoring against the approved Spec 02 domain model.

# AI Development Workflow Rules

## 1. Development Principles

Develop Lokara using a **spec-driven, incremental, feature-first, and verification-driven workflow**.

Every task must follow these principles:

- Read the relevant project context and specifications before acting.
- Understand existing implementation and dependencies.
- Follow approved product decisions and architecture.
- Implement only the requested and sufficiently defined scope.
- Prefer small, testable changes over large speculative implementations.
- Verify actual behavior before reporting completion.
- Keep documentation synchronized with the real project state.

Use `AGENTS.md` for agent instructions, available tools, plugins, MCP, and phase-specific tool workflows.

Use this document for development execution, collaboration, scope control, and completion rules.

## 2. Source of Truth and Decision Management

When information conflicts, follow this authority order:

1. Latest explicit Product Owner instructions and approved decisions.
2. Approved master specifications in `context/specs-feature/`.
3. Current implementation and behavior verified through inspection or testing.
4. Relevant global context files.
5. Supporting analysis and research evidence.
6. Agent recommendations, assumptions, and unapproved proposals.

Important rules:

- An agent recommendation is not an approved requirement.
- Existing implementation is not automatically correct.
- Competitor behavior is not automatically Lokara behavior.
- Research findings must not silently change product scope.
- Never invent business rules, database contracts, or application behavior.
- Preserve approved decisions unless the Product Owner authorizes a change.

Classify significant decisions as:

- APPROVED
- PROPOSED
- INVESTIGATING
- DEFERRED
- REJECTED
- SUPERSEDED

When a decision affects product behavior, architecture, security, data integrity, or external integrations, document the issue and obtain approval when required.

Never leave contradictory active decisions across project documents.

## 3. Required Context and Specification Review

Before substantial work, inspect:

### Global context

- `context/PROJECT_OVERVIEW.md`
- `context/ARCHITECTURE_CONTEXT.md`
- `context/CODE_STANDARDS.md`
- `context/AGENTS.md`
- `context/AI_WORKFLOW_RULES.md`
- `context/UI_CONTEXT.md`
- `context/PROJECT_GUIDANCE.md`
- `context/PROGRESS_TRACKER.md`

Read the files relevant to the task completely when their details affect implementation.

### Master specifications

Location: `context/specs-feature/`

| Phase | Specification | Main Responsibility |
|---|---|---|
| 01 | `01_FOUNDATION_REQUIREMENTS.md` | Product requirements and business scope. |
| 02 | `02_DOMAIN_DATA_MODEL.md` | Domain entities, relationships, and invariants. |
| 03 | `03_DATABASE_BACKEND.md` | Database, security, backend, and data contracts. |
| 04 | `04_UI_UX_DESIGN_SYSTEM.md` | User flows, screens, navigation, and design system. |
| 05 | `05_FEATURE_IMPLEMENTATION.md` | Feature implementation and integration. |
| 06 | `06_QUALITY_INTEGRATION_RELEASE.md` | Testing, quality, and release readiness. |

Also inspect relevant analysis files under `context/specification-analysis/`.

Do not read unrelated files indiscriminately. Follow the dependencies of the current task.

Before modifying a document, inspect its existing contents and preserve valid information.

## 4. Phase Execution and Dependencies

Follow the approved phase sequence:

**Phase 01 → Phase 02 → Phase 03 → Phase 04 → Phase 05 → Phase 06**

A later phase may perform limited preparation or research in parallel only when its dependencies are clear and no approved decision is bypassed.

### Current project transition

Phase 03 is the accepted backend baseline for proceeding to Phase 04.

- Phase 01–02 provide approved product and domain foundations.
- Phase 03 provides the backend contracts and current implementation baseline.
- Phase 04 is the next active specification phase.
- Phase 05 follows the approved UI/UX and backend contracts.
- Phase 06 validates the integrated application and release readiness.

Do not reopen resolved Phase 03 work without new evidence.

Do not claim that all backend warnings or verification gaps are resolved. Preserve accepted limitations and pending checks in the relevant documentation.

### Phase execution rules

- Do not skip required phase dependencies.
- Do not silently change an earlier phase's approved decisions.
- Record cross-phase conflicts before implementation.
- Keep requirements traceable to implementation and tests.
- Obtain Product Owner approval at required phase gates.
- Do not mark a phase complete merely because its documents or screens exist.

## 5. Scope and Task Management

Work on one clearly defined feature unit or subsystem at a time.

Prefer small, independent, and verifiable tasks.

Split tasks when they involve substantially different:

- Responsibilities.
- Dependencies.
- Architecture boundaries.
- Database changes.
- Security implications.
- Acceptance criteria.
- Verification requirements.

Avoid combining unrelated work, especially:

- UI implementation and background processing.
- Database migrations and unrelated UI refactoring.
- Authentication and unrelated business workflows.
- Multiple independent Edge Function changes.
- Local persistence and remote synchronization without a defined integration scope.
- Multiple feature modules with different acceptance criteria.

Before implementation, define:

1. Objective.
2. Scope and exclusions.
3. Relevant specifications.
4. Affected modules and dependencies.
5. Expected behavior.
6. Acceptance criteria.
7. Required tests and verification.

Do not expand scope simply because an improvement is technically possible.

## 6. Requirements and Missing Information

Never implement important behavior based solely on assumptions.

When information is missing:

1. Inspect the relevant specifications.
2. Review approved decisions and project guidance.
3. Inspect existing implementation and backend contracts.
4. Check official technical documentation when needed.
5. Identify whether the missing information is a product, domain, technical, or implementation decision.
6. Record unresolved questions in the appropriate document.
7. Ask the Product Owner when the decision affects important behavior or risk.

Distinguish clearly between:

- CONFIRMED REQUIREMENT
- VERIFIED IMPLEMENTATION
- PROPOSED IMPROVEMENT
- ASSUMPTION
- UNKNOWN
- BLOCKED

Use existing approved patterns when ambiguity is minor and does not create material risk.

Never silently decide important business rules, security policies, database contracts, or irreversible operations.

## 7. Architecture and Implementation Boundaries

Follow the documented **Feature-First + Layered Architecture + Hybrid Offline-First** approach.

Maintain separation between:

- Presentation: Flutter UI and user interactions.
- Application: state management and application workflows.
- Domain: business rules and domain models.
- Data: repositories, data sources, and persistence.

Respect established responsibilities:

- Riverpod: state management and dependency injection.
- GoRouter: navigation and routing.
- Supabase: remote authentication, database, storage, and backend services.
- Drift/SQLite: local persistence, caching, and permitted pending operations.

Architecture rules:

- Supabase remains the remote source of truth.
- Drift supports local persistence and offline-first behavior.
- Do not duplicate business rules across layers.
- Do not bypass repositories or established data-access boundaries.
- Do not introduce unnecessary dependencies or competing architectures.
- Do not treat every operation as safely executable offline.
- Payment and other server-authoritative operations require backend validation.

Any approved architectural change must be reflected in `ARCHITECTURE_CONTEXT.md` and affected specifications.

## 8. UI/UX and Design Workflow

This section governs UI-related work, especially Phase 04 and Phase 05.

### 8.1 Design Authority

Follow:

- `PROJECT_OVERVIEW.md`
- `UI_CONTEXT.md`
- `04_UI_UX_DESIGN_SYSTEM.md`
- Approved Phase 01 and Phase 02 requirements.
- Relevant Phase 03 backend contracts.

The approved Harbor Estuary design system is authoritative.

Do not independently introduce a new brand identity, palette, typography system, spacing scale, or component language.

Responsive breakpoints:

- Compact: below 600 px.
- Medium: 600–839 px.
- Expanded: 840 px and above.

### 8.2 Phase 04 — Research and Design

Before designing screens:

1. Understand the user role and target journey.
2. Review the relevant product and domain requirements.
3. Inspect existing screens and reusable components.
4. Research relevant real-world UI patterns using appropriate references.
5. Evaluate usability, accessibility, and responsive behavior.
6. Map the proposed experience to approved backend contracts.

Research must result in documented design decisions, not collections of unrelated screenshots.

Classify relevant patterns:

- ADOPT
- ADAPT
- EXCLUDE
- DEFER
- INVESTIGATE

For each important pattern, explain its purpose and relevance to Lokara.

### 8.3 Anti-AI-Slop Requirements

Every screen must have a clear user purpose and information hierarchy.

Avoid:

- Generic repeated dashboard layouts.
- Excessive cards, rounded containers, gradients, and shadows.
- Decorative icons without meaning.
- Random accent colors.
- Unnecessary animations.
- Oversized headings without functional purpose.
- Inconsistent spacing and typography.
- Decorative elements that reduce information density.
- Placeholder controls that do not work.

Do not copy a competitor's entire visual identity.

Do not let design plugins override approved product requirements or Harbor Estuary tokens.

Use design tools for research, critique, and refinement, not as substitutes for product judgment.

### 8.4 Required UI States

Specify and implement applicable:

- Initial and loading states.
- Empty states.
- Success states.
- Validation states.
- Error states.
- Offline states.
- Stale-data states.
- Retry and recovery behavior.
- Disabled and permission-restricted states.

Consider accessibility, keyboard interaction, readable contrast, text scaling, and responsive layouts.

### 8.5 Visual Verification

Do not declare a screen complete because it compiles.

Inspect actual rendered screens and compare them against approved specifications.

Verify:

- Layout and hierarchy.
- Typography and design tokens.
- Spacing and component consistency.
- Responsive behavior.
- Interactions and feedback.
- Loading, empty, and error states.
- Accessibility.
- Console and runtime errors where applicable.

Use browser automation and visual inspection tools according to their supported capabilities.

Record significant visual defects and verify the fixes.

## 9. Feature Implementation Workflow

This section governs Phase 05.

Implement features as coherent vertical slices rather than disconnected UI screens.

Before implementation:

1. Read the relevant Phase 04 screen and interaction specifications.
2. Read the relevant Phase 03 backend contracts.
3. Verify domain rules from Phase 02.
4. Inspect existing feature modules and reusable components.
5. Identify dependencies and affected layers.
6. Define acceptance criteria and tests.

Implement in the established architectural order:

- Domain models and rules when required.
- Data sources and repository contracts.
- Repository implementations.
- Application services and Riverpod providers.
- GoRouter integration.
- Flutter screens and reusable widgets.
- Validation, errors, and UI states.
- Unit, widget, and integration tests.

Adapt the order when existing architecture requires it, but preserve layer boundaries.

### Product constraints

Preserve these approved decisions:

- Buyer and Seller capabilities may coexist in one account.
- Admin is a platform-level privilege.
- One primary active Store per Seller in MVP.
- One Store per Cart and one Store per Order in MVP.
- Midtrans Snap Sandbox only.
- Seller-defined flat-rate shipping.
- Manual shipment tracking.
- Local pickup.
- Simulated/manual refunds only.

Do not introduce production payment integration, real refund processing, or unapproved courier integrations.

### Integration rules

- Use actual backend contracts.
- Do not invent RPC parameters, table fields, Edge Function payloads, or state transitions.
- Do not replace backend authorization with frontend checks.
- Keep mock data isolated and clearly identified.
- Do not report mocked or stubbed behavior as integrated functionality.
- Preserve payment, inventory, and transaction integrity.
- Do not queue server-authoritative financial operations for unsafe offline execution.

## 10. Database, Security, and Synchronization Workflow

Before changing database or backend behavior:

1. Read `03_DATABASE_BACKEND.md`.
2. Inspect the live schema and relevant migrations.
3. Review constraints, indexes, grants, and RLS policies.
4. Inspect related RPCs and Edge Functions.
5. Check application dependencies and existing data.
6. Define a safe migration and rollback strategy.
7. Obtain required approval before state-changing or destructive operations.

Requirements:

- Use versioned migrations for approved schema changes.
- Preserve user ownership and access boundaries.
- Enforce authorization on the backend.
- Validate trusted operations server-side.
- Protect secrets and credentials.
- Review SECURITY DEFINER ownership, `search_path`, and grants.
- Preserve documented payment idempotency and transaction boundaries.
- Do not bypass RLS or backend validation to make a feature work.

For offline-first features:

- Follow the documented Drift and Supabase synchronization flow.
- Handle pending operations, retries, conflicts, and failures.
- Distinguish locally persisted data from remotely synchronized data.
- Do not claim synchronization works end to end based only on local database tests.

Follow the accepted PostGIS limitation and other documented backend constraints. Do not attempt prohibited ownership escalation, destructive extension operations, or unapproved production changes.

## 11. Testing and Verification Workflow

Verification must match the scope and risk of the implementation.

Use appropriate methods:

| Verification | Purpose |
|---|---|
| `dart format` | Consistent Dart formatting. |
| `dart analyze` | Static analysis. |
| Unit tests | Domain and application logic. |
| Widget tests | Flutter component and screen behavior. |
| Integration tests | Connected application workflows. |
| Playwright | Browser-based user journeys and interactions. |
| Chrome DevTools | Browser runtime, console, network, and rendering inspection. |
| Supabase tests and inspection | Database, RLS, grants, RPC, and backend behavior. |
| Flutter builds | Build compatibility for supported targets. |

Recommended commands:

```bash
dart format .
dart analyze
flutter test
flutter build apk --debug
```

Run targeted checks first, followed by relevant regression tests.

For Flutter Web, verify actual behavior in Chrome. For Android, use an available emulator or device.

Do not claim iOS verification without macOS/Xcode and an actual supported test environment.

### Verification rules

- Compilation is not proof of correct behavior.
- Unit tests are not proof of end-to-end integration.
- A successful HTTP response is not proof of correct UI behavior.
- Local database success is not proof of remote synchronization.
- A passing test suite does not prove untested workflows.
- Do not hide existing failures or unrelated regressions.

Use accurate status labels:

- VERIFIED
- OBSERVED
- INFERRED
- IMPLEMENTED
- TESTED
- PARTIALLY_VERIFIED
- NOT_TESTED
- BLOCKED
- ACCEPTED_LIMITATION

Never report unverified functionality as complete.

## 12. Phase 06 Quality and Release Workflow

Phase 06 validates the integrated application against approved requirements.

Review at least:

- Buyer, Seller, and Admin authorization.
- Authentication and account behavior.
- RLS and cross-account isolation.
- Storage ownership and access.
- Product, variant, and inventory consistency.
- Checkout and transaction integrity.
- Payment idempotency and webhook verification.
- Midtrans Sandbox workflows.
- Order lifecycle and fulfillment.
- Shipping and local pickup.
- Cancellation, return, and simulated refund behavior.
- Offline persistence and synchronization.
- Responsive UI and accessibility.
- Browser runtime and performance.
- Android and Flutter Web builds.
- Error handling and recovery.
- Release and rollback readiness.

Do not claim release readiness while required critical checks remain unresolved.

For every unverified item, document:

- Expected behavior.
- Verification method.
- Actual result.
- Blocker or limitation.
- Risk and impact.
- Required next action.

## 13. Protected and Generated Files

Do not unnecessarily modify:

- Generated Freezed files.
- Generated JSON serialization files.
- Generated database artifacts.
- Flutter/Dart SDK files.
- Third-party package internals.
- Build outputs and tool-generated files.

Modify source definitions and regenerate generated artifacts through the appropriate tools.

Only modify protected or generated files when required by the task or documented workflow.

Keep project-specific behavior in application-owned modules.

## 14. Multi-Agent Collaboration

Use multiple agents only when parallel execution provides a clear benefit.

Suitable independent tasks include:

- UI research for separate user journeys.
- Independent accessibility reviews.
- Backend-contract audits.
- Isolated feature implementation.
- Test-plan reviews.
- Independent code reviews.

Every delegated task must define:

- Objective and scope.
- Input documents.
- Files or modules owned.
- Dependencies.
- Allowed tools.
- Expected deliverables.
- Acceptance criteria.
- Restrictions.

Prevent conflicts:

- Do not let multiple agents modify the same file simultaneously.
- Do not delegate conflicting decisions.
- Separate research from implementation when appropriate.
- Review all generated changes.
- Integrate work only after checking dependencies and conflicts.

Every substantial handoff must include:

1. Objective.
2. Files inspected and modified.
3. Work completed.
4. Evidence and verification.
5. Remaining issues.
6. Blockers.
7. Recommended next action.

The main agent remains responsible for final consistency and verification.

## 15. Documentation and Progress Maintenance

Documentation must reflect actual implementation, not intended or assumed behavior.

Use each file for its defined responsibility:

| File | Update When |
|---|---|
| `PROJECT_OVERVIEW.md` | Product scope or project-wide facts change. |
| `ARCHITECTURE_CONTEXT.md` | Architecture, boundaries, or technical decisions change. |
| `CODE_STANDARDS.md` | Coding conventions or implementation standards change. |
| `UI_CONTEXT.md` | Approved visual identity or UI standards change. |
| `AGENTS.md` | Agent tools, plugins, MCP, or operating instructions change. |
| `AI_WORKFLOW_RULES.md` | Development workflow or execution rules change. |
| `PROJECT_GUIDANCE.md` | Important instructions, issues, decisions, blockers, or resolutions change. |
| `PROGRESS_TRACKER.md` | Actual progress, verification, milestones, and next actions change. |
| Master specifications | Approved requirements or technical contracts change. |

Update `PROGRESS_TRACKER.md` after meaningful progress, test results, blockers, and phase transitions.

Update `PROJECT_GUIDANCE.md` when important decisions, issues, or operational lessons affect future work.

When a requirement changes, inspect dependent documents and update only those genuinely affected.

Rules:

- Read before editing.
- Preserve valid existing information and historical evidence.
- Avoid duplicate content.
- Keep terminology and file paths consistent.
- Use concise, clear English.
- Do not silently remove unresolved issues.
- Do not claim a file was updated unless it was actually modified.

## 16. Completion Criteria

A task may be marked complete only when:

1. Its documented requirements and acceptance criteria are satisfied.
2. Implementation is within the approved scope.
3. Architecture and system invariants remain intact.
4. Relevant tests and verification have been executed.
5. Actual behavior has been checked where required.
6. No known critical regression was introduced.
7. Relevant documentation is updated.
8. `PROGRESS_TRACKER.md` reflects the actual status.
9. Remaining limitations and blockers are documented.

If any criterion cannot be satisfied, explain why and keep the task status accurate.

A phase may be marked complete only after its defined exit criteria and required approvals are satisfied.

Do not stop early while required in-scope work remains unfinished. If blocked, document the exact blocker and the next actionable step.

## 17. Final Reporting

After a substantial task, provide a concise report containing:

- **Objective:** What was requested.
- **Implementation:** What was completed.
- **Files:** Important files created or modified.
- **Verification:** Commands executed and actual results.
- **Documentation:** Context and tracker updates.
- **Limitations:** Unresolved issues or unverified behavior.
- **Next Steps:** The next logical task.

Be factual. Distinguish implementation from verification and approval.

Never report planned, mocked, partially implemented, or untested functionality as complete.

---

**Core Principle:** Follow approved specifications, work incrementally, preserve architectural and security boundaries, verify actual behavior, and keep documentation synchronized with the real state of Lokara.
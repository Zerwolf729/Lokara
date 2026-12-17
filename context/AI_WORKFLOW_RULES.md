# AI Development Workflow Rules

## 1. Development Approach

Develop Lokara incrementally using a **spec-driven, feature-first, and verification-driven workflow**.

The context files define the project's requirements, architecture, coding standards, UI direction, and implementation progress. Always treat them as the primary source of truth.

Before starting any implementation:
- Read the relevant context files.
- Understand the existing implementation and its dependencies.
- Identify the feature scope, affected modules, and acceptance criteria.
- Follow established project patterns instead of introducing unnecessary alternatives.
- Do not invent requirements, business rules, or application behavior.

Implementation must remain consistent with the current project architecture and documented decisions.

## 2. Scope Management

Work on one clearly defined feature unit or subsystem at a time.

Prefer small, independent, and verifiable changes over large speculative implementations.

Do not combine unrelated responsibilities in one task, especially:
- UI implementation and background processing.
- Database schema changes and unrelated UI refactoring.
- Authentication and unrelated business workflows.
- Multiple independent API or Edge Function changes.
- Local persistence and remote synchronization changes without a defined integration scope.
- Multiple feature modules with different acceptance criteria.

Split tasks whenever their responsibilities, dependencies, or verification requirements are substantially different.

A task is too broad if its complete behavior cannot be reasonably implemented and verified within a clearly defined scope.

## 3. Requirements and Missing Information

Never assume missing product requirements or implement behavior based solely on personal interpretation.

When requirements are unclear:
1. Review the relevant context files and existing implementation.
2. Check whether an established project pattern or documented decision resolves the ambiguity.
3. If the requirement remains unclear, document it as an open question in `PROGRESS_TRACKER.md`.
4. Update the relevant specification or context file when a product or technical decision is confirmed.
5. Continue only when the affected implementation scope is sufficiently clear.

Do not silently make significant architectural, database, security, or business-rule decisions.

Distinguish between:
- Confirmed requirements.
- Existing implementation behavior.
- Proposed improvements.
- Unresolved decisions.

## 4. Architecture and Technical Boundaries

Follow the documented Feature-First + Layered Architecture and existing project conventions.

Maintain clear separation between:
- Presentation layer: Flutter UI and user interactions.
- Application layer: state management and application workflows.
- Domain layer: business rules and domain models.
- Data layer: repositories, data sources, and persistence.

Respect the established responsibilities of:
- Riverpod for state management and dependency injection.
- GoRouter for navigation and route management.
- Supabase for remote authentication, database, storage, and backend services.
- Drift/SQLite for local persistence and offline-first functionality.

Maintain the documented source-of-truth, caching, and synchronization rules.

Do not introduce unnecessary dependencies, duplicate business logic, bypass established layers, or create alternative architectural patterns without documented justification.

Any architectural change must be reflected in `ARCHITECTURE_CONTEXT.md` and the relevant technical documentation.

## 5. Protected and Generated Components

Do not unnecessarily modify generated files, third-party package internals, or foundational components.

This includes:
- Generated Freezed and JSON Serializable files.
- Generated database and migration artifacts.
- Flutter and Dart SDK files.
- Third-party package source code.
- Build outputs and tool-generated files.

Modify source definitions and regenerate generated artifacts using the appropriate tools.

Only modify protected or generated components when explicitly required by the task or when the documented workflow requires regeneration.

Keep project-specific behavior in application-owned modules rather than modifying third-party internals.

## 6. Implementation and Code Quality

Every implementation must follow `CODE_STANDARDS.md` and the established patterns in the codebase.

Requirements:
- Write readable, maintainable, and strongly typed Dart code.
- Use clear naming and appropriate separation of responsibilities.
- Reuse existing components, utilities, and services when appropriate.
- Avoid unnecessary duplication, oversized classes, and tightly coupled modules.
- Handle loading, empty, success, and error states where applicable.
- Validate user input and handle failures explicitly.
- Apply appropriate authentication, authorization, and data-access protections.
- Avoid exposing secrets, credentials, or sensitive information.
- Maintain responsive layouts and consistent UI behavior across supported screen sizes.

Do not perform unrelated refactoring or visual changes while implementing a feature unless explicitly required.

## 7. Database, Security, and Synchronization

Database and backend changes must follow the documented architecture and security requirements.

Before changing database structures:
- Review the existing schema, relationships, constraints, indexes, and RLS policies.
- Check compatibility with existing application code and stored data.
- Use versioned migrations for schema changes.
- Avoid destructive operations without explicit justification and a safe migration strategy.

For Supabase:
- Enforce authorization through backend policies and appropriate server-side validation.
- Never rely solely on frontend role checks for security.
- Preserve user ownership and access boundaries.
- Keep Edge Functions and database operations consistent with documented contracts.

For offline-first features:
- Respect the documented local persistence and remote synchronization flow.
- Handle pending operations, retries, conflicts, and synchronization failures according to defined requirements.
- Do not claim synchronization is complete merely because local database operations succeed.

## 8. Testing and Verification

Verify each implementation within its defined scope before marking it complete.

Use the appropriate verification methods:
- `dart format` for formatting.
- `dart analyze` for static analysis.
- Relevant unit and widget tests.
- Integration tests for connected workflows.
- Flutter build verification for supported targets.
- Database, RLS, and backend tests when applicable.
- Runtime verification for critical user-facing workflows.

Do not treat successful compilation as proof that a feature works correctly.

Do not claim that authentication, payment, synchronization, storage, or external integrations work end to end without corresponding verification evidence.

Clearly distinguish:
- Implemented.
- Tested successfully.
- Partially verified.
- Blocked.
- Not tested.

Do not hide existing failures or unrelated test regressions.

## 9. Context and Documentation Maintenance

Keep the context files synchronized with actual implementation changes.

Update the relevant files when a task changes:

| Context file | Responsibility |
|---|---|
| `PROJECT_OVERVIEW.md` | Product scope, objectives, and project-wide information. |
| `ARCHITECTURE_CONTEXT.md` | Architecture, system boundaries, technical decisions, and invariants. |
| `CODE_STANDARDS.md` | Coding conventions, implementation patterns, and quality requirements. |
| `UI_CONTEXT.md` | Design system, UI patterns, navigation, and responsive behavior. |
| `PROGRESS_TRACKER.md` | Current progress, completed work, blockers, and open questions. |
| `AI_WORKFLOW_RULES.md` | Development workflow and rules for AI coding agents. |

Documentation must describe the actual implementation, not planned or assumed functionality.

Avoid duplicating detailed requirements across multiple files. Keep each context file focused on its defined responsibility.

## 10. Progress Tracking and Handoffs

Update `PROGRESS_TRACKER.md` whenever meaningful implementation progress occurs.

Record:
- Completed implementation units.
- Files and modules changed.
- Tests and verification results.
- Known limitations and unresolved issues.
- Blockers and external dependencies.
- Next actionable tasks.

Use clear status descriptions and preserve existing progress history where applicable.

When handing off work to another agent or development session, provide enough information to continue safely without repeating completed work.

Never mark a task complete based only on code generation or file creation.

## 11. Completion Criteria

Before moving to the next implementation unit, confirm that:

1. The implementation satisfies its documented requirements and acceptance criteria.
2. The feature works within its defined scope.
3. Existing architecture and system invariants remain intact.
4. Relevant tests and verification steps have been executed.
5. No known critical regression was introduced.
6. Relevant context documentation is updated.
7. `PROGRESS_TRACKER.md` reflects the actual implementation status.
8. Remaining limitations or blockers are explicitly documented.

If any criterion cannot be satisfied, report the reason and keep the task status accurate.

## 12. Final Reporting

After completing a task, provide a concise implementation report containing:

- **Objective:** What was requested.
- **Implementation:** What was changed.
- **Files:** Important files created or modified.
- **Verification:** Commands executed and actual results.
- **Documentation:** Context files updated.
- **Limitations:** Remaining issues or unverified behavior.
- **Next Steps:** The next logical implementation unit.

Be factual and transparent. Never report unverified functionality as completed.

---

**Core Principle:** Follow the documented requirements, preserve architectural boundaries, implement incrementally, verify actual behavior, and keep project documentation synchronized with the real state of Lokara.
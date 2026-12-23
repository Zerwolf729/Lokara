# AGENTS.md — Lokara AI Agent Operating Guide

## 1. Purpose

This document defines the operating rules for AI coding agents working on Lokara.

It explains:

- Project context and documentation authority.
- Installed Claude Code plugins, skills, and MCP servers.
- Tool selection and practical usage by specification phase.
- Research, implementation, testing, and verification workflows.
- AI agent collaboration and documentation maintenance.
- Quality requirements for Phases 04–06.

This is an operational guide. It does not replace the detailed project specifications.

All agents must follow the approved project context, product decisions, and six master specifications.

---

## 2. Documentation Hierarchy

Before substantial work, read the relevant project documents.

### 2.1 Global Context Files

Location: `context/`

| File | Responsibility |
|---|---|
| `PROJECT_OVERVIEW.md` | Product identity, scope, roles, and core functionality. |
| `ARCHITECTURE_CONTEXT.md` | Application architecture and technical boundaries. |
| `CODE_STANDARDS.md` | Coding conventions and implementation quality. |
| `AGENTS.md` | Agent tools, plugins, MCP, and operating procedures. |
| `AI_WORKFLOW_RULES.md` | Development workflow, scope control, and completion rules. |
| `UI_CONTEXT.md` | Harbor Estuary visual identity, design tokens, and UI standards. |
| `PROJECT_GUIDANCE.md` | Approved decisions, issues, investigations, and execution guidance. |
| `PROGRESS_TRACKER.md` | Actual progress, verification evidence, blockers, and handoffs. |

### 2.2 Master Feature Specifications

Location: `context/specs-feature/`

| Phase | Specification | Responsibility |
|---|---|---|
| 01 | `01_FOUNDATION_REQUIREMENTS.md` | Product requirements and business rules. |
| 02 | `02_DOMAIN_DATA_MODEL.md` | Domain entities, relationships, invariants, and lifecycles. |
| 03 | `03_DATABASE_BACKEND.md` | Supabase, PostgreSQL, security, backend, and data contracts. |
| 04 | `04_UI_UX_DESIGN_SYSTEM.md` | UX research, user flows, screens, navigation, responsive layouts, and design system. |
| 05 | `05_FEATURE_IMPLEMENTATION.md` | Feature workflows and cross-layer implementation requirements. |
| 06 | `06_QUALITY_INTEGRATION_RELEASE.md` | Testing, integration, security, performance, and release readiness. |

### 2.3 Documentation Authority

Follow this order:

1. Explicit Product Owner decisions and instructions.
2. Approved Phase 01 requirements.
3. Approved Phase 02 domain model.
4. Phase 03 backend contracts.
5. Phase 04 UI/UX specification.
6. Phase 05 implementation specification.
7. Phase 06 quality and release specification.
8. Global context files according to their responsibilities.
9. Verified source code, database state, and external research.

`PROJECT_GUIDANCE.md` controls current decisions and execution priorities. `PROGRESS_TRACKER.md` records actual progress and evidence.

If documents conflict:

- Do not silently choose one.
- Identify the conflicting statements and affected files.
- Determine whether the conflict is a documentation issue or an implementation defect.
- Record it in `PROJECT_GUIDANCE.md`.
- Request Product Owner approval when a product or domain decision must change.
- Update all affected documents after approval.

Do not duplicate detailed specifications in this file.

---

## 3. Project Overview and Technical Baseline

Lokara is a local marketplace initially targeting Balikpapan, East Kalimantan, and Indonesia.

### 3.1 Technology Stack

- Flutter and Dart.
- Riverpod for state management.
- GoRouter for navigation.
- Supabase Auth.
- PostgreSQL and Row Level Security.
- Supabase Edge Functions and Storage.
- Drift and SQLite for local persistence and offline-first behavior.
- Freezed and JSON Serializable.
- fl_chart, intl, and uuid.

### 3.2 Application Roles

- Buyer
- Seller
- Admin

Buyer and Seller capabilities may coexist in one account. Admin is a platform-level privilege and must never be self-assigned.

### 3.3 Architecture

Feature-First + Layered + Hybrid Offline-First.

- Supabase is the remote source of truth.
- Drift provides local persistence, caching, and permitted pending operations.
- Riverpod manages application state.
- GoRouter manages navigation.
- Repositories isolate data sources from presentation and domain logic.

Do not assume every operation must work offline. Financial and transaction-sensitive operations must follow the approved backend contracts.

### 3.4 Approved Product Constraints

- Midtrans Snap Sandbox only. Do not implement production payment mode.
- Seller-defined flat-rate shipping.
- Manual shipment tracking.
- Local pickup.
- Simulated/manual refund workflow; no real financial refund integration.
- Indonesian primary language and English secondary language.
- IDR currency.
- Admin experience is responsive Flutter Web/PWA and web-first.
- Do not add unapproved payment, courier, or third-party integrations.
- Do not blindly reproduce Shopee or Tokopedia.
- Backend authorization and RLS must enforce access; frontend visibility is not security.

---

## 4. Current Phase and Backend Readiness

### 4.1 Phase 03 Transition Baseline

Phase 03 is accepted as the backend implementation baseline for proceeding to Phase 04.

The current Supabase project was inspected on 2026-12-23:

| Property | Verified Value |
|---|---|
| Project | `Lokara` |
| Project Ref | `xjdninjkieutaqjswfdw` |
| Region | `ap-southeast-1` |
| Status | `ACTIVE_HEALTHY` |
| PostgreSQL | `17.12.0.009` |
| Midtrans webhook | Version 22, ACTIVE |
| Initiate payment | Version 20, ACTIVE |

Phase 03 acceptance evidence includes:

- Critical payment regex correction deployed.
- Payment and inventory atomicity correction deployed.
- Payment webhook fraud-status validation hardened.
- Application SECURITY DEFINER functions audited.
- Storage ownership and RLS controls implemented.
- Cross-account RLS, Storage, and Edge Function acceptance suite: 24/24 PASS.
- Phase 03 migrations and backend implementation recorded in the project tracker.

### 4.2 Accepted Limitations and Verification Gaps

Do not describe the Supabase project as having zero findings.

The latest live inspection still identifies:

- Platform-owned PostGIS `public.spatial_ref_sys` RLS finding.
- PostGIS `st_estimatedextent` SECURITY DEFINER warnings.
- Application SECURITY DEFINER RPC warnings that require interpretation against their intended grants and authorization checks.
- Leaked Password Protection disabled due to the accepted plan limitation.
- RLS initialization-plan and multiple-permissive-policy performance warnings.
- Full Midtrans Sandbox settlement E2E remains a separate verification requirement.

The PostGIS ownership limitation is accepted for the current project transition. Do not:

- Request a Supabase Support intervention unless the Product Owner changes this decision.
- Drop or recreate PostGIS.
- Drop `spatial_ref_sys`.
- Use `DROP EXTENSION CASCADE`.
- Attempt owner-only changes through unsupported ownership escalation.
- Break `stores.location` or its PostGIS dependencies.

Do not treat every Security Advisor warning as a confirmed exploitable vulnerability. Inspect ownership, function body, `search_path`, grants, RLS, and intended access before classifying it.

Phase 04 may proceed using the accepted backend baseline. Phase 05 must follow the actual Phase 03 contracts. Phase 06 must retain the remaining verification gaps in its test and release records.

Always recheck `PROGRESS_TRACKER.md` and live evidence before making new status claims.

---

## 5. Installed Claude Code Plugins

The following inventory was reported by the Product Owner using `claude plugin list` on 2026-12-23.

This is the latest known inventory. Verify the current session before relying on a specific skill, command, agent, or MCP capability.

### 5.1 Enabled User Plugins

| Plugin | Version | Main Responsibility |
|---|---|---|
| `andrej-karpathy-skills@karpathy-skills` | 1.0.0 | Engineering discipline and focused problem-solving. |
| `caveman@caveman` | 2.7.0 | Concise communication and compressed output. |
| `code-review@claude-plugins-official` | 1.0.1 | Structured code and change reviews. |
| `code-simplifier@claude-plugins-official` | 1.0.0 | Simplify code without changing intended behavior. |
| `context-mode@context-mode` | 2.1.10 | Context-efficient handling of large tool outputs. |
| `context7@claude-plugins-official` | `c9308d8f85c0` | Current technical and package documentation. |
| `dart-and-flutter@anthropic-plugin-directory` | `1.0.7-4525385100af` | Flutter/Dart skills and MCP integration. |
| `ecc@ecc` | 2.2.2 | Additional engineering agents, skills, and workflows. |
| `feature-dev@claude-plugins-official` | 1.0.1 | Structured feature development and architecture exploration. |
| `figma@claude-plugins-official` | 2.2.211 | Figma design inspection and design workflows. |
| `frontend-design@claude-plugins-official` | 1.1.1 | Visual direction and high-quality interface design. |
| `github@claude-plugins-official` | `c9308d8f85c0` | GitHub repository, issue, and pull request workflows. |
| `impeccable@impeccable` | 4.13.20 | Design critique, layout, typography, accessibility, and visual refinement. |
| `mobbin@anthropic-plugin-directory` | `1.5.0-29833bd81a9d` | Real-world mobile/web UI and user-flow research. |
| `playwright@claude-plugins-official` | `c9308d8f85c0` | Browser automation and end-to-end testing. |
| `security-guidance@claude-plugins-official` | 2.0.27 | Security-focused coding guidance. |
| `supabase@claude-plugins-official` | 0.1.16 | Supabase database and backend workflows. |
| `superpowers@superpowers` | 7.0.2 | Planning, brainstorming, TDD, debugging, and review. |
| `ui-ux-pro-max@ui-ux-pro-max-skill` | 2.13.0 | Design intelligence, UI patterns, palettes, typography, and accessibility. |
| `vlmkit@vlmkit` | `aaaa7ae960f9` | Visual UI inspection and frontend quality workflows. |

### 5.2 Disabled User Plugins

| Plugin | Version | Status | Rule |
|---|---|---|---|
| `rea@rea` | 7.0.0 | Disabled | Its plugin skills are not assumed available. A separate REA MCP connection is available. |
| `vercel@claude-plugins-official` | 0.56.0 | Disabled | Do not assume Vercel deployment tools are available. |

### 5.3 Built-in Plugins

Reported enabled:

- `cc-plugin-agents-md`
- `cc-plugin-diff`
- `cc-plugin-example-prompts`
- `cc-plugin-flag-gate`
- `cc-plugin-flag`
- `cc-plugin-plugin-authoring`
- `cc-plugin-privacy`
- `cc-plugin-promos`
- `cc-plugin-telemetry`
- `cc-plugin-terminal-progress`
- `cc-plugin-tips`
- `cc-plugin-title-mark`
- `cc-plugin-verbs`

Do not assume that an enabled built-in plugin automatically loads every instruction file. Check the active Claude Code instruction-file behavior and avoid duplicated or conflicting instructions.

### 5.4 Plugin Usage Principles

- A plugin may contain skills, commands, agents, hooks, and MCP configuration.
- A skill supplies task-specific instructions and procedures.
- A plugin being enabled does not prove its MCP server is connected.
- An MCP server being connected does not prove every plugin skill is available.
- Discover actual skill names and instructions before invoking them.
- Do not invent slash commands or tool names.
- Do not activate every plugin for every task.
- Do not install another plugin when an existing capability already satisfies the requirement.

---

## 6. Connected MCP Servers

The following inventory was reported by `claude mcp list` on 2026-12-23.

| MCP Server | Connection | Main Responsibility |
|---|---|---|
| `plugin:github:github` | Connected | GitHub repository and collaboration operations. |
| `plugin:ecc:chrome-devtools` | Connected | Chrome inspection, debugging, network analysis, and performance. |
| `plugin:context-mode:context-mode` | Connected | Context-efficient tool output and context management. |
| `plugin:context7:context7` | Connected | Technical documentation lookup. |
| `plugin:supabase:supabase` | Connected | Supabase project, database, migrations, functions, and logs. |
| `plugin:figma:figma` | Connected | Figma files, design context, and design inspection. |
| `plugin:dart-flutter:dart-mcp-server` | Connected | Flutter and Dart development assistance. |
| `plugin:mobbin:mobbin` | Connected | UI/UX research and reference discovery. |
| `plugin:playwright:playwright` | Connected | Browser automation and E2E testing. |
| `rea` | Connected | Reverse engineering and software analysis. |

Important distinctions:

1. `rea@rea` is disabled, but the separate `rea` MCP server is connected. Verify available MCP tools before using REA. Do not assume disabled plugin skills are available.
2. `vlmkit` and `impeccable` are enabled plugins, but no separate MCP connection for either appears in the reported MCP inventory. Use their installed skills or commands only after discovery.
3. Chrome DevTools and Playwright are separate browser tools. They can complement each other but should not perform duplicate work without a reason.
4. `dart-and-flutter` and `dart-mcp-server` are separate plugin and MCP capabilities.
5. `supabase` plugin and Supabase MCP provide different layers of functionality.
6. MCP availability is not permission to modify external systems.

---

## 7. Tool Discovery and Skill Usage

### 7.1 Verify Before Use

At the beginning of a new session or when a tool is unavailable:

```bash
claude plugin list
claude mcp list
```

Inside Claude Code, use `/plugin` and `/mcp` to inspect the available plugin and MCP interfaces.

Discover available skills, commands, and MCP tools using the relevant plugin instructions and current tool inventory.

Do not assume a skill is invoked through a slash command merely because its plugin is installed.

### 7.2 Skill Invocation

When a task matches a specialized skill:

1. Discover the exact skill name.
2. Read its complete instructions.
3. Follow mandatory prerequisites.
4. Check its supported tools and limitations.
5. Apply the skill only to the relevant task.
6. Verify its output independently.

For large or complex tasks, read the skill before planning implementation.

### 7.3 Mandatory Skill Prerequisites

- Supabase: read the installed Supabase skill before any Supabase task.
- Figma `use_figma`: read the mandatory `figma-use` skill before every `use_figma` call.
- Figma `create_new_file`: read `figma-create-new-file` before every new Design, FigJam, or Slides file creation.
- Figma `get_design_context`: read `figma-design-to-code` before calling the tool.
- Figma prototyping: load `figma-add-prototyping` when creating or editing prototype interactions.
- Figma FigJam, Slides, motion, shaders, diagrams, and specifications: load their corresponding mandatory skills before using the related tools.

Follow additional mandatory prerequisites declared by other installed plugins.

---

## 8. Plugin and MCP Selection by Phase

Use the smallest relevant set of tools. The following mappings define the recommended workflow, not a requirement to invoke every tool.

### PHASE 01 — FOUNDATION REQUIREMENTS

Specification: `01_FOUNDATION_REQUIREMENTS.md`

**Primary plugins**

- `superpowers`: structured brainstorming and requirement planning.
- `feature-dev`: explore product features and dependencies.
- `github`: inspect existing project requirements and history.
- `context7`: verify relevant technical constraints.

**Expected outputs**

- Product scope.
- User roles and capabilities.
- Business requirements.
- User journeys.
- Constraints and non-functional requirements.
- Acceptance criteria.
- Open questions and approved decisions.

Do not turn competitor observations or agent recommendations into approved product requirements without authorization.

### PHASE 02 — DOMAIN AND DATA MODEL

Specification: `02_DOMAIN_DATA_MODEL.md`

**Primary plugins**

- `superpowers`: domain modeling and structured analysis.
- `feature-dev`: trace feature and domain relationships.
- `ecc`: use relevant engineering or architecture skills.
- `context7`: verify technical concepts.

**Expected outputs**

- Entities and value objects.
- Relationships and cardinalities.
- Aggregate boundaries.
- Domain invariants.
- Lifecycle and state transitions.
- Data ownership and authorization implications.
- Domain acceptance criteria.

Do not invent database implementation details before the domain model is approved.

### PHASE 03 — DATABASE AND BACKEND

Specification: `03_DATABASE_BACKEND.md`

Phase 03 is the accepted backend baseline for the current transition to Phase 04.

**Primary plugins**

- `supabase`: database and backend operations.
- `security-guidance`: security review.
- `context7`: current Supabase and PostgreSQL documentation.
- `github`: migration and implementation history.
- `superpowers`: debugging and verification planning.

**Primary MCP**

- Supabase MCP for remote inspection and permitted operations.
- Context7 MCP for technical documentation.
- GitHub MCP for repository evidence.

**Required procedure**

1. Read the Supabase skill.
2. Inspect the actual project and environment.
3. Read the current backend specification.
4. Discover exact MCP tool names and argument schemas.
5. Separate read-only inspection from state-changing operations.
6. Review SQL, RLS, grants, functions, and transaction boundaries before applying changes.
7. Use migrations for approved schema changes.
8. Verify deployed behavior after changes.
9. Record findings and evidence.

**Security restrictions**

- Never expose `service_role` or secret keys in client code.
- Never trust user-editable metadata for authorization.
- Do not use SECURITY DEFINER to bypass a permission error.
- Review function ownership, `search_path`, grants, and authorization checks.
- Do not assume `TO authenticated` alone provides row-level ownership protection.
- Never perform destructive operations without the required approval.
- Preserve the accepted PostGIS platform limitation.

Do not reopen resolved Phase 03 issues without fresh evidence.

### PHASE 04 — UI/UX AND DESIGN SYSTEM

Specification: `04_UI_UX_DESIGN_SYSTEM.md`

This is the next active specification phase.

**Objective**

Produce a complete, coherent, responsive, accessible, and implementation-ready marketplace experience for Guest, Buyer, Seller, and Admin.

#### Recommended plugins and responsibilities

| Plugin | Responsibility | When to use |
|---|---|---|
| `mobbin` | Real-world UI and user-flow research. | Before defining important screens and user journeys. |
| `figma` | Inspect approved designs, components, variables, and layouts. | When a Figma reference or design file exists. |
| `frontend-design` | Establish visual direction and compose high-quality interfaces. | During design exploration and screen design. |
| `ui-ux-pro-max` | Design patterns, layout knowledge, typography, palettes, and accessibility guidance. | When evaluating design alternatives. |
| `impeccable` | Critique, audit, layout refinement, typography, and visual polish. | During design review and refinement. |
| `vlmkit` | Visual inspection and frontend quality workflows. | When inspecting rendered UI and supported visual checks. |
| `dart-and-flutter` | Flutter-specific implementation constraints and widget guidance. | When translating design requirements into Flutter. |
| `feature-dev` | Screen dependencies and feature relationships. | When mapping user journeys to features. |
| `context7` | Current Flutter and package documentation. | When verifying APIs or framework behavior. |

#### Recommended MCP

- Mobbin MCP: research real application screens and flows.
- Figma MCP: inspect approved frames, variables, and components.
- Dart/Flutter MCP: investigate Flutter-specific implementation.
- Context7 MCP: retrieve current framework and package documentation.
- Chrome DevTools MCP: inspect an existing Flutter Web rendering.
- Playwright MCP: test browser interactions and supported E2E flows.

#### Phase 04 workflow

**Step 1 — Understand**

- Read `PROJECT_OVERVIEW.md`.
- Read `UI_CONTEXT.md`.
- Read `04_UI_UX_DESIGN_SYSTEM.md`.
- Read approved Phase 01 and Phase 02 requirements.
- Read the relevant Phase 03 contracts.
- Inspect current Flutter screens and shared components.
- Read the latest `PROGRESS_TRACKER.md`.

**Step 2 — Research real products**

Use Mobbin to research relevant marketplace workflows.

Research separately:

- Buyer discovery and shopping.
- Product listing, filtering, and detail.
- Cart and checkout.
- Order history and fulfillment tracking.
- Seller onboarding and store management.
- Seller catalog and inventory.
- Seller order management.
- Admin operations and moderation.

For each important workflow:

1. Search by screen purpose and user journey.
2. Inspect more than one relevant reference.
3. Identify the information hierarchy and interaction pattern.
4. Compare usability and responsive behavior.
5. Record useful observations and evidence.
6. Classify each proposed pattern as ADOPT, ADAPT, EXCLUDE, DEFER, or INVESTIGATE.
7. Explain why it fits Lokara.

Do not copy a competitor's entire visual identity or assume a screenshot proves its backend behavior.

**Step 3 — Establish design direction**

Use `frontend-design` and `ui-ux-pro-max` to explore and evaluate design approaches.

Use Impeccable to critique and refine the selected direction.

The Product Owner's approved Harbor Estuary design system remains authoritative.

**Step 4 — Define the UI system**

Specify:

- Information architecture.
- Buyer, Seller, and Admin navigation.
- Route and navigation behavior.
- Screen inventory.
- User flows.
- Screen hierarchy and content structure.
- Reusable components and variants.
- Color and semantic tokens.
- Typography and text hierarchy.
- Spacing, radius, borders, and elevation.
- Responsive layout behavior.
- Forms and validation.
- Loading, empty, error, success, offline, and stale-data states.
- Accessibility and interaction requirements.
- UI acceptance criteria.

**Step 5 — Validate backend coordination**

Use Phase 03 as the backend contract authority.

Do not invent:

- Database fields.
- RPC parameters.
- Edge Function payloads.
- Payment states.
- Order states.
- Authorization rules.
- Storage access behavior.

If a UI requirement needs an unavailable backend contract:

1. Define the required UI behavior.
2. Mark the contract as UNKNOWN or NOT_VERIFIED.
3. Check Phase 03 and the live implementation.
4. Record the gap.
5. Use fixtures only when clearly isolated and temporary.
6. Do not present mock behavior as completed backend integration.

**Step 6 — Review and finalize**

- Inspect each screen and user journey.
- Run responsive checks.
- Review accessibility.
- Use Impeccable for design critique.
- Use supported VLMKit visual checks.
- Compare actual rendering against approved designs.
- Fix inconsistencies before finalizing the specification.

**Expected deliverables**

- Approved information architecture.
- Navigation and route definitions.
- Complete screen inventory.
- Buyer, Seller, and Admin user flows.
- Design tokens and component system.
- Screen-level specifications.
- Responsive behavior.
- Interaction and UI state requirements.
- Accessibility requirements.
- UI-to-backend contract mapping.
- Traceable acceptance criteria.
- Open questions and validation report.

Do not mark Phase 04 complete merely because screen mockups or design concepts exist. The specification must be reviewed and approved.

### PHASE 05 — FEATURE IMPLEMENTATION

Specification: `05_FEATURE_IMPLEMENTATION.md`

Start after the Phase 04 UI/UX baseline is sufficiently defined and approved.

**Objective**

Translate approved requirements, domain models, backend contracts, and UI specifications into working Flutter features.

#### Recommended plugins

| Plugin | Responsibility |
|---|---|
| `dart-and-flutter` | Flutter architecture, widgets, Dart implementation, and framework guidance. |
| `feature-dev` | Structured feature planning and implementation. |
| `superpowers` | Planning, TDD, debugging, and systematic implementation. |
| `ecc` | Relevant engineering skills and specialized agents. |
| `context7` | Current Flutter and package documentation. |
| `figma` | Inspect approved UI designs and implementation context. |
| `frontend-design` | UI composition guidance when building screens. |
| `impeccable` | Review implemented visual quality and consistency. |
| `code-review` | Review feature changes and regressions. |
| `code-simplifier` | Safely simplify completed implementation. |
| `security-guidance` | Review authentication, authorization, and sensitive flows. |
| `supabase` | Backend integration and database workflows. |

#### Recommended MCP

- Dart/Flutter MCP: inspect Flutter and Dart implementation details.
- Figma MCP: inspect approved design context.
- Context7 MCP: verify package APIs.
- Supabase MCP: inspect backend contracts and verify approved backend behavior.
- GitHub MCP: inspect code history and changes.
- Chrome DevTools MCP: debug Flutter Web.
- Playwright MCP: exercise browser-based user journeys.
- Context Mode MCP: manage large outputs when needed.

#### Implementation workflow

1. Read the relevant Phase 04 screen and interaction specifications.
2. Read the relevant Phase 03 backend contracts.
3. Inspect existing feature modules and shared components.
4. Confirm the domain invariants from Phase 02.
5. Define a vertical slice and acceptance criteria.
6. Plan the implementation and dependencies.
7. Implement the feature using Feature-First + Layered architecture.
8. Add or update tests.
9. Run static analysis and targeted tests.
10. Verify runtime behavior.
11. Review visual consistency and accessibility.
12. Inspect the final diff.
13. Update progress and issue documentation.

Implement one coherent vertical slice at a time. Do not generate many disconnected screens without working data and interactions.

#### Required feature constraints

- Buyer and Seller capabilities may coexist in one account.
- Admin remains a platform-level privilege.
- One primary active Store per Seller in MVP.
- One Store per Cart and one Store per Order in MVP.
- Midtrans Snap Sandbox only.
- Preserve trusted checkout and inventory reservation boundaries.
- Preserve payment idempotency and webhook verification.
- Seller-defined flat-rate shipping.
- Manual shipment tracking.
- Local pickup.
- Simulated/manual refunds only.
- Drift may cache data and queue permitted operations.
- Do not queue financial or transaction-sensitive operations for unsafe offline execution.

#### UI implementation rules

- Follow `UI_CONTEXT.md` and the approved Phase 04 design.
- Reuse shared components and design tokens.
- Use Flutter widgets and native Flutter interaction patterns.
- Do not replace Flutter architecture with React, Next.js, or HTML patterns.
- Implement all required UI states.
- Preserve responsive behavior across supported breakpoints.
- Do not add decorative effects without a clear UX reason.
- Do not remove required functionality to simplify a screen.

**Expected outputs**

- Working vertical slices.
- Reusable Flutter components.
- Repository and data-source integration.
- Riverpod providers and state management.
- GoRouter integration.
- Validation and error handling.
- Unit and widget tests.
- Integration and E2E coverage where feasible.
- Updated progress and issue records.

### PHASE 06 — QUALITY, INTEGRATION, AND RELEASE

Specification: `06_QUALITY_INTEGRATION_RELEASE.md`

**Objective**

Verify that the application works correctly across features, roles, devices, backend services, and supported platforms.

#### Recommended plugins

| Plugin | Responsibility |
|---|---|
| `playwright` | Browser E2E and interaction testing. |
| `vlmkit` | Visual inspection and supported frontend quality checks. |
| `impeccable` | UI critique, accessibility review, and visual refinement. |
| `dart-and-flutter` | Flutter test and implementation guidance. |
| `code-review` | Code correctness, regressions, and maintainability review. |
| `code-simplifier` | Safe cleanup after behavior is verified. |
| `security-guidance` | Security review. |
| `superpowers` | Systematic debugging and test-driven remediation. |
| `context7` | Current technical documentation. |
| `supabase` | Backend, RLS, database, and Edge Function verification. |
| `github` | Review changes and repository history. |

#### Recommended MCP

- Playwright MCP: automate browser journeys and UI interactions.
- Chrome DevTools MCP: inspect console, network, rendering, and performance.
- Dart/Flutter MCP: support Flutter testing and debugging.
- Supabase MCP: verify database, RLS, functions, and backend behavior.
- Context7 MCP: verify current technical guidance.
- GitHub MCP: inspect changes and regression context.
- Figma MCP: compare implementation against approved designs when relevant.

#### Required validation areas

1. Unit tests.
2. Widget tests.
3. Repository and service tests.
4. Integration tests.
5. Buyer, Seller, and Admin authorization.
6. RLS and cross-account isolation.
7. Storage ownership and access control.
8. Checkout and inventory transaction integrity.
9. Payment idempotency and webhook verification.
10. Midtrans Sandbox integration.
11. Shipping, pickup, cancellation, return, and simulated refund flows.
12. Offline persistence and synchronization.
13. Responsive UI.
14. Accessibility.
15. Visual regression and interaction checks.
16. Performance and reliability.
17. Android build.
18. Flutter Web runtime.
19. Release and rollback readiness.

#### Browser and visual verification

For Flutter Web:

- Use Chrome DevTools to investigate actual browser behavior.
- Use Playwright for repeatable interaction and E2E scenarios.
- Use VLMKit only for the visual checks its current implementation supports.
- Use screenshots to compare rendered screens with approved designs.
- Test compact, medium, and expanded layouts.
- Verify console errors, network failures, and state transitions.

Browser emulation does not prove native Android or iOS behavior.

#### Platform restrictions

- Chrome is the primary web verification environment.
- Android verification must use an available emulator or device.
- iOS verification is blocked without macOS/Xcode.
- Do not claim iOS verification when it was not performed.

#### Test evidence

Every result must be labeled accurately:

- VERIFIED
- OBSERVED
- INFERRED
- UNKNOWN
- NOT_TESTED
- BLOCKED
- ACCEPTED_LIMITATION

A successful build does not prove that a feature works.

A passing unit test does not prove the complete user journey works.

Do not claim full release readiness while required critical E2E, security, or platform checks remain unresolved.

---

## 9. UI Quality and Anti-AI-Slop Rules

These rules apply throughout Phases 04–06.

### 9.1 Design Authority

`UI_CONTEXT.md` and the approved `04_UI_UX_DESIGN_SYSTEM.md` are the visual source of truth.

The approved Harbor Estuary palette is:

| Token | Value |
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

Responsive breakpoints:

- Compact: below 600 px.
- Medium: 600–839 px.
- Expanded: 840 px and above.

Do not introduce a second brand palette, typography system, spacing scale, or component language without approval.

### 9.2 Plugin Responsibility Boundaries

- Mobbin provides real-world references, not final design decisions.
- Figma provides approved design context, not permission to redesign the product.
- Frontend Design supports visual direction and composition.
- UI UX Pro Max provides design knowledge and alternative patterns.
- Impeccable critiques and refines the design; it must not replace Lokara's brand identity.
- VLMKit supports visual checks; its output is not automatically proof of correctness.
- Emil or other motion skills may guide interaction principles when available, but are not required dependencies.
- Flutter implementation must use appropriate Flutter widgets and APIs.

Do not invoke multiple design skills to generate competing designs for the same screen without a specific comparison objective.

### 9.3 Avoid Generic AI UI

Do not automatically produce:

- Repeated card grids for unrelated content.
- Excessive rounded containers.
- Unnecessary gradients and shadows.
- Decorative icons without meaning.
- Random accent colors.
- Oversized headings without hierarchy.
- Repeated dashboard layouts for every role.
- Empty visual decoration that reduces information density.
- Animations that delay or distract from user tasks.
- Placeholder buttons that do not work.

Every design decision must support usability, information hierarchy, accessibility, or product identity.

### 9.4 Required Visual Review

For each important screen:

1. Compare the implementation with the approved screen specification.
2. Inspect the actual rendered result.
3. Check layout, spacing, typography, colors, and component consistency.
4. Check all relevant UI states.
5. Check responsive behavior.
6. Check interaction feedback.
7. Check accessibility.
8. Record issues and fix them.
9. Repeat the visual review after significant changes.

Do not declare a screen complete solely because it compiles.

---

## 10. Practical Plugin and MCP Workflows

### 10.1 Mobbin MCP — Research Real UI

Use Mobbin before designing important marketplace screens.

Procedure:

1. Define the exact user journey.
2. Discover available Mobbin tools and their schemas.
3. Search for relevant applications, screens, or flows.
4. Inspect multiple references.
5. Compare layout, navigation, content hierarchy, and interactions.
6. Record useful patterns and limitations.
7. Map them to Lokara requirements.
8. Classify recommendations as ADOPT, ADAPT, EXCLUDE, DEFER, or INVESTIGATE.

Useful research targets:

- Marketplace home.
- Product discovery and filtering.
- Product detail and variants.
- Cart and checkout.
- Buyer order history.
- Seller onboarding.
- Seller dashboard.
- Product and inventory management.
- Seller order fulfillment.
- Admin moderation.

Do not treat screenshots as evidence of backend behavior.

### 10.2 Figma MCP — Design Inspection and Handoff

Use Figma MCP when an approved design or existing design file is available.

Procedure:

1. Confirm the correct file, page, and frame.
2. Inspect the target screen and component hierarchy.
3. Retrieve design context and available variables.
4. Inspect variants and component properties.
5. Check spacing, typography, colors, and responsive constraints.
6. Map design elements to reusable Flutter components.
7. Implement the design without replacing the existing architecture.
8. Compare the rendered result with the approved design.

Important:

- Follow mandatory Figma skill prerequisites.
- Reuse approved components and variables.
- Do not invent Figma file IDs or frames.
- Do not modify shared design libraries without authorization.
- Do not assume a Figma component has a direct Flutter equivalent.

### 10.3 Frontend Design and UI UX Pro Max

Use these skills during design exploration and screen composition.

Procedure:

1. Read Lokara's UI specifications first.
2. Define the user, screen purpose, and primary action.
3. Use Mobbin references as supporting evidence.
4. Explore only a small number of design alternatives.
5. Evaluate hierarchy, usability, accessibility, and responsive behavior.
6. Preserve Harbor Estuary tokens.
7. Document the chosen direction.
8. Obtain approval where the design changes an established product decision.

Do not generate an unrelated design system for each feature.

### 10.4 Impeccable — Design Critique and Refinement

Use Impeccable to review an existing design or implementation.

Typical tasks:

- Critique a screen.
- Identify weak visual hierarchy.
- Review typography and layout.
- Audit accessibility and responsive behavior.
- Refine spacing and component consistency.
- Identify unnecessary visual decoration.
- Improve an existing design without changing its intended purpose.

Procedure:

1. Inspect the current screen.
2. Provide the relevant design specification.
3. Ask for concrete issues with evidence.
4. Separate usability defects from subjective preferences.
5. Prioritize high-impact corrections.
6. Apply only changes consistent with Lokara's design system.
7. Reinspect the rendered result.

Discover the installed plugin's actual skill names and command syntax before invoking it. Do not invent Impeccable slash commands.

### 10.5 VLMKit — Visual Inspection

Use VLMKit when the task requires visual inspection or supported frontend quality checks.

Procedure:

1. Discover its installed skills, commands, and supported capabilities.
2. Inspect the target page and rendered state.
3. Provide the relevant screen specification.
4. Run supported visual or frontend checks.
5. Review findings manually.
6. Fix verified defects.
7. Capture the final result.

Do not assume VLMKit supports every Flutter-specific visual or native-device test. Verify its actual capabilities first.

### 10.6 Playwright MCP — Browser Automation and E2E

Use Playwright for repeatable browser interactions.

Recommended scenarios:

- Navigation and route access.
- Login and authentication flows.
- Buyer product discovery.
- Search and filtering.
- Product detail and variant selection.
- Cart and checkout.
- Buyer order history.
- Seller product management.
- Seller order management.
- Form validation.
- Loading, empty, and error states.
- Responsive browser layouts.

Procedure:

1. Discover available Playwright MCP tools.
2. Start the correct Flutter Web environment.
3. Open the intended application.
4. Confirm the browser and page state.
5. Execute the user journey.
6. Assert visible outcomes and navigation.
7. Inspect failures and screenshots.
8. Repeat after the fix.

Use test accounts and controlled fixtures. Do not expose authentication tokens or secrets in logs, screenshots, or reports.

Playwright browser tests do not replace Flutter unit and widget tests.

### 10.7 Chrome DevTools MCP — Browser Debugging

Use Chrome DevTools to inspect actual browser behavior.

Recommended workflow:

1. Start Flutter Web.
2. Connect to the correct browser session.
3. Inspect the page and console.
4. Reproduce the issue.
5. Inspect network requests and responses.
6. Check HTTP status and response payloads.
7. Inspect rendering and responsive behavior.
8. Investigate performance when relevant.
9. Repeat after changes.

Example:

```bash
flutter run -d chrome --web-port 8080
```

Useful debugging distinctions:

- Request never sent vs request rejected.
- Backend response vs client-side parsing failure.
- Data returned vs data hidden by UI state.
- Loading state vs empty state.
- HTTP error vs rendering exception.

Do not expose session tokens or private user data.

### 10.8 Dart and Flutter MCP

Use Dart/Flutter MCP for framework-specific investigation and development assistance.

Recommended tasks:

- Flutter widget and layout guidance.
- Dart API and type investigation.
- Navigation and state-management questions.
- Widget and rendering behavior.
- Flutter-specific debugging.
- Relevant package and framework workflows.

Always verify generated or suggested code against the installed Flutter/Dart version and project architecture.

Use the actual Flutter CLI for deterministic validation:

```bash
dart format .
flutter analyze
flutter test
flutter build apk --debug
```

Run targeted tests first, then broader regression tests.

MCP assistance does not replace actual CLI execution.

### 10.9 Context7 MCP — Current Documentation

Use Context7 when technical APIs, packages, or framework behavior may have changed.

Procedure:

1. Identify the exact library or framework.
2. Resolve the library using available Context7 tools.
3. Retrieve documentation for the installed or intended version.
4. Verify the API and relevant examples.
5. Compare with the current project code.
6. Implement only compatible changes.

Prioritize official documentation.

Do not use outdated examples when the installed package version differs.

### 10.10 Supabase MCP — Backend Inspection and Operations

Read the installed Supabase skill before any Supabase task.

Use Supabase MCP for:

- Project inspection.
- Schema and table inspection.
- Migration history.
- RLS and grant investigation.
- Database functions and RPC contracts.
- Edge Function inspection.
- Storage configuration and policies.
- Logs and diagnostics.
- Security and performance findings.

Recommended procedure:

1. Verify the target project ref.
2. Verify project status.
3. Read the relevant backend specification.
4. Inspect the current live state.
5. Discover exact tool names and schemas.
6. Use read-only queries for investigation.
7. Prepare and review changes before execution.
8. Apply approved changes through the correct migration or deployment workflow.
9. Verify the result.
10. Update project documentation.

Important:

- Do not confuse SQL inspection with migration application.
- Use migrations for approved DDL changes.
- Do not use production-impacting operations without authorization.
- Never expose service-role or secret keys.
- Do not blindly fix every Advisor finding.
- Preserve the accepted PostGIS limitation.
- Do not claim Sandbox E2E is complete without actual E2E evidence.

### 10.11 GitHub MCP

Use GitHub MCP for repository and collaboration workflows.

Recommended activities:

- Inspect issues and pull requests.
- Review source changes.
- Check commit history.
- Review branches.
- Link implementation changes to documented requirements.
- Inspect review comments.

Use local Git CLI when it provides clearer evidence of the working tree and actual file changes.

Do not force-push shared branches or merge without authorization.

### 10.12 REA MCP and CLI

Use REA only for authorized reverse engineering and technical research.

Before using it:

1. Confirm the target and version.
2. Confirm analysis is authorized.
3. Discover available REA MCP tools.
4. Check environment health.
5. Identify available analysis providers.
6. Choose a workflow suited to the objective.
7. Preserve evidence and source references.
8. Separate static observations from runtime conclusions.

Useful CLI discovery:

```bash
rea --version
rea doctor --json
rea --help
```

The REA plugin is disabled in the latest plugin inventory, but its separate MCP server is connected. Do not assume plugin skills are available.

Do not register another REA MCP server when the existing connection provides the required tools.

### 10.13 Context Mode MCP

Use Context Mode for large tool outputs, research results, and context-heavy workflows.

Recommended practices:

- Retrieve only the relevant information.
- Summarize large results without losing important evidence.
- Preserve source references.
- Avoid repeating identical tool calls.
- Do not discard details required for implementation or verification.

Context compression must never remove security requirements, acceptance criteria, or important project decisions.

---

## 11. Research and Evidence Standards

Research must be relevant, reproducible, and traceable.

### 11.1 Evidence Classification

| Label | Meaning |
|---|---|
| VERIFIED | Confirmed through reliable and reproducible evidence. |
| OBSERVED | Directly observed but not independently verified. |
| INFERRED | Reasoned conclusion from available evidence. |
| UNKNOWN | Insufficient information. |
| NOT_TESTED | The behavior has not been tested. |
| BLOCKED | Verification or implementation cannot proceed due to a documented blocker. |
| ACCEPTED_LIMITATION | A known limitation explicitly accepted by the Product Owner. |

### 11.2 Source Priority

Prefer:

1. Official product and technical documentation.
2. Actual application and runtime observations.
3. Official source code and repositories.
4. Reliable technical research.
5. Community discussions as supporting evidence.

GitHub clones and unofficial implementations are architectural references, not proof of competitor internals.

### 11.3 Competitor Research

For Shopee and Tokopedia:

- Separate Buyer and Seller workflows.
- Distinguish actual application behavior from static resources.
- Do not assume an API string is an active endpoint.
- Record login, region, anti-bot, and emulator limitations.
- Compare patterns based on user needs, not popularity alone.
- Do not copy complete visual identities.

Every significant proposal must be classified:

- ADOPT
- ADAPT
- EXCLUDE
- DEFER
- INVESTIGATE

Include the rationale and evidence.

---

## 12. Product Owner Approval and Change Control

The Product Owner is the final authority for product requirements and decisions requiring approval.

Agents may:

- Research technical alternatives.
- Identify risks.
- Recommend improvements.
- Propose architecture, UI, and database solutions.
- Explain implementation trade-offs.

Agents must not:

- Convert recommendations into approved requirements without permission.
- Silently change business rules.
- Add unapproved integrations.
- Change Lokara's visual identity.
- Remove important scope requirements.
- Execute destructive database operations without authorization.
- Ignore explicit Product Owner instructions.

When clarification is required, record the issue and recommendation in `PROJECT_GUIDANCE.md`.

---

## 13. Implementation and Code Quality Rules

Follow `ARCHITECTURE_CONTEXT.md`, `CODE_STANDARDS.md`, and `AI_WORKFLOW_RULES.md`.

Core requirements:

- Feature-First + Layered architecture.
- Riverpod state management.
- GoRouter navigation.
- Supabase as remote source of truth.
- Drift for local persistence and permitted offline operations.
- Typed models and predictable error handling.
- Secure database access and RLS.
- Reusable responsive Flutter components.
- Maintainable and testable code.

Before implementation:

1. Confirm authorization and scope.
2. Read relevant specifications.
3. Inspect existing source code.
4. Verify backend and domain contracts.
5. Identify dependencies and regressions.
6. Define implementation and test plans.

After implementation:

1. Format code.
2. Run static analysis.
3. Run targeted tests.
4. Run relevant regression tests.
5. Verify runtime behavior.
6. Review security and error handling.
7. Inspect the final diff.
8. Update documentation and progress.

Do not modify unrelated files or generated code unnecessarily.

---

## 14. Multi-Agent Collaboration

Use multiple agents only when parallel work provides a clear benefit.

### 14.1 Suitable Parallel Work

Examples:

- Independent Mobbin research for separate user journeys.
- Independent accessibility review.
- Separate backend-contract audit and UI-reference research.
- Independent test-plan review.
- Separate analysis of isolated feature modules.

### 14.2 Task Assignment

Every delegated task must define:

- Objective.
- Scope.
- Input documents.
- Files or modules owned.
- Tools and skills allowed.
- Expected output.
- Acceptance criteria.
- Restrictions and dependencies.

### 14.3 Conflict Prevention

- Do not assign multiple agents to modify the same file simultaneously.
- Separate research from implementation.
- Do not allow agents to make unapproved product decisions.
- Review all generated code and documentation.
- Preserve source evidence and test results.
- Integrate changes only after reviewing dependencies and conflicts.

### 14.4 Agent Report Format

Every substantial agent report must include:

1. Objective.
2. Files inspected.
3. Work completed.
4. Evidence and references.
5. Tests and verification.
6. Findings and unresolved issues.
7. Files changed.
8. Recommended next action.

---

## 15. Progress and Issue Management

Read before substantial work:

- Relevant global context files.
- Relevant master specification.
- `PROGRESS_TRACKER.md`.
- Relevant `PROJECT_GUIDANCE.md` entries.
- Actual source code and repository state.

Update `PROGRESS_TRACKER.md` when:

- A phase changes.
- Work is completed.
- Tests or verification results change.
- A blocker is found or resolved.
- A meaningful implementation decision is made.

Update `PROJECT_GUIDANCE.md` when:

- A bug or major issue is discovered.
- A root cause is identified.
- A solution is proposed or approved.
- A technical limitation is accepted.
- A cross-document conflict is found.
- A Product Owner instruction affects future work.

Do not duplicate detailed issue investigations in the progress tracker.

Never report a task as complete without evidence.

---

## 16. Phase Completion and Acceptance Gates

A phase is complete only when:

- Its required deliverables exist.
- Requirements are traceable.
- Dependencies are satisfied.
- Acceptance criteria have been evaluated.
- Important assumptions are labeled.
- Conflicts and blockers are documented.
- Relevant validation has been performed.
- Required Product Owner approval is obtained.

### Phase 04 Exit Gate

- Complete navigation and information architecture.
- Complete screen inventory and user flows.
- Approved design tokens and component system.
- Responsive and accessibility requirements.
- Loading, empty, error, success, offline, and stale states.
- UI-to-backend contracts.
- Screen-level acceptance criteria.
- Visual review and consistency audit.
- Product Owner approval.

### Phase 05 Exit Gate

- Required vertical slices implemented.
- Backend contracts integrated correctly.
- Buyer, Seller, and Admin behavior verified.
- Required UI states implemented.
- Unit and widget tests passing.
- Relevant integration and E2E tests passing.
- Security and authorization preserved.
- No unresolved critical regression.
- Documentation and tracker updated.

### Phase 06 Exit Gate

- Required test matrix evaluated.
- Backend and cross-account security checks completed.
- Payment and transaction verification completed or explicitly blocked/accepted.
- Offline and synchronization behavior tested.
- Responsive and accessibility checks completed.
- Performance and reliability reviewed.
- Android and Flutter Web builds verified.
- Platform limitations documented.
- Release and rollback checklist evaluated.
- Final evidence and Product Owner approval recorded.

---

## 17. Official Tool and Documentation References

Verify current documentation before relying on version-sensitive behavior.

- Claude Code plugins: https://github.com/anthropics/claude-plugins-official
- Claude Code documentation: https://docs.anthropic.com/en/docs/claude-code/overview
- Flutter documentation: https://docs.flutter.dev/
- Dart and Flutter plugin: https://claude.com/marketplace/plugins/dart-and-flutter
- Supabase MCP: https://supabase.com/docs/guides/ai-tools/mcp
- Supabase security: https://supabase.com/docs/guides/security
- Context7: https://context7.com/docs
- Figma MCP: https://developers.figma.com/docs/figma-mcp-server/
- Mobbin MCP: https://github.com/mobbin/mobbin-mcp-server
- Chrome DevTools MCP: https://github.com/ChromeDevTools/chrome-devtools-mcp
- Playwright MCP: https://github.com/microsoft/playwright-mcp
- Impeccable: https://github.com/pbakaus/impeccable
- VLMKit: https://github.com/mizchi/vlmkit
- Superpowers: https://github.com/obra/superpowers

Plugin versions, MCP tools, and CLI syntax may change. Verify the installed environment instead of assuming this inventory is permanently current.

---

## 18. Final Agent Checklist

Before starting:

- [ ] Read relevant context and specification files.
- [ ] Check the current phase and progress tracker.
- [ ] Inspect relevant source code and backend contracts.
- [ ] Discover required skills and MCP tools.
- [ ] Confirm scope and approval requirements.
- [ ] Define acceptance criteria.

During work:

- [ ] Use only relevant plugins and tools.
- [ ] Follow approved architecture and design systems.
- [ ] Preserve business rules and security boundaries.
- [ ] Separate verified evidence from assumptions.
- [ ] Avoid duplicate or conflicting agent work.
- [ ] Record significant issues and decisions.

Before reporting completion:

- [ ] Run relevant formatting and static analysis.
- [ ] Run applicable tests.
- [ ] Verify runtime behavior where possible.
- [ ] Review UI and responsive behavior when applicable.
- [ ] Inspect security and error handling.
- [ ] Review modified files and diffs.
- [ ] Update `PROGRESS_TRACKER.md`.
- [ ] Update `PROJECT_GUIDANCE.md` when required.
- [ ] Report unresolved gaps honestly.

**Final principle:** Research before designing. Design before implementing. Follow approved contracts. Verify actual behavior. Preserve evidence. Never claim completion without proof.
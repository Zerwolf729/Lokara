# AGENTS.md — Lokara AI Agent Operating Guide

## 1. Purpose

This file defines the operating instructions for AI coding agents working on the Lokara repository.

It establishes:

- Project context and documentation hierarchy.
- AI agent responsibilities and working procedures.
- Available Claude Code plugins and MCP servers.
- Recommended tools for each specification phase.
- Research, analysis, documentation, and validation requirements.
- Collaboration rules between AI agents and the project owner.

This file is an operational guide, not a replacement for the project's detailed documentation.

AI agents must follow the project context files and the six master specifications under `context/specs-feature/`.

## 2. Project Context and Documentation Hierarchy

Before performing any substantial task, inspect the relevant project documentation.

### 2.1 Global Context Files

Location: `context/`

| File | Responsibility |
|---|---|
| `AI_WORKFLOW_RULES.md` | Development workflow, agent responsibilities, and completion rules. |
| `ARCHITECTURE_CONTEXT.md` | Application architecture, technical boundaries, and system design. |
| `CODE_STANDARDS.md` | Coding conventions, implementation standards, and quality requirements. |
| `PROJECT_OVERVIEW.md` | Product vision, scope, roles, and core functionality. |
| `PROGRESS_TRACKER.md` | Development progress, completed work, active tasks, and upcoming work. |
| `UI_CONTEXT.md` | Harbor Estuary brand identity, design tokens, responsive UI, and accessibility. |
| `PROJECT_GUIDANCE.md` | Bugs, blockers, investigations, proposed solutions, user instructions, and verified resolutions. |

### 2.2 Master Feature Specifications

Location: `context/specs-feature/`

| Phase | File | Primary Responsibility |
|---|---|---|
| 01 | `01_FOUNDATION_REQUIREMENTS.md` | Product foundation, requirements, scope, roles, and business rules. |
| 02 | `02_DOMAIN_DATA_MODEL.md` | Domain architecture, entities, relationships, data models, and domain logic. |
| 03 | `03_DATABASE_BACKEND.md` | Supabase, PostgreSQL, database schema, RLS, backend services, and API contracts. |
| 04 | `04_UI_UX_DESIGN_SYSTEM.md` | UX research, user flows, screen specifications, navigation, responsive layouts, and design system. |
| 05 | `05_FEATURE_IMPLEMENTATION.md` | Detailed feature workflows, implementation requirements, and cross-layer integration. |
| 06 | `06_QUALITY_INTEGRATION_RELEASE.md` | Testing, integration, security validation, performance, and release readiness. |

### 2.3 Documentation Authority

Use the following principles:

1. User-approved requirements and explicit user instructions take precedence.
2. Global context files define shared project rules and constraints.
3. Master specifications define validated product and implementation requirements.
4. REA research provides supporting evidence, not automatic product decisions.
5. Existing source code and database state provide implementation evidence.
6. AI-generated assumptions and recommendations are not approved requirements.

If documents conflict, do not silently choose one. Record the conflict in `PROJECT_GUIDANCE.md`, identify the affected specifications, and request clarification when necessary.

Do not duplicate entire specifications in this file.

## 3. Project Overview

Lokara is a local marketplace application initially targeting Balikpapan and East Kalimantan, Indonesia.

### Technology Stack

- Flutter and Dart.
- Riverpod for state management.
- GoRouter for navigation.
- Supabase Auth.
- PostgreSQL and Row Level Security.
- Supabase Edge Functions and Storage.
- Drift and SQLite for local persistence and offline-first capabilities.
- Freezed and JSON Serializable.
- fl_chart, intl, and uuid.

### Application Roles

- Buyer
- Seller
- Admin

Each role requires appropriate navigation, permissions, and backend authorization.

### Architecture

Feature-First + Layered + Hybrid Offline-First.

Supabase is the remote source of truth. Drift provides local persistence, caching, and pending operations.

Do not assume that every operation must work offline. Sensitive transactions and operations requiring server-side validation must follow approved backend rules.

### Product Constraints

- Do not blindly reproduce Shopee or Tokopedia.
- Use competitor research to identify useful patterns and evaluate their relevance to Lokara.
- Live streaming and live commerce are out of scope unless explicitly approved.
- Do not assume payment gateway or courier integrations are finalized.
- Do not invent delivery regions, fees, or service policies.
- Enforce authorization through backend security and RLS, not frontend visibility alone.

## 4. Installed Claude Code Plugins

The following inventory was reported by the project owner using `claude plugin list`.

Treat it as the known installed inventory, not a guarantee that every component is currently available in every session. Verify plugin availability before using a specific command, skill, or agent.

### 4.1 User-Installed Plugins

| Plugin | Version | Status | Primary Use |
|---|---|---|---|
| `andrej-karpathy-skills@karpathy-skills` | 1.0.0 | Enabled | Engineering discipline and focused problem-solving skills. |
| `caveman@caveman` | 2.7.0 | Enabled | Compressed communication and concise commit-related assistance. |
| `code-review@claude-plugins-official` | 1.0.1 | Enabled | Structured code and pull request reviews. |
| `code-simplifier@claude-plugins-official` | 1.0.0 | Enabled | Simplifying recently modified code without changing behavior. |
| `context-mode@context-mode` | 2.1.10 | Enabled | Context-efficient handling of large outputs and tool results. |
| `context7@claude-plugins-official` | 03ee161f621d | Enabled | Up-to-date library and framework documentation. |
| `dart-and-flutter@anthropic-plugin-directory` | 1.0.7-0ffe36981289 | Enabled | Flutter and Dart development skills and MCP integration. |
| `ecc@ecc` | 2.2.2 | Enabled | Additional engineering skills, agents, and development workflows. |
| `feature-dev@claude-plugins-official` | 1.0.1 | Enabled | Structured feature exploration, architecture, and development. |
| `figma@claude-plugins-official` | 2.2.211 | Enabled | Figma design context and design-to-code workflows. |
| `frontend-design@claude-plugins-official` | 1.1.1 | Enabled | High-quality frontend and interface design. |
| `github@claude-plugins-official` | 03ee161f621d | Enabled | GitHub repository, issue, and pull request workflows. |
| `mobbin@anthropic-plugin-directory` | 1.5.0-29833bd81a9d | Enabled | Mobile and web UI/UX references and design research. |
| `rea@rea` | 7.0.0 | Disabled | Reverse engineering and software analysis workflows. |
| `security-guidance@claude-plugins-official` | 2.0.27 | Enabled | Security warnings and security-focused code review. |
| `supabase@claude-plugins-official` | 0.1.16 | Enabled | Supabase database, backend, and project operations. |
| `superpowers@superpowers` | 7.0.2 | Enabled | Brainstorming, planning, systematic debugging, TDD, and code review workflows. |
| `ui-ux-pro-max@ui-ux-pro-max-skill` | 2.13.0 | Enabled | UI/UX design intelligence, styles, palettes, typography, and accessibility. |
| `vercel@claude-plugins-official` | 0.56.0 | Disabled | Vercel deployment and hosting integration. |

### 4.2 Built-in Claude Code Plugins

The following built-in plugins were also reported as enabled:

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

Important:

- `cc-plugin-agents-md` provides AGENTS.md instruction-file support according to its configuration.
- Verify the active instruction-file mode and session behavior.
- Do not assume that creating `AGENTS.md` guarantees that Claude Code has loaded it.
- If a project-level `CLAUDE.md` or another instruction file exists, inspect the instruction-file configuration and avoid accidental omission or duplication.
- Do not modify global Claude Code settings unless the user requests it.

## 5. Connected MCP Servers

The following connections were reported by `claude mcp list`.

| MCP Server | Connection | Primary Use |
|---|---|---|
| `plugin:github:github` | Connected | Repository and GitHub-related operations. |
| `plugin:ecc:chrome-devtools` | Connected | Chrome browser automation, debugging, network inspection, and performance analysis. |
| `plugin:context-mode:context-mode` | Connected | Context management and efficient handling of large tool outputs. |
| `plugin:context7:context7` | Connected | Official and version-specific technical documentation lookup. |
| `plugin:supabase:supabase` | Connected | Supabase database, schema, migrations, logs, and backend operations. |
| `plugin:figma:figma` | Connected | Figma design inspection and design context. |
| `plugin:dart-flutter:dart-mcp-server` | Connected | Flutter and Dart development assistance. |
| `plugin:mobbin:mobbin` | Connected | UI/UX reference research. |
| `rea` | Connected | Reverse engineering and software analysis. |

### 5.1 Important Plugin and MCP Distinctions

A plugin and its MCP server are related but different capabilities.

- A plugin may provide skills, commands, agents, and hooks.
- An MCP server exposes external tools and data to the agent.
- A connected MCP server does not prove that every plugin skill is active.
- An enabled plugin does not guarantee that its MCP server is connected.

Specific notes:

1. The REA plugin is listed as disabled, while the separate `rea` MCP connection is listed as connected. Do not treat these states as contradictory or assume the disabled plugin's skills are available. Verify the actual MCP tools before using them.
2. The Dart and Flutter plugin and its `dart-mcp-server` are both reported as available.
3. GitHub, Figma, Mobbin, Context7, Supabase, and Chrome DevTools should be selected according to the actual task.
4. Vercel is disabled. Do not assume Vercel deployment tools are available.

## 6. Plugin and MCP Selection by Specification Phase

Use the following mapping as the recommended tool-selection policy.

Not every listed plugin or MCP must be activated for every task. Select the smallest relevant set.

### PHASE 01 — FOUNDATION REQUIREMENTS

File: `01_FOUNDATION_REQUIREMENTS.md`

**Objective**

Establish Lokara's product foundation, target users, requirements, product scope, business rules, and functional expectations.

**Recommended plugins**

| Plugin | Purpose |
|---|---|
| `superpowers` | Brainstorming, requirement clarification, and structured planning. |
| `feature-dev` | Explore feature requirements, dependencies, and technical implications. |
| `andrej-karpathy-skills` | Apply disciplined engineering and problem decomposition where relevant. |
| `mobbin` | Research real marketplace UX patterns and user-facing workflows. |
| `ui-ux-pro-max` | Evaluate product experience, usability, and design considerations when needed. |
| `github` | Inspect relevant repository evidence and project references. |

**Recommended MCP**

- `mobbin`: Examine relevant mobile and web marketplace patterns.
- `github`: Inspect repository references and existing project material.
- `context7`: Verify technical claims when the requirements involve framework capabilities.
- `rea`: Use only when specific reverse-engineering evidence is needed and the required tools are available.

**Expected output**

- Product scope and exclusions.
- Target users and role definitions.
- Functional and non-functional requirements.
- Core business rules.
- User journeys and major workflows.
- Feature prioritization.
- Open questions and acceptance criteria.

**Important restrictions**

Do not turn every competitor feature into a Lokara requirement. Classify findings using:

- ADOPT
- ADAPT
- EXCLUDE
- DEFER
- INVESTIGATE

Separate verified competitor behavior from proposed Lokara functionality.

### PHASE 02 — DOMAIN AND DATA MODEL

File: `02_DOMAIN_DATA_MODEL.md`

**Objective**

Define the business domain, entities, relationships, domain rules, and data ownership before finalizing database implementation.

**Recommended plugins**

| Plugin | Purpose |
|---|---|
| `superpowers` | Structured domain exploration and planning. |
| `feature-dev` | Analyze feature boundaries and relationships. |
| `andrej-karpathy-skills` | Improve conceptual clarity and avoid unnecessary abstractions. |
| `ecc` | Use relevant architecture, analysis, and engineering skills if available. |
| `context7` | Verify framework and library capabilities. |

**Recommended MCP**

- `context7`: Research authoritative technical documentation.
- `supabase`: Inspect existing database capabilities and schema when relevant.
- `github`: Review existing project models and implementation evidence.
- `rea`: Inspect reverse-engineered application structures only when needed.

**Expected output**

- Domain glossary.
- Entity definitions.
- Entity relationships.
- Ownership and lifecycle rules.
- Domain invariants.
- State transitions.
- Validation rules.
- Data classification.
- Domain-to-feature mapping.
- Unresolved domain decisions.

**Important restrictions**

Do not design the complete PostgreSQL schema prematurely.

Domain models must represent Lokara's approved business rules, not simply reproduce competitor database assumptions.

### PHASE 03 — DATABASE AND BACKEND

File: `03_DATABASE_BACKEND.md`

**Objective**

Translate the validated domain model into a secure and maintainable Supabase backend design.

**Recommended plugins**

| Plugin | Purpose |
|---|---|
| `supabase` | Database and backend development assistance. |
| `context7` | Verify current Supabase, PostgreSQL, and related library documentation. |
| `security-guidance` | Identify security risks and unsafe implementation patterns. |
| `feature-dev` | Analyze backend architecture and service boundaries. |
| `code-review` | Review implementation changes and technical consistency. |
| `ecc` | Use relevant backend and database engineering skills when available. |

**Recommended MCP**

- `supabase`: Inspect schemas, tables, relationships, policies, migrations, functions, logs, and project configuration.
- `context7`: Verify official Supabase and PostgreSQL documentation.
- `github`: Inspect migration history and existing backend code.
- `dart-mcp-server`: Verify Flutter-facing integration requirements where relevant.

**Expected output**

- Database architecture.
- PostgreSQL schema.
- Table and relationship definitions.
- Primary and foreign key strategy.
- Indexing strategy.
- RLS policy matrix.
- Authorization rules.
- Database constraints.
- Migration strategy.
- RPC and Edge Function contracts.
- Storage policies.
- Error handling.
- Backend security requirements.
- Verification and testing requirements.

**Critical Supabase safety rules**

1. Confirm the correct Supabase project before inspecting or changing anything.
2. Prefer read-only inspection during research and specification development.
3. Never expose service-role keys, database passwords, access tokens, or secrets.
4. Never disable RLS as a shortcut.
5. Never assume frontend authorization provides backend security.
6. Review every policy against the relevant Buyer, Seller, and Admin roles.
7. Inspect existing schema and migrations before proposing changes.
8. Do not execute destructive SQL or apply unapproved migrations.
9. Record security and performance findings.
10. Obtain user approval before production-impacting or irreversible operations.

Supabase MCP can perform operations that change project state. Its availability is not permission to execute every operation.

### PHASE 04 — UI/UX AND DESIGN SYSTEM

File: `04_UI_UX_DESIGN_SYSTEM.md`

**Objective**

Define the complete user experience, navigation architecture, screen requirements, reusable components, responsive behavior, and design system.

**Recommended plugins**

| Plugin | Purpose |
|---|---|
| `ui-ux-pro-max` | UI/UX patterns, color systems, typography, layouts, and accessibility. |
| `frontend-design` | High-quality interface design and component composition. |
| `figma` | Inspect and use Figma design context. |
| `mobbin` | Research real mobile and web interface patterns. |
| `dart-and-flutter` | Translate UI requirements into Flutter-specific implementation constraints. |
| `feature-dev` | Analyze screen and feature relationships. |
| `context7` | Verify Flutter UI and package documentation. |

**Recommended MCP**

- `figma`: Inspect existing design files, components, variables, and layout.
- `mobbin`: Research relevant marketplace UI patterns.
- `dart-mcp-server`: Verify Flutter implementation capabilities.
- `context7`: Verify Flutter and package documentation.
- `chrome-devtools`: Validate an existing web implementation when available.

**Expected output**

- Information architecture.
- Navigation structure for Buyer, Seller, and Admin.
- User flows.
- Screen inventory.
- Screen specifications.
- Interaction behavior.
- Component inventory.
- Design tokens.
- Responsive breakpoints and layout rules.
- Loading, empty, error, and success states.
- Accessibility requirements.
- UI acceptance criteria.

**Lokara visual identity**

Use the approved Harbor Estuary palette:

- Primary: `#245B78`
- Primary Dark: `#16394B`
- Primary Light: `#DCEBF1`
- Secondary: `#287462`
- Secondary Dark: `#1B5145`
- Secondary Light: `#DCEFE8`
- Accent: `#D69A45`
- Background: `#F5F8F7`
- Surface: `#FFFFFF`
- Text Primary: `#1E2C33`
- Text Secondary: `#61717A`
- Border: `#DCE4E5`

Use semantic design tokens, WCAG 2.2 AA contrast requirements, consistent component roles, and responsive Flutter layouts.

Do not introduce another brand palette without user approval.

**Important restrictions**

- Mobbin and Figma references are design inputs, not automatic implementation requirements.
- Do not copy competitor screens without evaluating Lokara's user needs.
- Do not invent Figma files, design tokens, or components that have not been inspected.
- Do not use React or Next.js implementation patterns as direct substitutes for Flutter architecture.

### PHASE 05 — FEATURE IMPLEMENTATION

File: `05_FEATURE_IMPLEMENTATION.md`

**Objective**

Convert approved product, domain, backend, and UI specifications into implementation-ready feature requirements.

**Recommended plugins**

| Plugin | Purpose |
|---|---|
| `dart-and-flutter` | Flutter and Dart implementation guidance. |
| `feature-dev` | Structured feature development and architecture exploration. |
| `superpowers` | Planning, TDD, debugging, and implementation workflows. |
| `ecc` | Relevant development agents, skills, and engineering workflows. |
| `context7` | Current package and framework documentation. |
| `supabase` | Backend implementation and integration. |
| `security-guidance` | Secure implementation checks. |
| `code-simplifier` | Refine completed implementation without behavior changes. |
| `code-review` | Review implementation quality and defects. |

**Recommended MCP**

- `dart-mcp-server`: Flutter and Dart development assistance.
- `supabase`: Backend implementation and database verification.
- `context7`: Official technical documentation.
- `github`: Source history, repository workflows, and code review.
- `chrome-devtools`: Browser-based runtime verification when applicable.
- `figma`: Inspect approved design references when implementing UI.

**Expected output**

- Feature breakdown.
- Feature dependencies.
- Detailed user workflows.
- UI-to-domain mapping.
- Domain-to-repository mapping.
- Repository and data-source contracts.
- Riverpod state requirements.
- GoRouter navigation requirements.
- Supabase integration requirements.
- Offline and synchronization behavior.
- Error and edge-case handling.
- Implementation acceptance criteria.

**Important restrictions**

This phase defines how features should be implemented. It does not authorize agents to start implementing the entire application before the user approves the implementation task.

Do not invent APIs, database fields, payment integrations, or business rules.

### PHASE 06 — QUALITY, INTEGRATION, AND RELEASE

File: `06_QUALITY_INTEGRATION_RELEASE.md`

**Objective**

Establish verification standards and release readiness across all major application layers.

**Recommended plugins**

| Plugin | Purpose |
|---|---|
| `code-review` | Structured code and pull request review. |
| `code-simplifier` | Maintainable and consistent implementation. |
| `security-guidance` | Security vulnerability detection. |
| `superpowers` | TDD, systematic debugging, and verification discipline. |
| `dart-and-flutter` | Flutter analysis, testing, and build verification. |
| `ecc` | Additional testing and engineering workflows where relevant. |
| `supabase` | Database, backend, RLS, and integration verification. |
| `context7` | Verify current testing and framework documentation. |

**Recommended MCP**

- `chrome-devtools`: Browser runtime, console, network, screenshots, and performance analysis.
- `dart-mcp-server`: Flutter/Dart development and verification assistance.
- `supabase`: Backend logs, database inspection, and security findings.
- `context7`: Current technical documentation.
- `github`: Review changes, repository history, and pull requests.
- `figma`: Compare implementation against approved design references when applicable.

**Expected output**

- Testing strategy.
- Unit, widget, and integration test requirements.
- Backend and RLS verification.
- Authentication and authorization testing.
- Offline and synchronization testing.
- Responsive UI testing.
- Performance requirements.
- Security verification.
- Regression testing.
- Build verification.
- Release checklist.
- Known limitations and unresolved issues.

**Important restrictions**

A successful build does not prove that all workflows work correctly.

Distinguish static analysis, unit tests, integration tests, runtime verification, and production verification.

Never claim that an untested external integration is working.

## 7. Tool Selection and Execution Rules

### 7.1 Use the Most Relevant Tool

Before using a plugin or MCP:

1. Identify the current task and expected output.
2. Identify which external capability is actually needed.
3. Check whether the relevant plugin or MCP is available.
4. Use authoritative sources when verifying technical facts.
5. Avoid unnecessary tool calls and duplicate research.
6. Record important findings in the appropriate specification or issue log.

Do not activate or invoke every installed plugin simply because it is available.

### 7.2 Documentation Research

Use `context7` for version-specific documentation, especially:

- Flutter and Dart.
- Riverpod.
- GoRouter.
- Drift.
- Supabase Flutter.
- PostgreSQL.
- Freezed and JSON Serializable.
- Other packages actually used by the repository.

Prefer official documentation and the documentation for the project's installed package versions.

Do not rely on outdated examples or APIs without checking compatibility.

### 7.3 UI Research

Use Mobbin for real interface references and Figma for structured design context.

When researching competitors:

- Identify the actual application and version.
- Distinguish static evidence from runtime observations.
- Record the source and evidence level.
- Explain the relevance to Lokara.
- Record the resulting product decision.
- Do not treat a visual similarity as proof of identical business logic.

### 7.4 Browser Verification

Use Chrome DevTools MCP for browser-based validation when an application is running.

Relevant activities include:

- Navigate through application screens.
- Inspect browser console errors.
- Inspect network requests and responses.
- Capture screenshots.
- Verify responsive layouts.
- Investigate runtime failures.
- Analyze performance traces.

Do not claim mobile-device verification based only on Chrome desktop emulation.

Do not expose private browser sessions, credentials, or sensitive information to tools.

### 7.5 GitHub Operations

Use GitHub tools for repository-related tasks when available.

Before modifying shared branches or creating pull requests:

- Inspect the current branch and working tree.
- Review existing changes.
- Avoid overwriting user modifications.
- Follow the repository's branching and review workflow.
- Obtain approval for destructive or external actions.

### 7.6 REA Usage

REA is primarily intended for reverse engineering authorized software and analyzing technical evidence.

Use REA only when the task requires reverse engineering.

For Lokara specifications, REA can help with:

- APK and application structure analysis.
- Static code and resource inspection.
- UI and workflow evidence analysis.
- API and network behavior research.
- Architecture and dependency investigation.
- Evidence collection and traceability.

Do not use REA merely because it is connected.

Before using it:

1. Verify the available REA MCP tools.
2. Confirm the target application and version.
3. Confirm that the target is authorized for analysis.
4. Select the appropriate analysis method.
5. Preserve evidence and source references.
6. Distinguish static findings from runtime verification.

Do not install or register another REA server if the existing MCP connection already provides the required tools. Avoid duplicate REA connections.

## 8. Six-Phase Specification Workflow

The six specifications must be developed sequentially according to their dependencies.

### 8.1 Dependency Structure

1. Complete and validate Phase 01.
2. Use the approved Phase 01 requirements to develop Phase 02.
3. Validate Phase 02 before finalizing downstream domain-dependent specifications.
4. Develop Phase 03 and Phase 04 in parallel only when their shared domain and product requirements are sufficiently stable.
5. Develop Phase 05 using validated requirements, domain models, backend contracts, and UI specifications.
6. Develop Phase 06 using the implementation requirements and integration contracts from previous phases.

Do not skip a validation gate because a later document appears easier to write.

### 8.2 Required Phase Deliverables

Every phase must include:

- Objective.
- Scope.
- Input references.
- Research findings where applicable.
- Requirements and specifications.
- Technical or product decisions.
- Dependencies.
- Acceptance criteria.
- Open questions.
- Validation checklist.
- References and evidence.

### 8.3 Validation Gate

Before marking a phase complete, verify:

1. All required sections are present.
2. Requirements are clear and testable.
3. Relevant evidence is traceable.
4. Assumptions are explicitly labeled.
5. Conflicts with other context files are resolved or documented.
6. Dependencies are satisfied.
7. Open questions are recorded.
8. Acceptance criteria are testable.
9. No important requirement has been silently removed.
10. The user has reviewed or approved the phase when required.

Do not mark a phase as approved merely because the document has been generated.

## 9. Research Quality and Evidence Rules

Research must be useful, traceable, and relevant to Lokara.

### Evidence Classification

Use these labels consistently:

| Label | Meaning |
|---|---|
| VERIFIED | Confirmed through reliable and reproducible evidence. |
| OBSERVED | Directly observed, but not necessarily independently verified. |
| INFERRED | A reasoned conclusion based on available evidence. |
| UNKNOWN | Insufficient information to reach a conclusion. |
| NOT_TESTED | The behavior has not been tested. |

### Research Sources

Prefer:

1. Official product and technical documentation.
2. Direct application and runtime observations.
3. Official repositories and source code.
4. Reliable technical research.
5. Community discussions as supplementary evidence.

GitHub clones and unofficial implementations are architectural references, not proof of competitor internals.

### Competitor Research

For Shopee and Tokopedia:

- Separate Buyer and Seller workflows.
- Do not assume that a combined Seller Center represents a standalone Tokopedia Seller application.
- Distinguish actual runtime behavior from static APK evidence.
- Do not label API strings as confirmed active endpoints without runtime evidence.
- Record limitations caused by login, region, anti-bot, or emulator restrictions.

### Product Decision Classification

Every significant competitor-derived feature must receive one of these decisions:

- ADOPT
- ADAPT
- EXCLUDE
- DEFER
- INVESTIGATE

Include a rationale and relevant evidence.

## 10. Project Owner Approval and Decision Rules

The project owner is the final authority for product requirements and decisions requiring user approval.

AI agents may:

- Research technical alternatives.
- Recommend architecture.
- Identify risks.
- Propose product improvements.
- Suggest database and UI designs.
- Identify implementation trade-offs.

AI agents must not:

- Convert recommendations into approved requirements without authorization.
- Silently change approved business rules.
- Add unapproved third-party integrations.
- Change the brand identity without approval.
- Remove important scope requirements without approval.
- Execute destructive database operations without approval.
- Ignore explicit user instructions.

When clarification is required, record the question and recommendation in `PROJECT_GUIDANCE.md`.

When the user provides an approved solution, preserve it in that file and follow it.

## 11. Context and Issue Management

Before starting substantial work:

1. Read the relevant global context files.
2. Read the relevant master specification.
3. Read `PROGRESS_TRACKER.md`.
4. Read relevant entries in `PROJECT_GUIDANCE.md`.
5. Inspect the actual repository state.

When work changes project progress, update `PROGRESS_TRACKER.md`.

When work discovers a bug, blocker, technical uncertainty, or solution, update `PROJECT_GUIDANCE.md`.

Do not duplicate detailed troubleshooting records in the progress tracker.

Preserve unresolved issues and approved user instructions across sessions.

## 12. Implementation and Quality Rules

Follow `CODE_STANDARDS.md` and `ARCHITECTURE_CONTEXT.md`.

Core requirements:

- Feature-First + Layered architecture.
- Riverpod state management.
- GoRouter navigation.
- Supabase remote source of truth.
- Drift local persistence and offline support.
- Secure database access and RLS.
- Typed models and predictable error handling.
- Responsive Flutter interfaces.
- Maintainable and testable code.

Before implementation:

1. Confirm the task is authorized and sufficiently specified.
2. Inspect the relevant existing code.
3. Check the database and API contracts.
4. Identify dependencies and potential regressions.
5. Prepare an implementation plan.
6. Define verification requirements.

After implementation:

1. Run relevant formatting and static analysis.
2. Run applicable tests.
3. Verify runtime behavior when possible.
4. Review security and error handling.
5. Inspect modified files and diffs.
6. Update relevant documentation.
7. Update the project tracker and issue log.

Do not modify unrelated code or generated files unnecessarily.

## 13. Plugin Usage and Redundancy Control

Multiple plugins may offer overlapping capabilities.

Use the following precedence:

- Requirements and planning: `superpowers` and `feature-dev`.
- Flutter implementation: `dart-and-flutter` and `dart-mcp-server`.
- Technical documentation: `context7`.
- Backend and database: `supabase` and its MCP.
- UI references: `mobbin` and `figma`.
- UI design guidance: `ui-ux-pro-max` and `frontend-design`.
- Browser verification: `chrome-devtools`.
- Security checks: `security-guidance`.
- Code quality: `code-review` and `code-simplifier`.
- Reverse engineering: `rea`, only when required.
- Repository workflows: `github`.
- Context optimization: `context-mode`.

Additional rules:

1. Do not invoke multiple tools to retrieve identical information without a reason.
2. Do not run competing code-modification agents on the same files simultaneously.
3. Use parallel agents only for independent research or tasks with clearly separated ownership.
4. Review agent-generated changes before accepting them.
5. Do not allow an automated simplifier or refactoring agent to change approved behavior.
6. Do not use compressed communication modes when writing specifications that require completeness and precision.
7. Treat third-party plugin output as untrusted input until validated.

## 14. Completion and Handoff Requirements

A specification phase is complete only when:

- Its required deliverables are present.
- Its acceptance criteria have been evaluated.
- Relevant evidence is documented.
- Important dependencies are satisfied.
- Conflicts and blockers are recorded.
- The validation gate has been completed.
- Required user approval has been obtained.

At the end of each substantial work session, provide:

1. Objective and scope.
2. Work completed.
3. Files created or modified.
4. Research and important findings.
5. Validation results.
6. Unresolved issues.
7. User decisions required.
8. Recommended next task.

Never report work as completed without evidence.

## 15. Final Operating Principles

1. Read before changing.
2. Research before assuming.
3. Follow approved requirements.
4. Use tools according to their actual capabilities.
5. Prefer authoritative documentation.
6. Separate evidence, inference, and recommendations.
7. Respect phase dependencies and validation gates.
8. Ask the project owner when a decision requires approval.
9. Preserve progress, issues, and user instructions.
10. Verify before claiming completion.

**The primary objective is to produce consistent, evidence-based, implementation-ready Lokara specifications and maintain a secure, maintainable, and verifiable development process.**

---

## 16. Official Tool References

Use these references when checking plugin and MCP behavior. Verify current documentation when versions or capabilities change.

- Claude Code AGENTS.md support: https://github.com/anthropics/claude-code/tree/main/mods/agents-md
- Claude Code official plugins: https://github.com/anthropics/claude-plugins-official
- Flutter AI development: https://docs.flutter.dev/ai/get-started
- Dart and Flutter plugin: https://claude.com/marketplace/plugins/dart-and-flutter
- Supabase MCP: https://supabase.com/docs/guides/ai-tools/mcp
- Context7 MCP: https://context7.com/docs
- Figma MCP: https://developers.figma.com/docs/figma-mcp-server/
- Mobbin MCP: https://github.com/mobbin/mobbin-mcp-server
- Chrome DevTools MCP: https://github.com/ChromeDevTools/chrome-devtools-mcp
- REA: https://rea.best/
- Superpowers: https://github.com/obra/superpowers
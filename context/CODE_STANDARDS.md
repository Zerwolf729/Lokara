# Code Standards

## 1. General Principles

All code must follow the architecture defined in `ARCHITECTURE_CONTEXT.md` and the development workflow in `AI_WORKFLOW_RULES.md`.

- Keep modules small, focused, and single-purpose.
- Fix root causes instead of adding temporary workarounds.
- Avoid duplicated business logic and unnecessary abstractions.
- Maintain clear separation between presentation, application, domain, and data layers.
- Reuse established project patterns and shared components.
- Prefer readable, strongly typed, and maintainable code.
- Do not introduce unnecessary dependencies or unrelated refactoring.
- Do not implement undocumented business behavior.
- Keep code, tests, and context documentation consistent.

## 2. Dart and Flutter

### Dart Standards

- Follow the official Dart style guide.
- Use sound null safety.
- Prefer explicit types for public APIs and complex data structures.
- Avoid `dynamic` unless external data genuinely requires it.
- Avoid force unwrapping (`!`) unless non-nullability is guaranteed.
- Use `final` by default and `const` where possible.
- Prefer immutable objects and state.
- Use descriptive names for classes, methods, variables, and parameters.
- Keep functions short and focused.
- Handle asynchronous operations and exceptions explicitly.
- Avoid deeply nested conditionals and unnecessary complexity.

### Flutter Standards

- Build reusable widgets with clear responsibilities.
- Prefer composition over unnecessarily large widget classes.
- Separate UI rendering from business logic and persistence.
- Use `const` constructors wherever possible.
- Avoid expensive operations inside `build()`.
- Do not perform database queries or network requests directly inside widgets.
- Avoid unnecessary widget rebuilds.
- Dispose controllers, streams, and other manually managed resources correctly.
- Handle widget lifecycle and asynchronous state safely.
- Use responsive layouts instead of assuming a fixed screen size.

## 3. Architecture and Feature Organization

Follow the Feature-First + Layered Architecture defined in `ARCHITECTURE_CONTEXT.md`.

Each feature should keep its implementation within its designated module.

### Layer Responsibilities

| Layer | Code Responsibility |
|---|---|
| Presentation | Screens, widgets, UI state rendering, and user interactions. |
| Application | Use cases, workflows, Riverpod providers, and orchestration. |
| Domain | Entities, business rules, validation, and repository contracts. |
| Data | Repository implementations, data sources, models, and mapping. |

Rules:
- Do not place business logic inside presentation widgets.
- Do not let presentation components access Supabase or Drift directly.
- Do not place feature-specific rules in shared `core/` modules.
- Do not make unrelated features depend directly on each other's internal implementation.
- Keep repository interfaces and implementations consistent.
- Avoid circular dependencies between layers or features.

## 4. State Management — Riverpod

Use Riverpod for application state management and dependency injection.

- Follow existing provider and Notifier patterns.
- Keep providers focused on a clear responsibility.
- Use appropriate state types for loading, data, and error conditions.
- Separate temporary UI state from persistent business state.
- Keep business workflows in application-level logic.
- Avoid placing complex business rules inside widgets or provider declarations.
- Dispose or invalidate state when its lifecycle requires it.
- Prevent unnecessary provider dependencies and rebuilds.
- Handle asynchronous errors explicitly.
- Do not use global mutable variables as an alternative to Riverpod.

Use the project's existing Riverpod version and conventions. Do not introduce another state-management library.

## 5. Navigation — GoRouter

Use GoRouter for route definitions and application navigation.

- Keep route definitions centralized according to the existing router structure.
- Use named routes or established route constants where appropriate.
- Separate Buyer, Seller, and Admin navigation boundaries.
- Protect authenticated routes.
- Apply role-aware navigation only after resolving the user's authorized roles.
- Pass typed route parameters or validated identifiers where supported.
- Handle unknown routes and invalid parameters safely.
- Preserve nested navigation behavior where required.
- Do not use navigation as a substitute for backend authorization.

## 6. Data Models and Serialization

Use Freezed and JSON Serializable according to existing project conventions.

- Keep domain entities separate from remote or local persistence models when their responsibilities differ.
- Define explicit serialization contracts.
- Handle nullable and optional fields intentionally.
- Use consistent naming and type mapping between Dart and PostgreSQL.
- Avoid loosely typed maps for structured business data.
- Validate external data before using it in business operations.
- Keep model transformations explicit and testable.
- Regenerate generated files through the appropriate build tools.

Never manually edit generated files unless explicitly required by the generation workflow.

## 7. Repository and Data Access

All feature data access must follow repository boundaries.

- Keep repository methods focused on clearly defined operations.
- Separate remote and local data-source responsibilities.
- Avoid embedding business rules inside raw database queries.
- Map database responses into appropriate application or domain models.
- Handle missing records, invalid responses, and network failures explicitly.
- Avoid unnecessary repeated queries.
- Use pagination for potentially large datasets.
- Apply appropriate filtering and sorting at the correct data-access layer.
- Do not expose database implementation details to presentation components.

Repositories must coordinate local and remote operations according to the documented offline-first requirements.

## 8. Supabase and PostgreSQL

### Supabase Client

- Use the centralized Supabase client configuration.
- Do not initialize separate unmanaged clients throughout the application.
- Keep Supabase-specific implementation inside the appropriate data or infrastructure layer.
- Handle authentication, network, and database errors explicitly.

### PostgreSQL

- Use appropriate data types, constraints, foreign keys, and indexes.
- Follow established table and column naming conventions.
- Use transactions for operations requiring atomicity.
- Avoid unnecessary queries and inefficient data access patterns.
- Use parameterized operations and safe query construction.
- Maintain relational integrity and ownership constraints.
- Manage schema changes through versioned migrations.

### Row-Level Security

- Apply RLS to tables that require protected access.
- Ensure policies enforce the intended user, store, and role boundaries.
- Never assume frontend filtering provides data security.
- Test access using the intended authenticated roles.
- Do not weaken existing RLS policies to bypass application errors.

### Privileged Operations

- Never expose the Supabase service-role key or private credentials in Flutter code.
- Use Edge Functions or other trusted backend mechanisms for privileged operations.
- Validate user identity, permissions, and input on the server.
- Never trust client-supplied role or ownership values without server-side verification.

## 9. Offline-First and Drift/SQLite

Use Drift for local persistence according to the documented synchronization architecture.

- Define local tables and DAOs with clear responsibilities.
- Keep local schemas consistent with their intended domain data.
- Use transactions when multiple local changes must succeed together.
- Separate cached records from pending operations where required.
- Track synchronization state explicitly.
- Handle retryable and non-retryable failures.
- Prevent duplicate synchronization operations when idempotency is required.
- Preserve unsynchronized user changes.
- Do not treat successful local writes as proof of remote persistence.
- Keep conflict resolution consistent with documented feature requirements.

All schema modifications must use the project's established migration and verification process.

## 10. Supabase Edge Functions and External Integrations

- Keep Edge Functions focused on specific backend responsibilities.
- Validate request payloads before processing.
- Verify authentication and authorization where required.
- Use server-side credentials only in secure environments.
- Return consistent and predictable response structures.
- Handle provider errors, timeouts, and unexpected responses.
- Apply idempotency to operations that may be retried.
- Avoid exposing internal implementation details or secrets in responses and logs.
- Isolate provider-specific code behind appropriate service or adapter boundaries.

Do not implement payment, shipping, or external provider behavior without documented integration requirements.

## 11. UI and Styling Standards

Follow `UI_CONTEXT.md` as the primary reference for Lokara's design system and user experience.

- Maintain consistent colors, typography, spacing, icons, and component behavior.
- Use centralized theme definitions and design tokens.
- Prefer reusable application-level widgets.
- Keep feature-specific UI within its feature module.
- Support responsive layouts across target screen sizes.
- Maintain clear visual hierarchy and readable content.
- Provide loading, empty, error, and success states.
- Provide appropriate feedback for user actions.
- Ensure interactive elements have appropriate touch targets.
- Avoid arbitrary hardcoded styling when an existing design token or component is available.
- Maintain consistency between Buyer, Seller, and Admin while respecting their different workflows.

Do not introduce a separate visual system or modify shared design foundations without justification.

## 12. Security and Input Validation

Security must be considered at every application boundary.

- Validate and normalize user input.
- Never trust client-side validation alone.
- Enforce authorization on the backend.
- Protect user-owned resources and private data.
- Avoid logging passwords, tokens, private keys, or sensitive information.
- Handle authentication failures and expired sessions safely.
- Validate uploaded files, including MIME type and size.
- Use secure storage and access policies for private assets.
- Avoid exposing unnecessary personal or transaction data.
- Prevent unauthorized cross-user and cross-store operations.

Security-sensitive changes require appropriate backend and access-control testing.

## 13. Error Handling and Logging

- Use consistent application error handling.
- Distinguish validation, authentication, authorization, network, database, and unexpected errors.
- Do not silently swallow exceptions.
- Avoid exposing raw internal errors to end users.
- Provide useful user-facing messages.
- Preserve diagnostic details in appropriate development logs.
- Never include credentials or sensitive data in logs.
- Ensure failed operations do not leave inconsistent application state.

## 14. Performance and Resource Management

- Avoid unnecessary widget rebuilds and expensive computations.
- Use pagination or incremental loading for large datasets.
- Optimize image dimensions, compression, and caching.
- Avoid unnecessary network requests and repeated database reads.
- Use appropriate indexes for frequently queried database fields.
- Dispose manually managed resources.
- Avoid blocking the main UI thread with expensive work.
- Keep offline synchronization and background operations efficient.
- Measure performance before introducing complex optimizations.

## 15. Testing Standards

All meaningful business logic and data operations must have appropriate tests.

### Unit Tests
Test:
- Business rules and validation.
- Use cases and application workflows.
- Repository behavior.
- Model serialization and mapping.
- Error handling and edge cases.

### Widget Tests
Test:
- UI rendering and interaction.
- Loading, empty, error, and success states.
- Responsive behavior where practical.
- Navigation-related UI behavior.

### Integration Tests
Test critical workflows such as:
- Authentication and session handling.
- Buyer purchase flows.
- Seller product and order management.
- Local database operations.
- Remote database operations.
- Offline and synchronization behavior.
- Role-based access and protected operations.

### Verification Rules

- Run relevant tests after changing code.
- Run `dart analyze` and resolve introduced issues.
- Run `dart format` on modified Dart files.
- Verify important workflows end to end when possible.
- Report tests that were not executed.
- Never claim successful verification without actual results.

## 16. File Organization and Naming

Follow the existing repository structure.

Naming conventions:

| Element | Convention | Example |
|---|---|---|
| Files | `snake_case.dart` | `product_repository.dart` |
| Classes | `UpperCamelCase` | `ProductRepository` |
| Variables | `lowerCamelCase` | `productId` |
| Methods | `lowerCamelCase` | `fetchProducts()` |
| Constants | Follow existing Dart conventions | `defaultPageSize` |
| Providers | Descriptive provider names | `productListProvider` |

Organize files by responsibility rather than technology alone.

Avoid:
- Generic filenames such as `helper.dart` when a specific name is possible.
- Oversized files containing unrelated responsibilities.
- Duplicate implementations of shared functionality.
- Unnecessary directory nesting.
- Unused files, imports, dependencies, and dead code.

## 17. Generated Files and Dependencies

- Do not manually modify generated Freezed, JSON Serializable, or Drift output.
- Update source definitions and regenerate using the project's established commands.
- Do not edit third-party package internals to implement application-specific behavior.
- Avoid adding dependencies for functionality already supported by the current stack.
- Check package compatibility before adding or upgrading dependencies.
- Do not upgrade core dependencies as part of an unrelated feature task.
- Document significant dependency changes and their reasons.

## 18. Documentation and Code Consistency

Keep implementation and context documentation synchronized.

Update the relevant documentation when changes affect:
- Architecture or module boundaries.
- Coding conventions.
- Database and storage contracts.
- Authentication or authorization.
- UI components and navigation.
- Feature behavior or integration contracts.

Use:
- `AI_WORKFLOW_RULES.md` for development workflow.
- `ARCHITECTURE_CONTEXT.md` for architecture and system boundaries.
- `PROJECT_OVERVIEW.md` for product scope.
- `UI_CONTEXT.md` for UI and design decisions.
- `PROGRESS_TRACKER.md` for actual implementation progress.

Do not document planned functionality as implemented.

---

**Core Principle:** Write clear, strongly typed, secure, testable, and maintainable code. Follow Lokara's established architecture, respect system boundaries, reuse existing patterns, and verify actual behavior before reporting completion.
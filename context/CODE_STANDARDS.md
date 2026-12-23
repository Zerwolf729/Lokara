# CODE STANDARDS

**Project:** Lokara  
**Purpose:** Mandatory coding, implementation, quality, and maintainability standards.  
**Primary Stack:** Flutter, Dart, Riverpod, GoRouter, Supabase, PostgreSQL, Drift, SQLite.

---

# 1. PURPOSE AND AUTHORITY

This document defines how developers and AI coding agents must write, organize, secure, test, and maintain Lokara's code.

It applies to:
- Flutter and Dart application code.
- Feature modules and shared infrastructure.
- Riverpod state management and GoRouter navigation.
- Domain models, DTOs, repositories, and data sources.
- Drift/SQLite persistence and synchronization.
- Supabase, PostgreSQL, RLS, Storage, and Edge Functions.
- Automated tests, error handling, performance, and documentation.

## 1.1 Documentation Responsibilities

| Document | Responsibility |
|---|---|
| `PROJECT_OVERVIEW.md` | Product scope, goals, and approved technology stack. |
| `ARCHITECTURE_CONTEXT.md` | Architecture, layers, domain boundaries, and data flow. |
| `CODE_STANDARDS.md` | Coding conventions, implementation quality, and maintainability. |
| `AI_WORKFLOW_RULES.md` | Agent execution workflow and collaboration rules. |
| `PROJECT_GUIDANCE.md` | Operational instructions, priorities, issues, and decisions. |
| `PROGRESS_TRACKER.md` | Actual implementation status, verification, and blockers. |
| `UI_CONTEXT.md` | Visual identity and UI/UX direction. |
| `context/specs-feature/` | Authoritative product and technical specifications. |
| `context/specification-analysis/` | Supporting analysis and validation outputs. |

Follow each document's responsibility. Do not duplicate detailed specifications or silently change approved requirements.

## 1.2 Core Principles

All code must prioritize:

1. Correctness and business-rule compliance.
2. Clear separation of concerns.
3. Strong typing and null safety.
4. Security by design.
5. Consistency with existing project patterns.
6. Testability and reliability.
7. Maintainability and readability.
8. Performance and resource efficiency.
9. Traceability between requirements, code, and tests.
10. Minimal unnecessary complexity.

Fix root causes instead of hiding defects with temporary workarounds. Avoid unrelated refactoring, undocumented behavior, and unnecessary dependencies.

---

# 2. DART LANGUAGE STANDARDS

Follow the official Dart style guide, sound null safety, and the repository's configured analyzer rules.

## 2.1 Types and Null Safety

- Use explicit types for public APIs, repository contracts, domain models, and complex structures.
- Use type inference when the type is obvious.
- Avoid `dynamic` except when handling genuinely dynamic external data.
- Convert untrusted data into validated, typed models before business processing.
- Use nullable types only when absence is valid in the contract.
- Avoid unnecessary nullable fields and ambiguous defaults.
- Avoid force unwrapping (`!`) unless the non-null condition is locally guaranteed.
- Never use empty strings, zero, or arbitrary defaults to conceal missing or invalid business data.

## 2.2 Immutability and Variables

- Prefer `final` by default and `const` where possible.
- Prefer immutable domain entities, state objects, and data-transfer models.
- Avoid shared mutable state.
- Keep mutable variables local and limit their lifetime.
- Use Freezed according to established project conventions.
- Do not expose mutable internal collections through domain or repository APIs.

## 2.3 Functions and Classes

- Give each function and class a clear responsibility.
- Keep functions focused and reasonably short.
- Extract complex logic when it improves readability or testability.
- Avoid excessive nesting; use guard clauses where appropriate.
- Keep public APIs and constructors explicit.
- Prefer composition and dependency injection over unnecessary inheritance.
- Avoid oversized utility classes and abstractions without a clear purpose.
- Do not create additional layers for trivial operations without justification.

## 2.4 Asynchronous Programming

- Use `async`/`await` for readable asynchronous workflows.
- Await operations whose completion or failure affects the current workflow.
- Do not leave unhandled Futures.
- Handle expected asynchronous failures explicitly.
- Keep expensive computation off the UI isolate when justified.
- Protect asynchronous UI operations against stale results and disposed widget lifecycles.
- Do not assume cancelling a UI operation cancels its underlying network or database request.

## 2.5 Exceptions and Assertions

- Use exceptions for exceptional failures, not normal business branching.
- Use assertions only for development-time invariants.
- Never use assertions as runtime validation for untrusted input.
- Do not catch exceptions without handling, safely logging, translating, or rethrowing them.
- Preserve the original error and stack trace when rethrowing.
- Never convert every failure into `null`, an empty collection, or a success result.

---

# 3. FLUTTER UI AND WIDGET STANDARDS

## 3.1 Widget Responsibilities

Widgets are responsible for presentation and user interaction.

- Keep widgets focused and composable.
- Use shared widgets only for genuinely reusable UI.
- Keep feature-specific widgets inside their owning feature.
- Keep constructors and inputs explicit.
- Do not place Supabase or Drift queries inside widgets.
- Do not put repository implementations, authorization logic, or complex business workflows in widgets.
- Do not duplicate business rules across screens.

## 3.2 Build Method

- Keep `build()` deterministic and free from side effects.
- Never perform network requests, database writes, or expensive synchronous processing inside `build()`.
- Use `const` constructors where possible.
- Avoid unnecessary object creation and rebuilds.
- Use keys when needed to preserve dynamic widget identity.
- Scope state ownership and provider dependencies appropriately.
- Do not use `setState` for application-wide or persistent business state.

## 3.3 Lifecycle and Resources

- Dispose controllers, focus nodes, animation controllers, and manually managed resources.
- Cancel subscriptions when their owner is no longer active.
- Check lifecycle safety before using `BuildContext` after an asynchronous gap.
- Prevent memory leaks from unmanaged streams, listeners, and callbacks.
- Do not retain references to disposed widgets or controllers.

## 3.4 UI States and Accessibility

Handle all applicable states:

- Initial and loading.
- Successful data.
- Empty data and no search results.
- Error and retry.
- Disabled or unavailable.
- Pending operations and synchronization.

Also:
- Provide clear action feedback.
- Use accessible labels and semantic information.
- Maintain readable contrast and text scaling.
- Provide suitable touch targets.
- Do not rely on color alone to communicate status.
- Prevent accidental duplicate submissions for sensitive operations.
- Preserve user input after recoverable failures.

## 3.5 Responsive Layout

Follow `UI_CONTEXT.md` and `04_UI_UX_DESIGN_SYSTEM.md`.

- Support compact (<600 px), medium (600–839 px), and expanded (>=840 px) layouts.
- Prefer flexible constraints over fixed screen-size assumptions.
- Avoid unnecessary hardcoded dimensions.
- Handle scrolling and overflow correctly.
- Test important screens at different viewport sizes.
- Never hide required content to conceal layout problems.

---

# 4. ARCHITECTURE AND FEATURE ORGANIZATION

Follow the Feature-First + Layered + Modular Monolith architecture in `ARCHITECTURE_CONTEXT.md`.

## 4.1 Layer Responsibilities

| Layer | Responsibility |
|---|---|
| Presentation | Screens, widgets, interactions, and UI state rendering. |
| Application | Use cases, workflow orchestration, controllers, and Riverpod providers. |
| Domain | Entities, value objects, business rules, validation, and repository contracts. |
| Data | Repository implementations, data sources, DTOs, serialization, mapping, and synchronization. |
| Core / Shared | Reusable technical infrastructure without feature-specific business rules. |

## 4.2 Dependency Rules

- Presentation depends on application-facing contracts and UI components.
- Application coordinates domain contracts and repository interfaces.
- Domain must not depend on Flutter, Supabase, Drift, or presentation implementations.
- Data implements domain contracts and integrates infrastructure.
- Shared infrastructure must not depend on feature-specific implementations.
- Avoid circular dependencies and direct imports of another feature's private implementation.
- Do not bypass repository boundaries for convenience.
- Use the established dependency-injection approach.

## 4.3 Feature Boundaries

- Keep business logic inside its owning domain or feature.
- Share code only when its responsibility is genuinely reusable.
- Do not place business logic in `core/` merely to make it globally accessible.
- Avoid duplicating business rules across Buyer, Seller, and Admin experiences.
- Use shared contracts or application services for cross-feature workflows.
- Do not create a new module without a clear domain boundary.

## 4.4 File Creation and Refactoring

Before creating or moving files:

1. Inspect the current project structure.
2. Identify the correct feature and layer.
3. Find existing implementations with similar responsibilities.
4. Reuse established abstractions where appropriate.
5. Create only files required by the documented responsibility.

Architecture examples are guides, not permission to restructure the repository blindly.

---

# 5. NAMING AND FILE ORGANIZATION

Use standard Dart naming conventions.

| Element | Convention | Example |
|---|---|---|
| Files | `snake_case.dart` | `product_repository.dart` |
| Directories | `snake_case` | `seller_products/` |
| Classes and enums | `UpperCamelCase` | `ProductRepository` |
| Variables and methods | `lowerCamelCase` | `productId` |
| Constants | `lowerCamelCase` | `defaultPageSize` |
| Private members | Leading underscore | `_mapProduct()` |
| Test files | Source name + `_test.dart` | `product_repository_test.dart` |

Additional rules:

- Use names that describe business meaning and responsibility.
- Avoid vague names such as `data`, `manager`, `helper`, or `common` when a specific name is possible.
- Use suffixes such as `Screen`, `Page`, `Widget`, `Notifier`, `Repository`, `DataSource`, `Model`, and `Entity` according to actual responsibility.
- Keep files focused and avoid unrelated classes in one file.
- Avoid unnecessary directory nesting.
- Remove unused imports, dead code, and obsolete implementations.
- Keep generated files next to their source files according to generator conventions.

---

# 6. DOMAIN MODELS, DTOS, AND SERIALIZATION

## 6.1 Model Responsibilities

Keep these concepts separate:

- **Domain entities:** Business concepts and rules.
- **Remote DTOs:** Supabase or external API payloads.
- **Local persistence models:** Drift/SQLite records.
- **UI models:** Presentation-specific data when needed.

Do not force different data contracts into one model merely to reduce file count. Share a model only when its structure and semantics genuinely match.

## 6.2 Serialization

- Use Freezed and JSON Serializable according to project conventions.
- Define field names and serialization behavior explicitly when necessary.
- Handle nullable, optional, default, and missing fields intentionally.
- Validate external payloads before business processing.
- Do not assume successful JSON parsing means semantically valid data.
- Avoid loosely typed maps for structured business data.
- Keep serialization deterministic and testable.
- Regenerate generated output using the established tools.

Never manually edit generated files.

## 6.3 Mapping

Use explicit mapping methods or dedicated mappers when converting between layers.

Examples:
- Supabase row to remote DTO.
- Remote DTO to domain entity.
- Domain entity to Drift record.
- Local record to domain entity.
- Domain command to validated remote payload.

Mapping must preserve:
- Identifiers and ownership references.
- Monetary precision.
- Canonical status semantics.
- Timestamp and timezone meaning.
- Required relationships and nullability.

Reject malformed or unsupported values appropriately. Do not silently change business meaning.

Never expose raw Supabase maps or Drift row objects to presentation components.

## 6.4 Database Type Consistency

Follow `03_DATABASE_BACKEND.md`.

- Use documented PostgreSQL types and representations.
- Never use floating-point arithmetic for authoritative financial calculations.
- Use the approved integer minor-unit or decimal strategy consistently.
- Keep currency explicit and consistent with the IDR contract.
- Align client status values with canonical backend lifecycles.
- Do not invent client-only database statuses.
- Do not change field names or nullability without updating the backend contract.

---

# 7. RIVERPOD STATE MANAGEMENT

Riverpod is the approved state-management and dependency-injection solution.

## 7.1 Provider Responsibilities

- Follow provider and Notifier patterns already established in the repository.
- Select provider types according to state lifetime and asynchronous behavior.
- Keep each provider focused on one responsibility.
- Use dependency providers for repositories and infrastructure services.
- Keep workflows in application classes or Notifiers, not widget build methods.
- Avoid providers that coordinate unrelated features.
- Do not introduce another state-management library or global mutable variables.

Use Riverpod code generation only when supported by the current project setup.

## 7.2 State Design

- Represent loading, data, and error states explicitly.
- Prefer immutable state objects.
- Separate temporary UI state from persistent business state.
- Avoid storing the same authoritative data in unrelated providers.
- Define ownership for cached and derived state.
- Invalidate or refresh dependent providers after successful mutations.
- Do not optimistically update sensitive operations unless rollback and reconciliation are designed.

## 7.3 Provider Lifecycle

- Use `autoDispose` or explicit lifecycle management when appropriate.
- Keep session-level state alive only when required.
- Avoid unnecessary provider dependencies.
- Watch only the state required by a widget.
- Use `select` when it meaningfully reduces rebuild work.
- Handle disposal and asynchronous cancellation correctly.
- Provider invalidation does not reverse an already submitted backend operation.

## 7.4 Workflow Placement

```text
Widget
  -> Notifier / Application Workflow
      -> Use Case (when justified)
          -> Repository Contract
              -> Repository Implementation
                  -> Data Source
```

Do not add unnecessary use-case layers to simple operations. Use dedicated use cases for meaningful business coordination, reuse, or testability.

---

# 8. GOROUTER AND NAVIGATION

- Use GoRouter for application routing.
- Keep route definitions consistent with the existing router structure.
- Prefer named routes or established route constants.
- Validate route parameters and handle missing or malformed values safely.
- Preserve nested navigation state where required.
- Separate Buyer, Seller, and Admin navigation according to approved product design.
- Resolve actual capabilities before showing protected destinations.
- Handle session changes and authentication redirects consistently.
- Navigation guards are not backend authorization.
- Route parameters are never proof of resource ownership.

Navigation changes must include relevant route and access tests.

---

# 9. REPOSITORY AND DATA-SOURCE STANDARDS

Repositories are the application-facing boundary for feature data access.

## 9.1 Repository Responsibilities

Repositories must:

- Expose operations using domain or application-facing types.
- Coordinate local and remote data sources.
- Apply documented cache and synchronization rules.
- Normalize infrastructure failures.
- Preserve domain invariants.
- Return predictable results.
- Hide Supabase, HTTP, and Drift implementation details.

Do not create oversized repositories containing unrelated business workflows.

## 9.2 Data-Source Responsibilities

Keep data sources focused on infrastructure operations:

- Remote: Supabase queries, RPC, and Edge Function requests.
- Local: Drift queries, local writes, and local transactions.
- External: Third-party API communication.

Data sources must not independently decide application-level business policies.

## 9.3 Query Discipline

- Fetch only required columns.
- Apply filtering, sorting, and pagination at the appropriate data source.
- Avoid full-table downloads for client-side filtering.
- Avoid N+1 queries and unnecessary repeated requests.
- Use indexes based on actual query patterns.
- Handle empty results, missing records, and malformed responses explicitly.
- Use RPC or trusted backend operations when atomicity or privileged execution is required.

## 9.4 Pagination

- Paginate potentially large collections.
- Use stable ordering with a unique tie-breaker.
- Prefer cursor/keyset pagination when supported and appropriate.
- Avoid offset pagination for rapidly changing data when it can cause duplicates or skipped records.
- Keep page-size configuration consistent.
- Prevent duplicate concurrent pagination requests.
- Preserve valid existing results while loading additional pages.

## 9.5 Repository API Design

Repository methods must describe business intent, not expose arbitrary database operations.

Examples:

```dart
Future<Product?> getProductById(String productId);

Future<List<Product>> searchProducts(ProductSearchCriteria criteria);

Future<Result<Order>> placeOrder(PlaceOrderCommand command);
```

These are illustrative signatures. Follow actual repository contracts in the feature specifications.

---

# 10. ERROR HANDLING AND RESULT CONTRACTS

## 10.1 Error Categories

Distinguish at least:

- Validation.
- Authentication.
- Authorization.
- Not found.
- Conflict or invalid state transition.
- Network and connectivity.
- Timeout.
- Database and Storage.
- External provider.
- Rate limit or temporary unavailability.
- Unexpected internal failure.

## 10.2 Error Translation

Use a consistent flow:

```text
Supabase / Drift / HTTP / External Provider
                  |
                  v
              Data Source
                  |
                  v
          Repository Mapping
                  |
                  v
          Application Error
                  |
                  v
         User-Facing Message
```

Rules:

- Translate infrastructure-specific errors at the data boundary.
- Preserve useful diagnostic information internally.
- Do not expose SQL messages, stack traces, secrets, or provider internals to users.
- Preserve meaningful error categories.
- Keep user-facing messages clear and actionable.
- Offer retries only when safe.
- Never blindly retry non-idempotent operations.

## 10.3 Failure Recovery

- Do not swallow exceptions.
- Do not report success before required operations are confirmed.
- Prevent partially updated local state after failed multi-step operations.
- Use transactions or compensating actions according to consistency requirements.
- Preserve pending operations after retryable failures.
- Distinguish failed requests from requests with unknown outcomes.
- Reconcile uncertain payment or order outcomes with the trusted backend before retrying.

---

# 11. SUPABASE AND POSTGRESQL STANDARDS

Supabase is the remote backend. PostgreSQL is the authoritative source of truth for remote business records.

## 11.1 Supabase Client

- Use centralized Supabase client configuration.
- Do not initialize unmanaged clients throughout the application.
- Keep Supabase-specific code in data or infrastructure layers.
- Follow approved authentication and session handling.
- Handle expired sessions and network failures safely.
- Never expose service-role keys, secret keys, or privileged credentials in Flutter.
- Use only the approved public client key in the intended client environment.

## 11.2 Schema and Migrations

- Follow `03_DATABASE_BACKEND.md` for schema and naming.
- Use appropriate types, constraints, foreign keys, and indexes.
- Enforce critical invariants with database constraints.
- Use ordered, reviewable migrations for schema and permission changes.
- Do not casually edit previously applied migrations.
- Do not reset, repair, or rewrite migration history without inspecting actual local and remote state.
- Avoid destructive changes without a recovery plan.
- Review effects on data, RLS, grants, functions, triggers, and dependent code.

A migration file is not proof that the migration was successfully applied. Verify the resulting database state and behavior.

## 11.3 Grants and RLS

Grants and RLS are separate controls:

- Grants determine whether a role may perform an operation.
- RLS determines which rows that role may access or modify.

Rules:

- Enable RLS on application tables exposed through the Data API where required.
- Grant only necessary privileges.
- Define policies according to actual ownership and membership.
- Never use frontend filtering as authorization.
- Do not assume `TO authenticated` proves resource ownership.
- Review `USING` and `WITH CHECK` conditions.
- Verify SELECT requirements for update operations.
- Do not weaken policies merely to make a client request succeed.
- Test both permitted and denied access.
- Review views, functions, triggers, and Storage policies separately.
- Do not blindly modify extension-owned objects; inspect ownership and intended access first.

## 11.4 Database Functions

- Prefer `SECURITY INVOKER`.
- Use `SECURITY DEFINER` only for documented trusted operations.
- Set a safe `search_path` (prefer `search_path = ''`) and schema-qualify referenced objects.
- Restrict execution grants to intended roles.
- Validate caller identity, permissions, ownership, and inputs.
- Never use privileged functions merely to bypass unexplained permission errors.
- Keep sensitive business rules and transaction boundaries on the backend.
- Test malformed and unauthorized calls.

## 11.5 Transactions and Atomicity

Use database transactions when operations must succeed or fail together.

Examples:
- Order creation and inventory reservation.
- Stock consumption and release.
- Payment event processing and payment-state changes.
- Order transitions and status events.
- Return and refund state updates.

Rules:

- Keep transaction boundaries explicit.
- Validate preconditions before committing.
- Use constraints and locking where necessary.
- Do not simulate atomicity with multiple independent client requests.
- Make retryable operations safe.
- Ensure failed operations cannot leave inconsistent records.

## 11.6 Concurrency and Idempotency

For concurrent or repeatable operations:

- Use stable idempotency keys where required.
- Enforce uniqueness at database level where appropriate.
- Use row locks or suitable concurrency controls.
- Recheck critical conditions inside transactions.
- Do not rely on frontend button disabling for duplicate prevention.
- Make webhook and background processing safe against duplicate delivery.
- Prevent inventory reservation, consumption, or release from occurring more than once.
- Preserve valid terminal states when delayed events arrive.
- Do not assume requests arrive in chronological order.

Follow authoritative order, payment, and inventory lifecycles in the specifications.

## 11.7 Monetary and Time Values

- Follow the monetary representation in `03_DATABASE_BACKEND.md`.
- Never use floating-point arithmetic for authoritative financial calculations.
- Keep IDR explicit and consistent.
- Never calculate final order totals solely from client-submitted prices.
- Use authoritative server-side prices, discounts, shipping, and inventory.
- Store timestamps according to the database specification.
- Convert timestamps to local display time at the presentation boundary.
- Never mix UTC, local time, and timezone-free timestamps without explicit conversion rules.

---

# 12. DRIFT, OFFLINE-FIRST, AND SYNCHRONIZATION

Drift/SQLite provides local persistence, caching, and approved offline operations. Supabase remains the authoritative remote source of truth.

## 12.1 Local Persistence

- Keep Drift tables and DAOs focused.
- Use typed queries and explicit mapping.
- Use local transactions for related writes.
- Version local schema changes through the established migration process.
- Do not store secrets or privileged credentials locally.
- Never treat cached data as proof of current remote authorization or availability.

## 12.2 Data and Synchronization States

Distinguish:

- Cached remote data.
- Locally created data.
- Pending remote operations.
- Confirmed synchronized data.
- Failed or conflicted operations.

Track synchronization state explicitly where required. Do not represent all locally available data as remotely confirmed.

## 12.3 Synchronization Rules

- Coordinate synchronization through repositories or dedicated synchronization services.
- Preserve pending operations after retryable failures.
- Prevent duplicate operation submission.
- Use stable identifiers and idempotency where appropriate.
- Apply bounded backoff for transient failures.
- Do not retry permanent validation or authorization failures indefinitely.
- Reconcile local state using confirmed backend responses.
- Record conflicts when automatic resolution is unsafe.
- Never silently overwrite newer server data with stale local data.

## 12.4 Conflict Resolution

Follow the policy defined by each feature specification.

Before resolving a conflict, identify:
1. Which side owns the authoritative value.
2. Whether the local change was accepted remotely.
3. Whether replaying the operation is safe.
4. Whether user intervention is required.
5. How local and remote states will be reconciled.

Never invent one universal last-write-wins policy.

## 12.5 Sensitive Operations

Do not assume these operations can be completed offline:

- Checkout confirmation.
- Inventory reservation.
- Order creation.
- Payment initiation and confirmation.
- Refund processing.
- Sensitive account or authorization changes.
- Administrative operations.

Require trusted backend execution and authoritative confirmation. Never display definitive success based only on a local write.

---

# 13. SECURITY AND INPUT VALIDATION

Security must be enforced at every application and infrastructure boundary.

## 13.1 Input Validation

- Validate input before application processing.
- Normalize values according to business contracts.
- Validate identifiers, quantities, prices, status transitions, and ownership references.
- Enforce text, list, file-size, and payload limits.
- Reject malformed or unsupported values.
- Validate every sensitive operation on the server.
- Never treat client-side validation as authorization.

## 13.2 Identity and Authorization

- Use the authenticated user identity as the identity reference.
- Never trust client-supplied user IDs, roles, store IDs, or ownership claims.
- Buyer and Seller capabilities may coexist on one account.
- Admin is a platform-level privilege.
- Resolve actual capabilities through trusted authorization data.
- Enforce access rules on the backend.
- Verify resource ownership or membership for protected operations.
- UI visibility and route access are not backend authorization.

Follow `02_DOMAIN_DATA_MODEL.md` and `03_DATABASE_BACKEND.md`.

## 13.3 Secrets and Sensitive Data

Never:

- Commit secrets or private credentials.
- Put service-role or secret keys in Flutter assets or source code.
- Log passwords, tokens, payment credentials, or unnecessary personal data.
- Return internal stack traces or sensitive provider responses to clients.
- Send sensitive data to analytics or debug logs without explicit justification.

Use approved environment and secret-management mechanisms.

## 13.4 File Uploads and Storage

- Validate MIME type, size, and supported formats.
- Do not trust filename extensions alone.
- Follow documented bucket and object-path conventions.
- Enforce ownership and authorization on the backend.
- Use the intended private or public access model.
- Never construct object paths from untrusted ownership identifiers without validation.
- Define upload, replacement, deletion, and retrieval permissions separately.
- Clean up abandoned uploads where required.
- Use signed URLs or approved public access according to bucket policy.

## 13.5 Security Testing

Include relevant allow-and-deny tests for:

- Unauthenticated access.
- Authenticated but unauthorized access.
- Cross-user access.
- Cross-store access.
- Invalid ownership references.
- Invalid role or capability claims.
- Unauthorized Storage operations.
- Direct API access that bypasses Flutter UI.

---

# 14. EDGE FUNCTIONS AND EXTERNAL INTEGRATIONS

## 14.1 Edge Functions

- Keep each function focused on a documented backend responsibility.
- Validate request methods, headers, payloads, and identifiers.
- Authenticate and authorize callers where required.
- Use server-side credentials only in secure environments.
- Return consistent response structures and appropriate status codes.
- Never expose secrets, stack traces, or internal implementation details.
- Handle timeouts, provider failures, and unexpected responses.
- Apply idempotency where operations may be retried.
- Keep critical state changes authoritative and transactional.

## 14.2 Provider Adapters

- Isolate provider-specific request and response formats.
- Keep provider adapters separate from domain business rules.
- Validate external responses.
- Normalize provider errors.
- Handle rate limits and transient failures.
- Avoid spreading provider assumptions across unrelated features.
- Provide test doubles for automated tests.

## 14.3 Payment Safety

The approved MVP payment scope is **Midtrans Snap Sandbox only**.

- Never trust client-side payment success callbacks as proof of settlement.
- Verify payment status through trusted backend workflows.
- Validate webhook authenticity and required fields.
- Preserve exact provider values required for signature verification.
- Handle duplicate and out-of-order webhook events safely.
- Never regress valid terminal payment states because of older events.
- Keep payment attempts and idempotency records consistent.
- Never expose private payment credentials to Flutter.
- Use Sandbox or test doubles for development and automated tests.
- Do not introduce production payment integration or real settlement behavior.

Follow `03_DATABASE_BACKEND.md` and `05_FEATURE_IMPLEMENTATION.md`.

## 14.4 Shipping and Other Integrations

The approved MVP shipping scope is:

- Seller-defined flat-rate shipping.
- Manual tracking.
- Local pickup.

Do not introduce courier APIs or additional external integrations without an approved decision.

Before changing an integration, review its specification and official documentation, isolate provider code, add failure and retry tests, and document contract changes.

---

# 15. UI DESIGN SYSTEM AND STYLING

Follow `UI_CONTEXT.md` and `04_UI_UX_DESIGN_SYSTEM.md`.

- Use centralized theme definitions and design tokens.
- Reuse approved colors, typography, spacing, radii, and components.
- Keep feature-specific UI in its owning feature.
- Share genuinely reusable visual patterns.
- Maintain consistent Buyer, Seller, and Admin foundations.
- Respect workflow differences between capabilities.
- Avoid arbitrary hardcoded styles when approved tokens exist.
- Do not introduce a competing design system.
- Maintain consistent layout, interaction, and state behavior across screen sizes.
- Change approved design foundations only with documented justification.

---

# 16. PERFORMANCE AND RESOURCE MANAGEMENT

Optimize measured problems and meaningful user experience, not speculative complexity.

## 16.1 Flutter Performance

- Avoid unnecessary widget rebuilds.
- Keep expensive calculations out of `build()`.
- Use lazy list/grid builders for large collections.
- Use appropriate keys for dynamic collections.
- Dispose manually managed resources.
- Avoid unnecessary object creation in frequently rebuilt widgets.
- Cache images at appropriate dimensions.
- Avoid loading full-resolution images when smaller variants are sufficient.
- Keep scrolling smooth and expensive work off the UI isolate.

## 16.2 Data and Network Performance

- Select only required columns.
- Paginate large collections.
- Avoid N+1 queries and duplicate requests.
- Cache according to freshness and ownership requirements.
- Avoid unnecessary polling.
- Use indexes based on query patterns and measured behavior.
- Keep payloads reasonably small.
- Use appropriate timeouts and bounded retries.
- Prevent retry storms and unbounded background work.

## 16.3 Optimization Discipline

- Measure before introducing complex caching or optimization.
- Identify whether the bottleneck is UI, network, database, Storage, or synchronization.
- Preserve correctness and security while optimizing.
- Never remove required validation or consistency checks for speed.
- Document non-obvious performance trade-offs.

---

# 17. TESTING STANDARDS

Every meaningful implementation requires tests appropriate to its risk and responsibility.

## 17.1 Unit Tests

Test:

- Domain rules and invariants.
- Input validation and normalization.
- Use cases and application workflows.
- Serialization and deserialization.
- DTO/entity/local-model mapping.
- Repository behavior using fakes or mocks.
- Error translation.
- Pagination and filtering.
- Idempotency and retry decisions.
- Conflict-resolution logic.

Test observable behavior, not private implementation details.

## 17.2 Widget Tests

Test:

- Rendering and user interactions.
- Loading, empty, error, and success states.
- Validation and feedback.
- Disabled and retry states.
- Navigation-related behavior.
- Responsive layouts for important screens.
- Accessibility semantics.

## 17.3 Repository and Data-Source Tests

Test:

- Local and remote data-source behavior.
- Response mapping.
- Missing records and malformed payloads.
- Network and database failures.
- Cache and synchronization state.
- Retryable and permanent failures.
- Pagination and duplicate request prevention.

Use integration tests when actual infrastructure behavior matters.

## 17.4 Database and Security Tests

Test relevant changes for:

- Constraints and foreign keys.
- Transaction rollback.
- Grants and RLS allow/deny behavior.
- Ownership and membership boundaries.
- Invalid state transitions.
- Function execution permissions.
- Storage ownership and access.
- Migration compatibility.

Reading SQL policies is not proof that RLS or Storage security works.

## 17.5 Transaction and Concurrency Tests

For critical workflows, test:

- Duplicate requests.
- Concurrent checkout or inventory updates.
- Repeated payment initiation.
- Duplicate webhook delivery.
- Out-of-order payment events.
- Reservation release and consumption.
- Failed transactions and rollback.
- Retry after uncertain outcomes.
- Prevention of duplicate financial or inventory effects.

Test actual transaction boundaries whenever possible, not only Flutter presentation behavior.

## 17.6 Integration and End-to-End Tests

Prioritize:

- Authentication and session recovery.
- Buyer discovery and product details.
- Cart and checkout.
- Order creation and inventory reservation.
- Payment initiation and webhook confirmation.
- Seller product and inventory management.
- Seller order processing.
- Shipping, cancellation, returns, and reviews.
- Local persistence and synchronization.
- Buyer/Seller capability boundaries.
- Admin-protected operations.

Use isolated test accounts and controlled test data.

## 17.7 Test Design Rules

- Keep tests deterministic.
- Never depend on production data.
- Clean up test data where required.
- Mock only external boundaries.
- Do not mock the behavior being verified.
- Cover success, failure, boundary, and unauthorized cases.
- Use descriptive test names.
- Keep fixtures minimal and reusable.
- Avoid arbitrary delays instead of proper asynchronous synchronization.

---

# 18. CODE GENERATION AND DEPENDENCIES

## 18.1 Generated Code

- Never manually edit generated Freezed, JSON Serializable, or Drift output.
- Change source definitions and regenerate.
- Review generated output when serialization or persistence behavior changes.
- Keep generated files consistent with source definitions.
- Do not commit stale generated output.

Use commands and versions defined by the current repository configuration.

## 18.2 Dependencies

Before adding a dependency:

1. Check whether the existing stack already provides the functionality.
2. Verify Flutter and Dart compatibility.
3. Review maintenance status, license, and security.
4. Confirm a real requirement.
5. Avoid overlapping packages.
6. Update the lockfile through the approved workflow.
7. Document significant dependency changes.

Do not upgrade core dependencies during unrelated feature work.

Do not replace Riverpod, GoRouter, Drift, Supabase, or other approved core technologies without a documented technical decision.

---

# 19. LOGGING AND OBSERVABILITY

- Use the established logging approach and appropriate log levels.
- Include enough context to diagnose failures without exposing private data.
- Use correlation or operation identifiers where useful.
- Distinguish business failures from unexpected technical failures.
- Preserve stack traces for internal diagnostics.
- Never log passwords, tokens, secret keys, payment credentials, or unnecessary personal data.
- Do not expose internal diagnostic details to users.
- Avoid excessive logging in frequently executed paths.
- Ensure background and synchronization failures can be diagnosed.

---

# 20. DOCUMENTATION AND CHANGE MANAGEMENT

Keep implementation, tests, and documentation consistent.

Update affected documentation when a change modifies:

- Architecture or feature boundaries.
- Public repository or application contracts.
- Domain rules or lifecycle behavior.
- Database schema, grants, RLS, functions, or Storage.
- Authentication or authorization.
- External provider contracts.
- Offline and synchronization behavior.
- UI components, navigation, or design foundations.
- Dependencies, configuration, or deployment requirements.
- Test strategy or acceptance criteria.

## 20.1 Change Discipline

Before changing existing implementation:

1. Inspect the implementation and its callers.
2. Identify affected features, dependencies, and contracts.
3. Read relevant specifications and tests.
4. Understand the existing behavior and reason for the change.
5. Implement the smallest complete solution.
6. Update affected tests and documentation.
7. Verify behavior and report remaining limitations.

Avoid unrelated refactoring during feature implementation.

## 20.2 Database and Backend Changes

- Inspect actual local and remote database state.
- Review migration history before making changes.
- Never assume local migration files perfectly match remote state.
- Do not blindly reset, push, repair, or rewrite migration history.
- Follow the established Supabase workflow.
- Review grants, RLS, functions, triggers, and dependent code.
- Verify resulting database behavior.
- Record unresolved deployment or environment differences.

## 20.3 Progress Accuracy

Keep `PROGRESS_TRACKER.md` and `PROJECT_GUIDANCE.md` consistent with actual project status.

Distinguish:

- Planned.
- In progress.
- Implemented locally.
- Tested locally.
- Verified against remote infrastructure.
- Verified end to end.
- Blocked.
- Not tested.

Source code being written does not mean a feature is complete.

---

# 21. REQUIRED VERIFICATION WORKFLOW

For every meaningful code change:

1. Inspect relevant specifications and existing implementation.
2. Identify affected features, layers, contracts, and dependencies.
3. Implement using approved architecture and coding patterns.
4. Add or update relevant tests.
5. Run `dart format` on modified Dart files.
6. Run `dart analyze` and resolve introduced issues.
7. Run relevant unit and widget tests.
8. Run integration or database tests when infrastructure or critical workflows change.
9. Verify responsive behavior when UI layout changes.
10. Review the final diff for unrelated changes, secrets, generated-file mistakes, and incomplete work.
11. Update relevant documentation and progress records.
12. Report actual verification results and remaining limitations.

Use existing repository scripts and CI commands. Do not invent commands or assume a test suite exists without inspecting the project.

## 21.1 Verification Honesty

- Report exactly which checks were executed.
- Report failures and unresolved warnings.
- Identify tests that could not be run.
- Distinguish mocked verification from real backend verification.
- Distinguish local verification from remote and end-to-end verification.
- Never claim a successful build, test, deployment, or runtime check without evidence.

---

# 22. COMMON ANTI-PATTERNS

| Anti-Pattern | Required Alternative |
|---|---|
| Business logic inside widgets | Application or domain layer. |
| Direct Supabase/Drift access from screens | Repository and data-source boundaries. |
| Direct private feature imports | Shared contracts or application services. |
| Global mutable application state | Riverpod and explicit state ownership. |
| Raw database maps throughout the app | Typed DTOs and explicit mapping. |
| Client-only authorization | Backend grants, RLS, and trusted validation. |
| Client-calculated authoritative prices | Trusted backend calculation. |
| Multiple requests for atomic workflows | Backend transaction or trusted function. |
| Blind retry of payment/order creation | Idempotency and reconciliation. |
| Silent exception swallowing | Explicit error translation and diagnostics. |
| Arbitrary defaults for invalid data | Explicit validation and failure handling. |
| Unbounded collection loading | Pagination or incremental loading. |
| Unmanaged controllers and subscriptions | Correct lifecycle and disposal. |
| Hardcoded design values everywhere | Centralized design tokens. |
| Duplicated business rules | Shared domain/application logic. |
| Unnecessary abstraction layers | Simple, focused implementations. |
| Manual generated-file edits | Source changes and regeneration. |
| Unverified database/security changes | Migration, access, and behavior tests. |
| Unrelated large refactoring | Small, traceable changes. |

---

# 23. PRACTICAL IMPLEMENTATION CHECKLIST

Before considering a change ready, verify the relevant items.

### Architecture
- [ ] Correct feature and layer ownership.
- [ ] Dependencies follow the approved direction.
- [ ] No unnecessary cross-feature coupling.
- [ ] Existing project patterns are reused.

### Dart and Flutter
- [ ] Strong typing and null safety are preserved.
- [ ] Functions and classes have clear responsibilities.
- [ ] Widgets contain no infrastructure or complex business logic.
- [ ] Resources and asynchronous lifecycles are handled safely.
- [ ] Responsive and accessible behavior is maintained.

### Data and State
- [ ] Domain, DTO, and persistence responsibilities are clear.
- [ ] Mapping and serialization are explicit.
- [ ] Repository boundaries are respected.
- [ ] Riverpod state and lifecycle are appropriate.
- [ ] Offline behavior follows the feature contract.

### Backend and Security
- [ ] Server-side validation and authorization are enforced.
- [ ] RLS and grants match the intended access model.
- [ ] Transactions protect critical operations.
- [ ] Idempotency and concurrency are addressed where required.
- [ ] Secrets and sensitive information are protected.
- [ ] Storage and external integrations follow approved contracts.

### Quality
- [ ] Relevant tests are added or updated.
- [ ] Failure and boundary cases are covered.
- [ ] Formatting and static analysis are executed.
- [ ] Relevant integration checks are performed.
- [ ] Documentation and progress records are accurate.
- [ ] Unverified behavior and blockers are reported.

---

# 24. FINAL CODING PRINCIPLE

Write code that is correct, secure, strongly typed, maintainable, testable, and consistent with Lokara's approved architecture.

Follow:

- Feature Specifications for **what the application must do**.
- `ARCHITECTURE_CONTEXT.md` for **where responsibilities belong**.
- `CODE_STANDARDS.md` for **how code must be written and maintained**.
- `AI_WORKFLOW_RULES.md` for **how development work must be executed**.

Prefer the simplest complete implementation that preserves domain invariants, backend security, data consistency, responsive usability, and verifiable behavior.
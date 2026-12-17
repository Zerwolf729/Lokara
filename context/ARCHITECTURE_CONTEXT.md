# Architecture Context

## 1. Architecture Overview

Lokara uses a **Feature-First + Layered Architecture with a Hybrid Offline-First data strategy**.

The architecture separates presentation, application logic, domain rules, data access, and backend infrastructure. Each feature owns its functionality while following shared architectural conventions.

### Core Principles

- Feature-first organization for independent and maintainable modules.
- Layered separation of responsibilities.
- Supabase as the remote source of truth.
- Drift/SQLite for local persistence, caching, and pending operations.
- Riverpod for state management and dependency injection.
- GoRouter for navigation and route management.
- Backend-enforced authentication, authorization, and data security.
- Responsive and reusable Flutter UI components.
- Explicit separation between Buyer, Seller, and Admin experiences.

Do not introduce alternative architectural patterns without a documented technical decision.

## 2. Technology Stack

| Layer | Technology | Responsibility |
|---|---|---|
| Framework | Flutter + Dart | Cross-platform application development. |
| State Management | Riverpod | Application state and dependency injection. |
| Navigation | GoRouter | Routing, nested navigation, and access-aware navigation. |
| Backend | Supabase | Remote backend infrastructure. |
| Authentication | Supabase Auth | User authentication and session management. |
| Database | PostgreSQL (Supabase) | Remote relational data and source of truth. |
| Authorization | PostgreSQL RLS | Server-side data access control. |
| Backend Logic | Supabase Edge Functions | Server-side operations and integrations. |
| File Storage | Supabase Storage | Product images and other authorized assets. |
| Local Database | Drift + SQLite | Local persistence, caching, and pending operations. |
| Data Models | Freezed + JSON Serializable | Immutable models and serialization. |
| Charts | fl_chart | Dashboard and analytics visualization. |
| Formatting | intl | Localization, currency, date, and number formatting. |
| Identifiers | uuid | Unique identifiers where required. |

Use the versions and dependencies defined in the project's package configuration. Do not upgrade or replace core technologies without justification.

## 3. Project Structure and System Boundaries

The project follows a feature-first directory structure.

Each feature should contain only the layers and components required by its responsibilities.

Typical feature structure:

```text
lib/
├── app/
│   ├── app.dart
│   ├── router/
│   ├── theme/
│   └── shared/
│
├── core/
│   ├── constants/
│   ├── errors/
│   ├── network/
│   ├── database/
│   ├── services/
│   ├── utils/
│   └── widgets/
│
├── features/
│   ├── auth/
│   ├── home/
│   ├── catalog/
│   ├── search/
│   ├── product/
│   ├── cart/
│   ├── checkout/
│   ├── orders/
│   ├── reviews/
│   ├── notifications/
│   ├── buyer_profile/
│   ├── seller_dashboard/
│   ├── seller_products/
│   ├── seller_orders/
│   ├── seller_store/
│   └── admin/
│
└── main.dart
```

This is a logical architectural reference, not permission to restructure the existing project blindly. Always inspect the current repository before creating, moving, or renaming directories.

### Layer Responsibilities

#### Presentation Layer

Responsible for:
- Flutter screens and widgets.
- User interactions and input handling.
- Loading, success, empty, and error states.
- Responsive layouts and navigation presentation.
- Rendering state provided by the application layer.

Presentation must not directly contain database queries, authorization rules, or complex business logic.

#### Application Layer

Responsible for:
- Feature-specific workflows and use cases.
- Riverpod providers and application state.
- Coordinating repositories and domain operations.
- Managing UI-facing asynchronous operations.
- Handling application-level errors and state transitions.

Application logic must not bypass repository boundaries.

#### Domain Layer

Responsible for:
- Business entities and value objects.
- Business rules and validation.
- Domain-level contracts and repository interfaces.
- Rules independent of Flutter widgets or Supabase implementation details.

Keep business rules out of UI components and infrastructure-specific code.

#### Data Layer

Responsible for:
- Repository implementations.
- Remote and local data sources.
- Data models and serialization.
- Mapping between external data and domain entities.
- Cache management and synchronization.
- Database and storage access.

All data access must follow established repository and service boundaries.

## 4. Feature and Shared Infrastructure Boundaries

### Feature Modules

Each feature owns its screens, application logic, domain rules, and data access related to its responsibility.

Features may depend on shared core infrastructure and explicitly defined shared contracts.

Avoid direct dependencies between unrelated feature implementations. Cross-feature communication should use appropriate application services, shared domain contracts, or documented interfaces.

### Core Infrastructure

The `core` layer contains reusable infrastructure shared across features, such as:

- Supabase client configuration.
- Drift database initialization.
- Common error handling.
- Network and connectivity utilities.
- Shared services.
- Common formatting and validation utilities.
- Reusable application-level widgets and constants.

Do not place feature-specific business rules in `core` merely to make them accessible globally.

### Application Layer

The `app` layer owns application initialization and composition, including:

- Application entry configuration.
- Router setup.
- Theme and design system integration.
- Global application configuration.
- Root-level dependency composition.

## 5. Backend and Database Architecture

Supabase is Lokara's remote backend and authoritative source of truth.

### Supabase Responsibilities

- **Auth:** identity, authentication, and session management.
- **PostgreSQL:** persistent business data and relational integrity.
- **RLS:** authorization and row-level data access protection.
- **Edge Functions:** trusted server-side workflows and external integrations.
- **Storage:** product images and other authorized file assets.

### Database Rules

- PostgreSQL owns authoritative remote business records.
- Define relationships, constraints, indexes, and data types explicitly.
- Use migrations to manage schema changes.
- Maintain consistent ownership and relational integrity.
- Use transactions for operations that require atomic database changes.
- Avoid unnecessary duplication of authoritative data.
- Keep database access compatible with documented application contracts.

### Data Access Rules

- Features access remote data through repositories and designated data sources.
- Use Supabase client operations only within the appropriate data layer.
- Use Edge Functions for operations requiring trusted server-side execution.
- Do not expose service-role credentials in Flutter applications.
- Do not bypass RLS for convenience.
- Never rely on frontend validation as the only protection for sensitive operations.

## 6. Hybrid Offline-First Architecture

Lokara uses Supabase as the remote source of truth and Drift/SQLite as its local persistence layer.

### Responsibilities

**Supabase:**
- Authoritative business records.
- Cross-device data consistency.
- Server-side validation and authorization.
- Persistent remote data.

**Drift/SQLite:**
- Local cached data.
- Offline-readable application data where supported.
- Pending operations awaiting synchronization.
- Local persistence required by documented feature workflows.

### Data Flow

```text
Flutter UI
    |
    v
Riverpod / Application Logic
    |
    v
Repository
    |
    +----------------------+
    |                      |
    v                      v
Drift / SQLite         Supabase
Local Data             Remote Data
    |                      |
    v                      v
Cached State          Source of Truth
    |
    v
Pending Operations
    |
    v
Synchronization
    |
    v
Remote Validation and Persistence
```

### Synchronization Rules

- Use repositories to coordinate local and remote operations.
- Do not assume local writes are equivalent to successful remote writes.
- Track pending operations explicitly.
- Handle retryable and non-retryable failures appropriately.
- Prevent duplicate operations where idempotency is required.
- Handle conflicts according to documented feature-specific rules.
- Reconcile local state with confirmed remote results.
- Preserve pending operations when synchronization fails.
- Do not silently discard unsynchronized user changes.

The exact synchronization policy must follow the relevant feature specification. Do not invent conflict-resolution behavior or synchronization guarantees.

## 7. Authentication and Authorization

Supabase Auth manages user identity and authentication sessions.

Authorization must be enforced by the backend, especially through PostgreSQL RLS and trusted server-side operations.

### Application Roles

Lokara separates application experiences into three primary roles:

| Role | Primary Responsibility |
|---|---|
| Buyer | Browse products, manage cart, purchase products, and manage orders. |
| Seller | Manage stores, products, inventory, and customer orders. |
| Admin | Manage marketplace operations, users, moderation, and platform-level transactions. |

A user may have multiple authorized roles if supported by the account and role model.

### Authorization Rules

- Authentication identifies the current user.
- Authorization determines which resources and operations the user may access.
- Role checks in Flutter are for navigation and presentation, not the security boundary.
- RLS and trusted backend logic enforce actual access permissions.
- Users must not access another user's private data without explicit authorization.
- Seller operations must respect store ownership and membership rules.
- Admin operations must require explicitly granted administrative permissions.
- Privileged operations must never depend only on hidden UI elements or client-side role values.

### Session Handling

- Respect Supabase authentication session state.
- Handle expired sessions and sign-out correctly.
- Protect authenticated routes.
- Resolve the user's available roles before exposing role-specific navigation.
- Handle unauthorized and unauthenticated states explicitly.

Do not assume that every authenticated user is automatically a Seller or Admin.

## 8. Navigation and Application Shells

Buyer, Seller, and Admin have different workflows and navigation requirements.

Use separate navigation shells while sharing appropriate application infrastructure.

### Buyer Navigation

Recommended four primary tabs:

1. Home
2. Explore
3. Orders
4. Account

Cart and notifications may be accessible through dedicated app-bar actions rather than occupying primary navigation tabs.

### Seller Navigation

Recommended four primary tabs:

1. Dashboard
2. Orders
3. Products
4. Store

### Admin Navigation

Recommended four primary tabs for mobile administration:

1. Dashboard
2. Moderation
3. Transactions
4. Users

Admin may require a responsive web-oriented dashboard for complex management tasks.

### Navigation Rules

- Use GoRouter for route definitions and navigation.
- Use separate shell routes or equivalent navigation structures for each role.
- Preserve independent navigation stacks where appropriate.
- Protect routes according to authentication and authorization requirements.
- Do not duplicate entire application infrastructure for each role.
- Keep role-specific screens and workflows separated.
- Allow role switching only when the user has the required permissions.

The navigation arrangement is a product-level baseline. Detailed routes and screen behavior must follow `UI_CONTEXT.md` and the relevant feature specifications.

## 9. Storage and Media Architecture

Supabase Storage manages remote file assets.

Product images are stored in the designated product image bucket according to the project's storage configuration.

### Storage Rules

- Validate image format, file size, and upload requirements.
- Use the documented supported MIME types.
- Apply appropriate image compression and resizing.
- Use consistent object naming and ownership conventions.
- Keep private assets protected by storage policies.
- Use authorized access or signed URLs where required.
- Handle upload, update, and deletion failures explicitly.
- Avoid storing unnecessary image binaries directly in PostgreSQL records.

Store file references and related metadata in the appropriate database records.

The exact bucket names, file paths, access policies, and image constraints must follow the existing Supabase configuration and documented specifications.

## 10. External Services and Integrations

External integrations must use the appropriate trusted boundary.

Use:
- Flutter-side integrations only for operations safe to perform from the client.
- Supabase Edge Functions for trusted server-side operations.
- Database functions or transactions for database-level operations requiring atomicity.
- External service adapters to isolate provider-specific implementation details.

Never expose private API keys, service-role keys, or other privileged credentials in the application.

External service failures must be handled without corrupting authoritative application data.

Provider-specific contracts, payment workflows, delivery integrations, and other external dependencies must be documented before implementation.

## 11. UI and Responsive Architecture

Flutter presentation must follow `UI_CONTEXT.md` and `CODE_STANDARDS.md`.

### UI Principles

- Responsive across supported screen sizes.
- Consistent design tokens, typography, spacing, and components.
- Reusable widgets for repeated interface patterns.
- Clear navigation and interaction feedback.
- Appropriate loading, empty, error, and success states.
- Accessible controls and readable content.
- Separation of presentation from business logic.

Use shared design-system components where appropriate, while keeping feature-specific UI within its feature module.

Do not modify foundational or generated components unnecessarily.

## 12. Architecture Invariants

The following rules must remain true unless an explicit architectural decision changes them:

1. Supabase PostgreSQL is the authoritative remote source of truth.
2. Drift/SQLite provides local persistence, caching, and pending-operation support.
3. Remote and local data access must follow repository boundaries.
4. UI components must not contain complex business or persistence logic.
5. Riverpod manages application state and dependency injection.
6. GoRouter manages application navigation and protected routes.
7. Authentication and authorization must be enforced by trusted backend mechanisms.
8. RLS must protect user-owned and role-restricted data.
9. Privileged credentials must never be exposed in the Flutter client.
10. Buyer, Seller, and Admin experiences must maintain clear role and workflow boundaries.
11. Synchronization must not silently lose pending user operations.
12. Database schema changes must be managed through versioned migrations.
13. External integrations must respect trusted execution boundaries.
14. Generated files must be maintained through their source definitions and generation tools.
15. Architecture changes must remain documented and consistent across context files.

## 13. Architecture Change Rules

Any significant architecture change requires:

1. Reviewing the existing implementation and affected dependencies.
2. Identifying the reason and expected benefits.
3. Checking compatibility with current features and stored data.
4. Documenting the decision and its trade-offs.
5. Updating this file and other affected context documentation.
6. Updating `PROGRESS_TRACKER.md` when implementation progress or outstanding work changes.
7. Verifying that existing architecture invariants remain satisfied.

Do not introduce new frameworks, database technologies, state-management systems, navigation systems, or architectural patterns without explicit justification.

---

**Core Principle:** Keep Lokara modular, secure, maintainable, and responsive. Preserve clear boundaries between features, application layers, local persistence, and trusted backend services. Supabase remains the remote source of truth, while Flutter and Drift provide the user-facing and offline-capable application experience.
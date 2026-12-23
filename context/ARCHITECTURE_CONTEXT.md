# ARCHITECTURE CONTEXT

**Project:** Lokara  
**Document:** Architecture Foundation and Technical Direction  
**Status:** Architecture Baseline  
**Primary Stack:** Flutter, Dart, Riverpod, GoRouter, Supabase, PostgreSQL, Drift, SQLite  
**Architecture Style:** Feature-First, Layered, Modular Monolith, Hybrid Offline-First

---

# 1. PURPOSE AND ARCHITECTURAL AUTHORITY

## 1.1 Purpose

This document defines Lokara's architecture, technology responsibilities, system boundaries, data ownership, dependency rules, and architectural invariants.

It serves as the technical foundation for developers and AI coding agents.

The architecture must remain:

- Maintainable and modular.
- Secure by default.
- Consistent with approved business requirements.
- Testable and reliable.
- Responsive across supported platforms.
- Capable of offline access where business rules permit.
- Extensible without unnecessary complexity.

## 1.2 Documentation Responsibilities

| Document | Responsibility |
|---|---|
| `PROJECT_OVERVIEW.md` | Product identity, objectives, scope, and users. |
| `ARCHITECTURE_CONTEXT.md` | Architecture, system boundaries, and technical direction. |
| `CODE_STANDARDS.md` | Coding conventions and implementation standards. |
| `AGENTS.md` | AI agent instructions, tools, plugins, and MCP workflows. |
| `AI_WORKFLOW_RULES.md` | Development execution and collaboration workflow. |
| `PROJECT_GUIDANCE.md` | Operational instructions, issues, decisions, and resolutions. |
| `PROGRESS_TRACKER.md` | Actual implementation status, verification, and outstanding work. |
| `UI_CONTEXT.md` | Visual identity and UI/UX design direction. |
| `context/specs-feature/` | Authoritative product and technical specifications. |

This document defines general architectural rules. Detailed business behavior, database contracts, UI requirements, and acceptance criteria belong in their respective specifications.

Do not duplicate complete feature specifications here.

When documents conflict, follow the approved source-of-truth hierarchy and decision process. Never silently change an approved requirement.

## 1.3 Research Principles

Architecture research may use Shopee, Tokopedia, official Flutter documentation, Supabase documentation, and other reliable technical sources.

Apply these rules:

- Adopt useful architectural principles, not proprietary implementations.
- Do not copy private APIs, internal schemas, or proprietary code.
- Distinguish verified evidence from assumptions.
- Evaluate every pattern against Lokara's requirements.
- Do not introduce another framework, microservices, or unnecessary infrastructure merely because competitors use them.
- Document important assumptions and unresolved architectural decisions.

---

# 2. APPROVED ARCHITECTURE

## 2.1 Architecture Style

Lokara uses:

**Feature-First + Layered Architecture + Modular Monolith + Hybrid Offline-First Data Architecture.**

Responsibilities:

- Feature-First organizes code by business capability.
- Layered Architecture separates presentation, application, domain, and data responsibilities.
- Modular Monolith maintains explicit feature boundaries within one primary application and backend project.
- Hybrid Offline-First combines Supabase remote data with Drift local persistence.

## 2.2 Architectural Goals

The architecture must support:

1. Clear separation of responsibilities.
2. Independent feature development.
3. Controlled dependencies and reusable infrastructure.
4. Secure backend-enforced authorization.
5. Reliable data and transaction consistency.
6. Testable business logic.
7. Responsive user interfaces.
8. Offline access where permitted.
9. Predictable error handling and recovery.
10. Future expansion without premature complexity.

## 2.3 Modular Monolith

Lokara is not a microservices system.

The approved baseline consists of:

- One primary Flutter application.
- One primary Supabase backend project for the approved environment.
- One PostgreSQL relational database.
- Explicit feature and domain boundaries.
- Shared infrastructure with controlled dependencies.
- PostgreSQL functions and Supabase Edge Functions for appropriate server-side operations.

Do not create additional backend applications, microservices, databases, message brokers, or distributed infrastructure without an approved architectural decision.

A modular monolith must remain internally modular even when deployed as one application and backend platform.

## 2.4 High-Level Architecture

```text
                    FLUTTER APPLICATION
                            |
                            v
                   PRESENTATION LAYER
                  Screens / Widgets / UI
                            |
                            v
                   APPLICATION LAYER
                Riverpod / Use Cases / Flows
                            |
                            v
                     DOMAIN LAYER
                Entities / Rules / Contracts
                            |
                            v
                      DATA LAYER
                 Repositories / Mappers
                            |
                  +---------+---------+
                  |                   |
                  v                   v
             LOCAL SOURCE        REMOTE SOURCE
              Drift/SQLite       Supabase Client
                  |                   |
                  v                   v
             Local Cache        Supabase Backend
             Pending Ops              |
                             +---------+---------+
                             |         |         |
                             v         v         v
                         PostgreSQL  Edge      Storage
                           + RLS   Functions   Buckets
```

This diagram describes logical responsibilities. It does not require a separate package or class for every component.

---

# 3. TECHNOLOGY STACK AND RESPONSIBILITIES

Use the versions defined in the current project configuration and lockfiles.

| Technology | Responsibility |
|---|---|
| Flutter | Cross-platform UI and rendering. |
| Dart | Application programming language. |
| Riverpod | State management, dependency injection, and reactive state. |
| GoRouter | Navigation, route hierarchy, and redirects. |
| Supabase Auth | Authentication and session management. |
| PostgreSQL | Authoritative relational data and transactions. |
| PostgreSQL RLS | Row-level authorization. |
| PostgreSQL Functions / RPC | Atomic and data-intensive database operations. |
| Supabase Edge Functions | Trusted server-side workflows and external integrations. |
| Supabase Storage | Authorized media and file storage. |
| Drift | Type-safe local database access and persistence. |
| SQLite | Local relational database engine. |
| Freezed | Immutable models and supported union patterns. |
| JSON Serializable | Serialization and deserialization. |
| fl_chart | Charts and data visualization. |
| intl | Currency, date, number, and localization formatting. |
| uuid | Stable identifiers where required. |

### Technology Rules

- Reuse the existing stack before introducing another package.
- Prefer stable, maintained dependencies.
- Avoid multiple packages with overlapping responsibilities.
- Check Flutter Web and target-platform compatibility.
- Consider application size, startup time, memory, and maintenance cost.
- Keep generated files synchronized with their source definitions.
- Do not replace core technologies without compatibility analysis and required approval.

---

# 4. FEATURE-FIRST PROJECT ORGANIZATION

## 4.1 Application Structure

Organize code by business feature first, then by responsibility.

Illustrative structure:

```text
lib/
├── app/
│   ├── bootstrap/
│   ├── router/
│   ├── theme/
│   └── configuration/
│
├── core/
│   ├── constants/
│   ├── errors/
│   ├── network/
│   ├── database/
│   ├── storage/
│   ├── services/
│   ├── synchronization/
│   ├── localization/
│   ├── utils/
│   └── widgets/
│
├── features/
│   ├── auth/
│   ├── account/
│   ├── home/
│   ├── discovery/
│   ├── search/
│   ├── catalog/
│   ├── product/
│   ├── wishlist/
│   ├── cart/
│   ├── checkout/
│   ├── payment/
│   ├── orders/
│   ├── fulfillment/
│   ├── returns/
│   ├── reviews/
│   ├── notifications/
│   ├── buyer_profile/
│   ├── seller_dashboard/
│   ├── seller_store/
│   ├── seller_products/
│   ├── seller_inventory/
│   ├── seller_orders/
│   └── admin/
│
└── main.dart
```

This is a logical reference, not permission to restructure the existing repository blindly.

Inspect the actual codebase before creating, moving, or renaming directories.

Do not create empty folders or unnecessary abstractions just to match this example.

## 4.2 Typical Feature Structure

```text
example_feature/
├── presentation/
│   ├── screens/
│   ├── widgets/
│   └── providers/
│
├── application/
│   ├── controllers/
│   ├── view_models/
│   └── use_cases/
│
├── domain/
│   ├── entities/
│   ├── value_objects/
│   ├── repositories/
│   └── services/
│
└── data/
    ├── models/
    ├── repositories/
    ├── datasources/
    │   ├── local/
    │   └── remote/
    └── mappers/
```

Adapt the structure to actual feature complexity. A simple feature does not need every directory.

Reuse existing contracts and implementations when appropriate, but do not merge unrelated business responsibilities.

---

# 5. LAYER RESPONSIBILITIES AND DEPENDENCY RULES

## 5.1 Presentation

Responsible for:

- Flutter screens and widgets.
- Rendering application state.
- User input and interaction.
- Form presentation and validation feedback.
- Responsive layouts and navigation presentation.
- Loading, empty, success, and error states.
- Accessibility and interaction feedback.

Presentation must not:

- Execute direct Supabase queries.
- Access Drift tables directly.
- Implement backend authorization.
- Contain complex business rules.
- Execute transaction-sensitive operations.
- Duplicate repository or application logic.
- Treat unconfirmed remote operations as successful.

Keep widgets focused, composable, and reusable where reuse is meaningful.

## 5.2 Application

Responsible for:

- Feature workflows and use cases.
- Riverpod providers and controllers.
- ViewModels or equivalent presentation-facing logic.
- Coordinating repositories and application services.
- Managing asynchronous operations.
- Handling application-level state transitions.

The application layer must not bypass repository boundaries or duplicate domain rules.

## 5.3 Domain

Responsible for:

- Business entities and value objects.
- Business rules and invariants.
- Domain validation.
- Repository interfaces.
- Domain-specific service contracts.

The domain layer must remain independent of Flutter UI, Supabase SDK details, Drift implementation, GoRouter, and presentation-specific state classes.

Create abstractions only when they represent meaningful domain responsibilities.

## 5.4 Data

Responsible for:

- Repository implementations.
- Local and remote data sources.
- DTOs and serialization.
- Mapping persistence models to domain entities.
- Query execution and cache management.
- Synchronization and error normalization.
- Coordinating local and remote persistence.

Only appropriate data components may directly access Supabase or Drift.

## 5.5 Core and App

`core/` contains shared technical infrastructure, such as database initialization, Supabase configuration, synchronization, storage services, logging, and common utilities.

Do not place feature-specific business rules in `core/`.

`app/` owns application bootstrap, dependency initialization, root navigation, theme integration, environment configuration, and application lifecycle integration.

Do not place feature workflows in bootstrap code.

## 5.6 Dependency Direction

```text
Presentation
     |
     v
Application
     |
     v
Domain Contracts
     ^
     |
Data Implementations
     |
     v
Infrastructure / Data Sources
```

Rules:

1. Presentation uses application-facing contracts.
2. Application coordinates domain contracts and repository interfaces.
3. Data implements repository interfaces.
4. Domain must not depend on infrastructure implementations.
5. Infrastructure must not depend on presentation.
6. Features must not access unrelated feature internals directly.
7. Shared dependencies must use deliberate interfaces.
8. Use the established Riverpod dependency-injection approach.

Avoid circular imports and hidden cross-feature dependencies.

---

# 6. BUSINESS DOMAINS AND FEATURE BOUNDARIES

## 6.1 Domain Responsibilities

| Domain | Responsibility |
|---|---|
| Identity and Access | User identity, profiles, capabilities, and permissions. |
| Store Management | Store ownership, membership, verification, and settings. |
| Catalog | Categories, products, variants, and media. |
| Inventory | Stock, reservations, and stock movements. |
| Location | Addresses, store locations, and service areas. |
| Favorites | Buyer wishlist and saved products. |
| Cart | Temporary buyer purchase selection. |
| Checkout | Purchase validation and order preparation. |
| Order Management | Orders, purchased items, and order lifecycle. |
| Payment | Payment attempts, confirmation, and provider events. |
| Fulfillment | Shipping, shipment records, and tracking. |
| Returns and Refunds | Return eligibility, inspection, and refund lifecycle. |
| Reviews | Verified-purchase feedback. |
| Discounts | Approved discounts and promotion rules. |
| Notifications | User-facing event notifications. |
| Administration | Moderation and privileged platform operations. |

These are conceptual boundaries. They do not require one Flutter package, database schema, or table for every domain.

Follow the approved Domain Data Model and Database Backend specifications.

## 6.2 Aggregate Boundaries

| Aggregate | Root | Responsibility |
|---|---|---|
| User | User | Account identity and profile lifecycle. |
| Store | Store | Ownership, verification, and settings. |
| Catalog Product | Product | Product details, variants, and media. |
| Inventory | InventoryBalance / ProductVariant | Stock and reservation consistency. |
| Cart | Cart | Temporary purchase selection. |
| Checkout | CheckoutSession | Validated purchase preparation. |
| Order | Order | Commercial transaction snapshot. |
| Payment | Payment | Payment lifecycle and provider references. |
| Fulfillment | Shipment | Delivery lifecycle. |
| Return | ReturnRequest | Return eligibility and inspection. |
| Review | Review | Verified-purchase feedback. |
| Moderation | ModerationCase | Administrative decisions. |

An aggregate is a consistency boundary, not a separate service or deployment unit.

## 6.3 Aggregate Protection

Cross-aggregate changes must use explicit operations or trusted backend workflows.

Examples:

- Product updates must not rewrite historical OrderItems.
- Payment callbacks must not change product prices.
- Shipment updates must not independently confirm payments.
- Reviews must not change order fulfillment status.
- Cart operations must not bypass checkout validation.
- Inventory changes must follow inventory consistency rules.
- Administrative actions must be authorized and auditable.

Features may communicate through shared contracts, repository interfaces, application use cases, explicit services, and approved backend operations.

Do not directly access another feature's private widgets, providers, or data sources.

---

# 7. IDENTITY AND AUTHORIZATION ARCHITECTURE

## 7.1 Account Capabilities

One Lokara account may act as both Buyer and Seller.

Buyer and Seller are capabilities, not mutually exclusive account identities.

Admin is a platform-level privilege granted through trusted administrative authorization.

| Capability | Responsibility |
|---|---|
| Buyer | Browse products, manage wishlist and cart, purchase products, and manage personal orders. |
| Seller | Manage authorized stores, products, inventory, and customer orders. |
| Admin | Perform authorized platform moderation and privileged operations. |

The approved MVP supports one primary active Store per Seller.

A user's active application experience may change without changing the authenticated identity.

## 7.2 Authentication vs Authorization

- Authentication identifies the current user.
- Authorization determines which resources and operations the user may access.

Supabase Auth handles identity and sessions.

PostgreSQL grants, RLS, and trusted backend operations enforce actual data access.

Flutter role checks are for navigation and user experience only. They are never the security boundary.

## 7.3 Authorization Invariants

- Never trust a client-supplied `user_id` as proof of ownership.
- Never trust a client-supplied role or permission.
- Never derive Admin access from editable profile data.
- Validate Store ownership or authorized membership for Seller operations.
- Suspended or unauthorized accounts must not retain privileged access.
- Sensitive administrative operations require trusted server-side authorization.
- Unauthorized access must fail safely.
- Route protection must never replace backend authorization.

---

# 8. SUPABASE BACKEND ARCHITECTURE

## 8.1 Component Responsibilities

| Component | Responsibility |
|---|---|
| Supabase Auth | Authentication and session management. |
| PostgreSQL | Authoritative relational data and transactions. |
| RLS | Row-level authorization. |
| Grants and Constraints | Privilege control and data integrity. |
| PostgreSQL Functions / RPC | Atomic and data-intensive operations. |
| Triggers | Controlled database-side reactions. |
| Edge Functions | Trusted application workflows and external integrations. |
| Storage | Authorized media and file storage. |

## 8.2 PostgreSQL as Remote Source of Truth

PostgreSQL owns authoritative synchronized business records.

Use it for:

- Relational integrity and foreign keys.
- Unique and check constraints.
- Transactional operations.
- Inventory and reservation consistency.
- Order and payment consistency.
- Server-side validation.
- Auditable state transitions.

Client validation improves usability but never replaces backend validation.

## 8.3 Grants and RLS

Grants and RLS work together:

- Grants determine whether a database role may perform an operation.
- RLS determines which rows that role may access or modify.

Rules:

1. Review exposed tables and schemas.
2. Enable RLS where required.
3. Grant only necessary privileges.
4. Define explicit policies for required operations.
5. Test permitted and denied access.
6. Test using realistic user identities.
7. Review SECURITY DEFINER ownership, `search_path`, and execution grants.
8. Protect sensitive operations and columns.
9. Never treat an administrator query as proof of correct user authorization.
10. Never bypass RLS merely to simplify frontend development.

Policies must reflect actual ownership, membership, and business requirements. Do not create permissive policies simply to make a screen work.

## 8.4 PostgreSQL Functions vs Edge Functions

Use PostgreSQL functions / RPC for:

- Atomic database operations.
- Inventory reservation and release.
- Transaction-sensitive checkout operations.
- Order state transitions.
- Data-intensive operations requiring database transactions.

Use Supabase Edge Functions for:

- External payment provider communication.
- Payment webhook processing.
- Third-party API integrations.
- Operations requiring protected secrets.
- Trusted orchestration across external systems.

Edge Functions may call PostgreSQL functions when database atomicity is required.

Do not move database-only operations to Edge Functions without justification or use PostgreSQL functions as a substitute for external HTTP integration.

## 8.5 Transactions and Concurrency

Inventory and financial operations require trusted server-side consistency.

Use database transactions, appropriate row locking, constraints, and idempotency.

Critical guarantees include:

- No inventory overselling.
- No duplicate orders from repeated checkout requests.
- No repeated financial effects from duplicate payment webhooks.
- No invalid order transitions.
- No duplicate reservation release.
- No silent overwriting of critical concurrent updates.

Avoid read-then-write sequences that assume records cannot change concurrently.

Detailed SQL, RPC, and transaction contracts belong in `03_DATABASE_BACKEND.md`.

---

# 9. HYBRID OFFLINE-FIRST DATA ARCHITECTURE

## 9.1 Data Ownership

Lokara uses:

- **Supabase PostgreSQL:** authoritative remote source of truth.
- **Drift/SQLite:** local persistence, cache, and approved pending operations.

Repositories coordinate both sources and expose application-facing contracts.

The UI must not independently decide which database is authoritative.

## 9.2 Local Database Responsibilities

Drift/SQLite may support:

- Cached catalog and product data.
- Previously loaded store information.
- Local preferences where appropriate.
- Cached order information.
- Offline-readable data.
- Approved local drafts.
- Pending operations.
- Synchronization metadata and local processing state.

Not every feature must support offline writes. Offline behavior must follow business risk and feature specifications.

## 9.3 Remote Database Responsibilities

Supabase remains authoritative for:

- User identity and permissions.
- Store ownership and membership.
- Product publication and moderation status.
- Inventory balances and reservations.
- Checkout validation and order creation.
- Payment confirmation.
- Shipment, return, and refund lifecycle.
- Administrative operations.
- Other shared business records.

A local copy must never automatically override a confirmed remote state.

## 9.4 Read Strategy

For features supporting offline reads:

```text
UI
 |
 v
Application
 |
 v
Repository
 |
 +-------------------+
 |                   |
 v                   v
Drift Cache        Supabase
 |                   |
 +---------+---------+
           |
           v
    Application State
           |
           v
          UI
```

Recommended behavior:

1. Load usable cached data when available.
2. Indicate data freshness where appropriate.
3. Fetch remote updates when connected.
4. Validate and map remote responses.
5. Update local persistence after successful retrieval.
6. Notify application state.
7. Preserve usable cached data when remote retrieval fails.

An empty result and a network failure are different states. Never silently represent a failed request as successful empty data.

## 9.5 Write and Synchronization Strategy

Only approved offline-capable operations may use local pending writes.

```text
User Action
    |
    v
Application / Use Case
    |
    v
Repository
    |
    v
Local Transaction
    |
    v
Pending Operation / Outbox
    |
    v
Synchronization Worker
    |
    v
Remote Validation
    |
    v
Remote Persistence
    |
    v
Remote Acknowledgement
    |
    v
Local Reconciliation
```

Rules:

- Create local data and its pending operation atomically when required.
- Use stable operation identifiers.
- Keep pending operations until remote acknowledgement.
- Retry transient failures with bounded exponential backoff and jitter.
- Do not retry permanent validation or authorization failures indefinitely.
- Reconcile local state using confirmed server responses.
- Prevent duplicate effects through server-side idempotency.
- Preserve diagnostic information for failed synchronization.
- Revalidate ownership and business rules on the server.

A local operation is a request, not proof that the server accepted it.

## 9.6 Pending Operations and Conflict Resolution

Pending-operation records should contain only necessary metadata, such as:

- Operation ID.
- Owner context where appropriate.
- Aggregate type and identifier.
- Operation type.
- Payload or local data reference.
- Payload schema version.
- Creation timestamp.
- Attempt count and next retry time.
- Processing status.
- Last error classification.

Do not store secrets or unnecessary sensitive data in synchronization payloads.

Do not use one universal conflict policy.

Examples:

- Non-critical profile fields may use an approved last-write-wins policy.
- Product changes may require version checks.
- Inventory requires atomic server-side updates.
- Order transitions must follow the canonical lifecycle.
- Payment events must be idempotent.
- Financial snapshots must not be silently rewritten.
- Pending operations must not be discarded because another device changed the same record.

Define conflict policies in the relevant feature specifications.

## 9.7 Online/Server-Authoritative Operations

Unless an approved specification defines a safe alternative, require online server confirmation for:

- Checkout confirmation.
- Inventory reservation.
- Order creation.
- Payment initiation and confirmation.
- Refund processing.
- Sensitive account or authorization changes.
- Administrative operations.
- Other transaction-sensitive transitions.

A cached cart or local draft is not a completed purchase.

Never display confirmed payment or order status based only on a local optimistic update.

---

# 10. APPLICATION STATE AND NAVIGATION

## 10.1 Riverpod

Riverpod is the established system for:

- Dependency injection.
- Repository exposure.
- Application and feature state.
- Asynchronous data loading.
- Reactive UI updates.
- Feature controllers.
- Shared session state where appropriate.

Do not introduce another global state-management framework.

### State Categories

| State | Examples |
|---|---|
| Ephemeral UI | Expanded panel, selected tab, dialog visibility. |
| Form | Input values, validation, submission state. |
| Application | Current user and active capabilities. |
| Feature | Product list, cart, orders, seller dashboard. |
| Local Persistent | Cached data and pending operations. |
| Remote | Confirmed records and server-owned lifecycle states. |

Rules:

- Keep providers focused.
- Prefer derived state over duplicated mutable state.
- Handle loading, data, and error states explicitly.
- Avoid unnecessary global providers.
- Avoid cross-feature provider dependencies.
- Dispose resources and subscriptions correctly.
- Do not use providers as substitutes for repository or domain boundaries.
- Do not persist temporary UI state without a real requirement.

After a shared-data operation, update or invalidate affected providers through the established application workflow. Preserve pending and error states when remote confirmation is unavailable.

## 10.2 GoRouter

GoRouter manages:

- Route definitions and nested navigation.
- Shell routes.
- Deep links where supported.
- Authentication-aware navigation.
- Capability-aware navigation presentation.
- Redirects for protected screens.

Do not implement business authorization inside route configuration.

## 10.3 Application Experiences

Lokara provides Buyer, Seller, and Admin experiences within one application.

Navigation baselines:

**Buyer**
1. Home
2. Explore
3. Orders
4. Account

Cart and notifications may use dedicated app-bar actions.

**Seller**
1. Dashboard
2. Orders
3. Products
4. Store

**Admin**
1. Dashboard
2. Moderation
3. Transactions
4. Users

Admin may require a more comprehensive responsive web dashboard.

Detailed screens and navigation behavior belong in `UI_CONTEXT.md` and feature specifications.

## 10.4 Capability Switching

A user with Buyer and Seller capabilities may switch the active application experience without changing the authenticated identity.

Rules:

- Preserve the same session.
- Verify the required capability before entering the destination shell.
- Never grant capabilities through the UI.
- Store access must be validated independently.
- Revalidate sensitive permissions through the backend.
- Do not duplicate authentication state between shells.

Use independent navigation stacks when required by the UX, without unnecessary router complexity.

---

# 11. STORAGE AND MEDIA ARCHITECTURE

## 11.1 Supabase Storage

Supabase Storage manages product images and other authorized media.

Follow the approved bucket names, path conventions, MIME types, file limits, and policies in `03_DATABASE_BACKEND.md`.

## 11.2 Media Processing

The application should:

1. Validate file type and size.
2. Decode supported formats safely.
3. Resize images where appropriate.
4. Compress images while preserving suitable quality.
5. Upload to the correct authorized path.
6. Store file references and metadata in PostgreSQL.
7. Handle failures and cleanup safely.

Avoid storing unnecessary binary image data directly in relational database rows.

## 11.3 Storage Security

- Never treat a client-supplied object path as proof of ownership.
- Validate related Store, Product, Order, or Review ownership where relevant.
- Enforce access through Storage policies and trusted backend validation.
- Protect private assets.
- Use authorized access or signed URLs when required.
- Never expose privileged storage credentials in Flutter.
- Define update and deletion permissions explicitly.
- Prevent orphaned objects through safe cleanup workflows.

An authenticated session does not automatically grant access to every Storage object.

---

# 12. EXTERNAL INTEGRATION ARCHITECTURE

## 12.1 Integration Boundaries

External integrations must be isolated behind explicit interfaces.

Use:

- Flutter for operations safe to execute from an untrusted client.
- PostgreSQL functions for atomic database operations.
- Edge Functions for trusted external workflows.
- Provider adapters to isolate provider-specific behavior.

The rest of the application must not depend on external provider implementation details.

## 12.2 Payment

The approved MVP payment scope is:

- Midtrans Snap Sandbox only.
- Mock payment providers for automated tests.
- Server-side payment initiation and verification.
- Trusted webhook processing.
- Idempotent payment event handling.

Production payment integration is outside the approved scope.

Never expose Midtrans server keys or privileged credentials in Flutter.

A client redirect or browser success page is not proof of payment.

Provider adapters should isolate:

- Payment request creation.
- Provider response mapping.
- Signature verification.
- Webhook normalization.
- Provider status mapping.
- Error classification.

Keep internal Payment states separate from external provider statuses.

Detailed payment contracts belong in the relevant feature and backend specifications.

## 12.3 Shipping and Fulfillment

The approved MVP supports:

- Seller-defined flat-rate shipping.
- Manual shipment tracking.
- Local pickup.

Do not introduce courier APIs or external delivery providers without an approved product and architectural decision.

## 12.4 Integration Reliability

External service failures must not corrupt authoritative business data.

Use:

- Explicit timeouts.
- Error classification.
- Safe retry policies.
- Idempotency.
- Structured logging.
- Provider response validation.
- Reconciliation where necessary.

Never convert provider failures into successful business operations.

---

# 13. BUSINESS WORKFLOWS AND TRANSACTION BOUNDARIES

## 13.1 Workflow Ownership

| Workflow | Responsibility |
|---|---|
| Authentication | Identity and session management. |
| Store Onboarding | Store ownership and verification. |
| Product Publication | Catalog validation and moderation. |
| Inventory | Stock and reservation consistency. |
| Cart | Temporary purchase selection. |
| Checkout | Server-side purchase validation. |
| Order | Commercial transaction snapshot and lifecycle. |
| Payment | Provider communication and confirmation. |
| Fulfillment | Shipment and delivery lifecycle. |
| Return | Return eligibility and inspection. |
| Refund | Refund amount and payment reversal. |
| Review | Verified-purchase feedback. |
| Administration | Moderation and privileged operations. |

## 13.2 Checkout Boundary

Checkout is a critical transaction boundary.

The client may prepare a request, but the backend must validate authoritative data, including:

- Product and variant availability.
- Current price.
- Store status.
- Purchase quantity.
- Inventory availability.
- Buyer address.
- Shipping eligibility.
- Applicable discounts.
- Other approved checkout constraints.

Never trust client-supplied totals, prices, or stock quantities.

The detailed checkout and order creation sequence belongs in feature specifications.

## 13.3 Order and Payment Separation

Order fulfillment state and payment state are independent.

Do not combine them into one status field.

For example:

- Payment may be pending while an order awaits payment.
- Payment may succeed while an order is being prepared.
- A shipment may be delivered while a return is pending.
- A refund may have its own processing state.

Every transition must follow its approved state machine.

## 13.4 Idempotency

Enforce idempotency at the appropriate trusted backend boundary for operations where repeated requests could create duplicate effects.

Examples:

- Checkout submission.
- Order creation.
- Payment initiation.
- Payment webhook processing.
- Inventory reservation and release.
- Refund requests.
- Other financial or transaction-sensitive operations.

A frontend button lock is not sufficient.

---

# 14. ERROR HANDLING, OBSERVABILITY, AND RELIABILITY

## 14.1 Error Categories

Normalize errors into meaningful categories:

- Validation.
- Authentication.
- Authorization.
- Network.
- Timeout.
- Database constraint.
- Conflict.
- External provider.
- Storage.
- Synchronization.
- Unexpected internal error.

Do not expose raw database internals, credentials, or sensitive provider responses to users.

## 14.2 Error Propagation

- Do not swallow exceptions.
- Do not return empty data when a request failed.
- Preserve original causes for diagnostics.
- Provide actionable user-facing messages.
- Retry only appropriate transient failures.
- Avoid retrying permanent validation and authorization failures.
- Preserve pending local operations when synchronization fails.

## 14.3 Logging and Reliability

Use structured logs for meaningful application and backend events.

Useful fields include operation/correlation ID, feature, operation type, error category, retry count, and execution duration.

Never log passwords, access tokens, refresh tokens, secret API keys, payment credentials, or unnecessary sensitive personal information.

Critical failure behavior must be predictable:

- Failed payment verification must not mark an order as paid.
- Failed stock reservation must not create a purchasable order.
- Failed upload must not leave a product pointing to a nonexistent image.
- Failed synchronization must not discard pending user data.
- Duplicate webhook delivery must not repeat payment effects.

---

# 15. RESPONSIVE UI AND PERFORMANCE

## 15.1 Responsive Design

Follow the approved breakpoints:

| Layout | Width |
|---|---|
| Compact | Below 600 px |
| Medium | 600–839 px |
| Expanded | 840 px and above |

Support all approved layouts, not only one mobile screen size.

Follow `UI_CONTEXT.md` for the Harbor Estuary palette, typography, spacing, components, navigation, and interaction states.

Use shared design tokens and reusable components. Do not duplicate foundational styles across features.

## 15.2 Required UI States

Major screens must handle applicable:

- Initial loading and refreshing.
- Successful content.
- Empty data and no search results.
- Network unavailable.
- Cached or stale content.
- Validation errors.
- Authorization failures.
- Retryable failures.
- Pending synchronization.

Never use fabricated business data to conceal a failed request.

## 15.3 Performance

Prefer:

- Lazy loading and pagination for large datasets.
- Efficient image sizing and caching.
- Minimal unnecessary widget rebuilds.
- Appropriate provider scoping.
- Database-side filtering and sorting.
- Responsive layout composition.
- Efficient asynchronous processing.

Avoid loading entire catalogs or transaction histories into memory without justification.

---

# 16. TESTABILITY AND ARCHITECTURAL VERIFICATION

Test architectural boundaries independently and through integrated workflows.

| Layer | Verification Focus |
|---|---|
| Presentation | Widget behavior, responsive states, and interactions. |
| Application | Workflow orchestration and state transitions. |
| Domain | Business rules and validation. |
| Repository | Local/remote coordination and mapping. |
| Data Source | Database, API, and Storage interactions. |
| Backend | SQL functions, constraints, RLS, grants, and Edge Functions. |
| Integration | Complete cross-layer workflows. |

Use fakes, stubs, and mocks at appropriate boundaries.

Examples:

- Fake repositories for presentation tests.
- Mock external providers for payment tests.
- Test database fixtures for repository tests.
- Controlled network failures for synchronization tests.

Mocks are not proof that a real integration works.

Prioritize verification of:

- Cross-account authorization.
- Store ownership and membership.
- RLS allow/deny behavior.
- Inventory concurrency.
- Checkout idempotency.
- Payment signature and webhook validation.
- Duplicate payment events.
- Order lifecycle validation.
- Reservation release.
- Storage ownership.
- Offline operation preservation.
- Synchronization retries and conflicts.
- Responsive UI behavior.

A feature is not verified merely because it compiles, renders, or passes tests using only mocked dependencies.

Use appropriate unit, widget, integration, backend, and runtime evidence. Record blocked verification and accepted platform limitations explicitly.

---

# 17. ARCHITECTURAL ANTI-PATTERNS

| Anti-Pattern | Reason |
|---|---|
| Direct Supabase calls from widgets | Breaks data boundaries and testability. |
| Direct Drift access from widgets | Couples presentation to persistence. |
| Business logic inside widgets | Creates duplicated, difficult-to-test behavior. |
| One giant repository | Creates excessive feature coupling. |
| One giant global provider | Creates unrelated state dependencies. |
| Duplicate domain models | Causes mapping and consistency problems. |
| Client-only authorization | Can be bypassed. |
| Client-controlled payment confirmation | Creates financial security risks. |
| Unprotected inventory updates | Allows overselling and inconsistent stock. |
| Blind last-write-wins for critical data | Can destroy valid business state. |
| Treating cache as remote truth | Creates incorrect status and data consistency. |
| Swallowed database errors | Hides actual failures. |
| Unbounded retries | Can overload services and repeat operations. |
| Premature microservices | Adds unnecessary deployment complexity. |
| Unnecessary abstractions | Increases maintenance cost. |
| Unapproved stack replacement | Creates compatibility and migration risks. |

---

# 18. ARCHITECTURAL INVARIANTS

These rules remain in force unless changed through an approved architectural decision.

1. Lokara uses Feature-First, Layered, Modular Monolith architecture.
2. Flutter and Dart remain the primary client technology.
3. Riverpod remains the state-management and dependency-injection system.
4. GoRouter remains the navigation system.
5. Supabase PostgreSQL is the authoritative remote source of truth.
6. Drift/SQLite provides local persistence, caching, and approved pending-operation support.
7. Repositories coordinate local and remote data sources.
8. Presentation widgets must not access Supabase or Drift directly.
9. Business rules must not exist only in the presentation layer.
10. Domain contracts must remain independent of infrastructure implementations.
11. Features must maintain clear ownership and dependency boundaries.
12. One User may hold Buyer and Seller capabilities simultaneously.
13. Admin privileges require trusted authorization.
14. Backend authorization must not depend on client-side role checks.
15. RLS and grants must protect exposed database resources.
16. Privileged credentials must never be exposed in Flutter.
17. Inventory and financial operations require trusted backend consistency.
18. Order, Payment, Fulfillment, Return, and Refund lifecycles remain separate.
19. Pending offline operations must not be silently discarded.
20. Critical synchronization operations must be idempotent.
21. Database schema changes must use versioned migrations.
22. Storage access must enforce resource ownership.
23. External integrations must use trusted execution boundaries.
24. Provider-specific behavior must be isolated behind adapters.
25. Responsive behavior must follow the approved design system.
26. Generated files must be maintained from their source definitions.
27. Architecture changes must be documented and verified.

---

# 19. ARCHITECTURE CHANGE MANAGEMENT

A significant architectural change requires:

1. Inspecting the existing implementation.
2. Identifying the actual problem or limitation.
3. Explaining why the current architecture is insufficient.
4. Evaluating alternatives and trade-offs.
5. Checking compatibility with approved product and feature specifications.
6. Evaluating security, data integrity, performance, and maintenance impact.
7. Identifying affected features, domains, migrations, and integrations.
8. Recording the decision.
9. Obtaining Product Owner approval where required.
10. Updating affected authoritative documents.
11. Implementing incrementally.
12. Running relevant tests and verification.
13. Updating `PROGRESS_TRACKER.md` when project status changes.

Do not silently change:

- Primary technology stack.
- Domain ownership or aggregate boundaries.
- Data authority.
- Authorization architecture.
- Offline synchronization guarantees.
- Payment and transaction boundaries.
- Core navigation architecture.

Do not rewrite working architecture merely to match a preferred coding style.

Preserve valid implementations unless evidence demonstrates a concrete problem.

---

# 20. ARCHITECTURAL REFERENCE DOCUMENTATION

Use official documentation matching the project's actual dependency versions.

**Flutter Architecture**
- https://docs.flutter.dev/app-architecture
- https://docs.flutter.dev/app-architecture/guide
- https://docs.flutter.dev/app-architecture/concepts
- https://docs.flutter.dev/app-architecture/design-patterns/offline-first
- https://docs.flutter.dev/app-architecture/recommendations

**Riverpod**
- https://riverpod.dev/docs/concepts2/providers

**Supabase**
- https://supabase.com/docs/guides/database/secure-data
- https://supabase.com/docs/guides/database/postgres/row-level-security
- https://supabase.com/docs/guides/database/functions
- https://supabase.com/docs/guides/functions
- https://supabase.com/docs/guides/storage

Official documentation provides technical guidance. Approved Lokara specifications determine product-specific behavior.

---

# 21. FINAL ARCHITECTURAL PRINCIPLE

Lokara must remain a modular, secure, maintainable, and responsive marketplace application.

Preserve clear boundaries between:

- Features and business domains.
- Presentation and application logic.
- Domain contracts and infrastructure.
- Local persistence and authoritative remote data.
- Authentication and authorization.
- Order, payment, inventory, and fulfillment lifecycles.
- Client operations and trusted backend execution.

Use Flutter and Riverpod for the application experience, Drift for approved local persistence, and Supabase/PostgreSQL for authoritative remote data and trusted business operations.

Adopt useful marketplace architecture patterns without copying proprietary competitor implementations.

Prefer explicit contracts, reliable transactions, testable workflows, and simple maintainable solutions over unnecessary abstractions.

**Core Rule: Every feature must fit the established architecture, respect its domain boundaries, and preserve the integrity of the complete application.**
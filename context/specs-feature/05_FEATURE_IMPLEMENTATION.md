# 05 — FEATURE IMPLEMENTATION SPECIFICATION

**Project:** Lokara — Local Marketplace Application  
**Phase:** 05 — Feature Implementation  
**Status:** Implementation Guidance Baseline — Backend and UI contracts remain subject to Phase 03/04 verification  
**Primary Audience:** AI Coding Agents, Flutter Engineers, Backend Engineers, and Review Agents  
**Stack:** Flutter, Dart, Riverpod, GoRouter, Supabase, PostgreSQL, RLS, Edge Functions, Storage, Drift/SQLite  
**Upstream:** `01_FOUNDATION_REQUIREMENTS.md`, `02_DOMAIN_DATA_MODEL.md`, `03_DATABASE_BACKEND.md`, `04_UI_UX_DESIGN_SYSTEM.md`

---

# 1. PURPOSE AND AUTHORITY

## 1.1 Objective

This specification defines how Lokara's approved product requirements and domain model are implemented as complete, testable, end-to-end features.

It translates:

- Phase 01: what the product must do.
- Phase 02: which domain concepts, relationships, states, and invariants govern behavior.
- Phase 03: how data is stored, authorized, validated, and processed.
- Phase 04: how users navigate and interact with the application.

Into:

- Flutter feature structure.
- Application workflows and orchestration.
- Riverpod state management.
- Repository and data-source contracts.
- Supabase integration.
- Local persistence and synchronization.
- Error handling and recovery.
- Feature-level acceptance criteria.

The goal is not to generate screens or CRUD operations independently. Each feature must deliver a coherent user workflow whose business rules, backend operations, UI states, and tests agree.

## 1.2 Authority and Conflict Resolution

Follow this authority order:

1. Latest explicit Project Owner instruction.
2. Approved Phase 01 product baseline and delegated decisions in `PROJECT_GUIDANCE.md`.
3. Approved Phase 02 domain baseline and P2-DEC-01..08.
4. Verified Phase 03 backend contracts.
5. Phase 04 UI/UX contracts.
6. This Phase 05 implementation specification.
7. REA research and external references.
8. Agent assumptions.

Phase 01 and Phase 02 are established baselines. Do not restart their analysis or silently redefine their decisions.

Phase 03 and Phase 04 contain implementation work and unresolved details. Do not treat every section as a verified runtime contract. Inspect the actual migration files, deployed database, Edge Functions, Flutter source, and UI specification before relying on a contract.

If an upstream conflict is found:

1. Record the exact document, section, requirement ID, domain concept, or backend object.
2. Describe the affected workflow and technical consequence.
3. Classify the issue as `BLOCKED`, `CONTRACT_MISMATCH`, `PROVISIONAL`, or `IMPLEMENTATION_DEFECT`.
4. Propose the smallest safe correction.
5. Obtain approval if product behavior or an approved domain decision must change.
6. Update the authoritative upstream document before implementing a conflicting behavior.

Do not solve upstream ambiguity by inventing database columns, statuses, business rules, or UI flows.

## 1.3 Phase Responsibilities

| Phase | Owns | Must not replace |
|---|---|---|
| 01 — Foundation | Product scope, roles, features, requirements, business rules, journeys | Technical implementation |
| 02 — Domain | Entities, aggregates, relationships, invariants, lifecycles | Physical database design |
| 03 — Backend | Tables, constraints, RLS, grants, RPCs, Edge Functions, Storage, transactions | Product requirements or UI layout |
| 04 — UI/UX | Design tokens, screens, navigation, interaction, responsive behavior | Backend authorization or domain states |
| 05 — Implementation | Flutter orchestration, repositories, feature workflows, integration | Upstream contracts |
| 06 — Quality | Independent verification, security, E2E, performance, release gates | Feature implementation ownership |

## 1.4 Mandatory Traceability

Every major implementation unit must have a traceability chain:

`FR / BR / OBJ → Domain / Entity / Invariant → Backend Contract → Screen / Journey → Flutter Feature → Test / Acceptance Evidence`

Preserve canonical identifiers from Phase 01 and Phase 02. Do not invent replacement IDs when a valid one already exists.

For each feature, record:

- Feature ID and requirement IDs.
- Relevant business rules.
- Domain entities and aggregate boundaries.
- Required backend queries and mutations.
- Required authorization context.
- Related UI screens and navigation.
- Loading, empty, error, success, and offline behavior.
- Test cases and acceptance evidence.
- Known upstream blockers.

---

# 2. APPROVED PRODUCT AND ARCHITECTURE BASELINE

## 2.1 Product Direction

Lokara is a local marketplace initially targeting Balikpapan, East Kalimantan, and Indonesia.

The MVP supports:

- Guest browsing.
- Buyer marketplace and purchasing.
- Seller onboarding and Store management.
- Product catalog, options, variants, and inventory.
- Cart, checkout, orders, and payment.
- Seller-defined flat-rate shipping and local pickup.
- Manual shipment and tracking updates.
- Reviews and in-app notifications.
- Admin verification, moderation, and operational oversight.

Do not implement deferred marketplace capabilities merely because a competitor application contains them.

## 2.2 Identity and Capability Model

A single authenticated User may have Buyer and Seller capabilities simultaneously.

Rules:

- Buyer is the default capability.
- Seller capability requires the approved onboarding and authorization process.
- Switching Buyer/Seller mode must not require logout or a second account.
- Guest is an unauthenticated state, not a persisted application role.
- Admin privileges must be granted by trusted backend operations.
- A frontend selector, route, local preference, or modified client request must never grant Admin access.
- Store ownership and Store membership must be verified by the backend.

Use an authorization context derived from the authenticated session and trusted backend data. Do not treat locally cached role values as authorization proof.

## 2.3 Approved Technical Stack

| Concern | Technology | Responsibility |
|---|---|---|
| UI | Flutter / Dart | Screens and user interaction |
| State and DI | Riverpod | Feature state and dependency injection |
| Navigation | GoRouter | Route configuration and navigation guards |
| Authentication | Supabase Auth | Identity and session |
| Remote database | PostgreSQL | Authoritative business records |
| Authorization | RLS and trusted backend operations | Resource-level access control |
| Backend orchestration | Supabase Edge Functions | Trusted workflows and external providers |
| Database operations | PostgreSQL functions | Atomic and data-intensive operations |
| Media | Supabase Storage | Product images and private documents |
| Local persistence | Drift / SQLite | Cache and safe pending operations |
| Models | Freezed / JSON Serializable | Immutable state and serialization |
| Localization | intl / ARB | Indonesian primary, English secondary |

Use Feature-First organization with layered responsibilities.

Supabase is the remote source of truth. Drift is a local persistence layer, not a competing source of truth.

## 2.4 Layer Responsibilities

**Presentation**
- Screens, widgets, navigation presentation, and interaction.
- Reads state from Riverpod.
- Sends user intents to application providers or use cases.
- Must not directly query Supabase or Drift.

**Application**
- Coordinates feature workflows.
- Owns use cases where orchestration or business complexity justifies them.
- Calls repositories and services.
- Handles workflow-level state and results.

**Domain**
- Contains business concepts, validation, and domain-level rules.
- Must not depend on Flutter widgets, Supabase SDK types, or UI labels.
- Uses canonical internal state names.

**Data**
- Implements repository contracts.
- Maps remote DTOs and local records to application/domain models.
- Handles remote and local data sources.
- Normalizes backend errors into application errors.

**Core**
- Shared theme, configuration, routing, logging, errors, network state, and reusable utilities.
- Must not become a dumping ground for feature-specific logic.

Use abstractions when they improve testability, isolate external dependencies, or support multiple implementations. Avoid unnecessary interfaces and layers for trivial operations.

---

# 3. FEATURE IMPLEMENTATION METHOD

## 3.1 Required Feature Planning

Before implementing a feature, inspect its dependencies and create a short implementation plan.

For each feature, identify:

1. Feature ID and scope.
2. Buyer, Seller, Admin, or Guest capability.
3. User journey and entry points.
4. Domain entities and aggregate ownership.
5. Business rules and invariants.
6. Backend tables, queries, RPCs, and Edge Functions.
7. Required grants and RLS policies.
8. UI screens and interaction states.
9. Repository and provider responsibilities.
10. Local persistence and synchronization requirements.
11. Failure and recovery behavior.
12. Unit, widget, integration, and E2E tests.
13. Acceptance criteria and dependencies.

Do not start with UI-only implementation if the feature requires a trusted transaction or authorization contract.

## 3.2 Vertical Slice Delivery

Implement one coherent vertical slice at a time.

A vertical slice includes:

1. User interaction.
2. UI state.
3. Application orchestration.
4. Repository operation.
5. Remote/local data-source behavior.
6. Backend authorization and validation.
7. Error and recovery behavior.
8. Tests.
9. Documentation and tracker update.

Example: adding a product is not complete when the form renders. It must validate input, persist the product, create or update variants, upload media safely, enforce Store authorization, and display the persisted result.

Prefer small, reviewable changes over generating many incomplete files.

## 3.3 Recommended Implementation Order

Use dependencies rather than arbitrary screen order:

1. Application bootstrap, environment configuration, theme, routing, and shared state.
2. Authentication, session restoration, and capability context.
3. Store onboarding and verification.
4. Catalog read and discovery.
5. Product detail, variants, and favorites.
6. Seller product and inventory management.
7. Cart and checkout validation.
8. Atomic order creation and inventory reservation.
9. Payment provider integration and webhook processing.
10. Buyer and Seller order workflows.
11. Shipment and local pickup.
12. Cancellation, return, and simulated refund workflows.
13. Reviews, notifications, and Admin operations.
14. Integration hardening and cross-feature validation.

This is a dependency-oriented recommendation, not permission to bypass Phase 03 or Phase 04 gates.

---

# 4. FLUTTER PROJECT STRUCTURE

Use the existing repository structure where it is already consistent. Do not reorganize the whole codebase merely to match this example.

Recommended structure:

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── router/
│   │   ├── app_router.dart
│   │   └── route_guards.dart
│   └── bootstrap/
│       └── app_bootstrap.dart
│
├── core/
│   ├── config/
│   ├── errors/
│   ├── network/
│   ├── theme/
│   ├── localization/
│   ├── utils/
│   └── widgets/
│
├── shared/
│   ├── models/
│   ├── widgets/
│   └── providers/
│
└── features/
    ├── auth/
    ├── account/
    ├── home/
    ├── explore/
    ├── catalog/
    ├── favorites/
    ├── cart/
    ├── checkout/
    ├── orders/
    ├── payments/
    ├── fulfillment/
    ├── reviews/
    ├── notifications/
    ├── seller/
    │   ├── onboarding/
    │   ├── dashboard/
    │   ├── store/
    │   ├── products/
    │   ├── inventory/
    │   ├── orders/
    │   └── shipping/
    └── admin/
        ├── dashboard/
        ├── verifications/
        ├── moderation/
        └── operations/
```

A feature may use:

```text
feature_name/
├── presentation/
│   ├── screens/
│   ├── widgets/
│   └── providers/
├── application/
│   └── use_cases/
├── domain/
│   ├── entities/
│   ├── value_objects/
│   └── repositories/
└── data/
    ├── datasources/
    ├── dto/
    ├── mappers/
    └── repositories/
```

Do not create every folder automatically. Introduce a layer when it has a real responsibility.

## 4.1 Naming and File Rules

- Use `snake_case.dart` for Dart files.
- Use clear feature-specific names.
- Keep widgets small and focused.
- Avoid generic files such as `helper.dart`, `manager.dart`, or `common.dart` when their responsibilities are unclear.
- Keep database DTOs separate from presentation models when their contracts differ.
- Do not expose Supabase-generated or SDK-specific objects directly to widgets.
- Use immutable models for application state.
- Use generated code only when the corresponding source model is maintained correctly.

---

# 5. RIVERPOD, ROUTING, AND APPLICATION STATE

## 5.1 Riverpod Responsibilities

Use Riverpod for:

- Dependency injection.
- Repository access.
- Authentication/session state.
- Feature-level state.
- Async loading and error handling.
- Shared state that has a clear owner.
- Derived state such as cart summaries and selected variants.

Recommended patterns:

- Use `Provider` for stable dependencies.
- Use `FutureProvider` or `AsyncNotifier` for asynchronous reads.
- Use `Notifier` / `AsyncNotifier` for mutable feature workflows.
- Use `StreamProvider` only when a real stream is required.
- Keep provider lifetimes deliberate.
- Dispose or invalidate feature state when its ownership context changes.

Avoid:

- Duplicated state in widgets and providers.
- Global mutable variables.
- Fetching the same resource independently from multiple widgets.
- Using providers as a replacement for domain modeling.
- Storing authoritative transaction state only in memory.

## 5.2 Async State

Every asynchronous screen must define:

- Initial/loading state.
- Loaded state.
- Empty state.
- Recoverable error state.
- Permission/authorization error state where applicable.
- Offline or stale-data state where applicable.

Do not use a single generic spinner for an entire multi-step workflow.

Use the shared state components defined by Phase 04.

## 5.3 GoRouter

Use centralized route definitions.

Route guards may:

- Redirect unauthenticated users to login.
- Preserve the intended destination.
- Prevent accidental navigation into an unavailable feature.
- Redirect users when a session expires.
- Apply role-aware navigation presentation.

Route guards are not authorization. Every protected database operation must still be enforced by RLS or a trusted backend operation.

Do not assume that hiding a Seller or Admin menu makes its data secure.

## 5.4 Buyer/Seller Mode Switching

The mode switch changes the active application experience, not the authenticated identity.

Implementation:

1. Read the current authenticated session.
2. Load the user's trusted capabilities.
3. Check Seller Store ownership and verification status.
4. Change the active UI mode only if the capability is available.
5. Preserve the same user session and account data.
6. Refresh mode-specific providers.
7. Redirect to the correct mode landing screen.
8. Let backend authorization independently validate every operation.

An account without an approved Seller capability must not enter Seller operations by changing local state or manually navigating to a route.

---

# 6. REPOSITORY AND DATA-SOURCE CONTRACTS

## 6.1 Repository Responsibilities

Repositories provide stable application-facing contracts.

They must:

- Retrieve and persist feature data.
- Coordinate remote and local sources.
- Map DTOs into application/domain models.
- Normalize errors.
- Apply safe caching and refresh rules.
- Expose pagination and filtering where needed.
- Enforce feature-level ownership of state.
- Prevent UI code from depending on Supabase implementation details.

Repositories must not become a second location for business rules that belong in trusted backend transactions.

## 6.2 Data-Source Separation

Use explicit data sources when responsibilities differ:

- `RemoteDataSource`: Supabase queries, RPC calls, Edge Function calls.
- `LocalDataSource`: Drift reads/writes and pending-operation records.
- `StorageDataSource`: Supabase Storage upload and signed URL operations.
- `ProviderDataSource`: payment or other external provider adapters.

A repository coordinates these sources. A widget must not coordinate them itself.

## 6.3 DTO Mapping

Use a predictable mapping pipeline:

`Supabase Response → Remote DTO → Mapper → Domain/Application Model → UI State`

For local reads:

`Drift Record → Local Mapper → Domain/Application Model → UI State`

Rules:

- Validate required fields.
- Handle nullable values deliberately.
- Parse timestamps consistently.
- Store money as integer IDR units.
- Preserve canonical backend state names.
- Localize labels only in presentation.
- Do not silently replace invalid values with misleading defaults.
- Treat missing or unexpected backend fields as contract errors when they affect correctness.

## 6.4 Query Discipline

- Select only required columns.
- Avoid fetching large nested relations unnecessarily.
- Use server-side filtering for large datasets.
- Use stable ordering for pagination.
- Prefer cursor/keyset pagination for large or frequently changing lists when supported by the backend contract.
- Debounce search input.
- Cancel or ignore stale search results.
- Avoid N+1 queries from product cards.
- Batch related reads when the backend contract supports it.
- Do not issue database requests from `build()`.

For product lists, fetch the product and required display information efficiently. Do not query each card independently for its variant price.

## 6.5 Error Normalization

Convert low-level errors into predictable application categories:

- `AuthenticationFailure`
- `AuthorizationFailure`
- `ValidationFailure`
- `NotFoundFailure`
- `ConflictFailure`
- `InsufficientInventoryFailure`
- `NetworkFailure`
- `TimeoutFailure`
- `ProviderFailure`
- `StorageFailure`
- `UnexpectedFailure`

Preserve a safe technical cause for logging. Do not display raw SQL errors, stack traces, JWTs, provider secrets, or internal database messages to users.

---

# 7. OFFLINE, CACHE, AND SYNCHRONIZATION

## 7.1 General Rule

Use the approved Hybrid Offline-First architecture:

- Supabase remains the remote source of truth.
- Drift provides local cache and offline-readable data.
- Pending operations are allowed only for explicitly safe workflows.
- A local write must never be displayed as a confirmed remote transaction.

Do not implement a second business database in SQLite.

## 7.2 Suitable Local Operations

Potentially suitable for local caching or safe pending operations:

- Previously loaded catalog data.
- Product/store detail cache.
- Non-sensitive browsing preferences.
- Draft form input.
- Search history where permitted.
- Non-transactional UI preferences.
- Explicitly designed seller draft content.

Whether a particular feature is offline-capable must be checked against Phase 03 and its data sensitivity.

## 7.3 Transaction-Sensitive Operations

Do not treat these as successful offline transactions:

- Checkout and order creation.
- Inventory reservation.
- Payment initiation or confirmation.
- Order status transitions.
- Refund approval or processing.
- Seller verification decisions.
- Admin moderation.
- Any operation that changes authoritative financial or stock state.

Require a successful trusted backend response before presenting the transaction as confirmed.

If the network fails after a transaction request, the outcome may be unknown. Reconcile by querying the idempotency key or transaction identifier before retrying.

## 7.4 Pending Operation Design

Where pending operations are explicitly permitted, record:

- Operation ID.
- User ID and ownership context.
- Operation type.
- Target entity ID.
- Payload version.
- Idempotency key.
- Creation timestamp.
- Retry count.
- Last error category.
- Synchronization status.

Use deterministic retry behavior. Do not retry non-idempotent operations blindly.

## 7.5 Conflict Handling

Do not silently overwrite newer remote data.

Use:

- Server timestamps or version fields where available.
- Explicit conflict detection.
- Ownership validation.
- A documented conflict-resolution policy.
- User confirmation when local edits could overwrite meaningful remote changes.

A successful local save and a successful remote synchronization are different states and must be shown differently.

---

# 8. FEATURE WORKFLOWS

## 8.1 Authentication and Account

**Primary responsibility:** authenticate users, restore sessions, initialize account context, and expose permitted capabilities.

Workflow:

1. Initialize configuration and Supabase.
2. Restore an existing session.
3. If no valid session exists, show the unauthenticated experience.
4. Support the approved authentication methods.
5. Handle Google OAuth redirect and callback.
6. Wait for the trusted user profile and default Buyer capability to become available.
7. Load account and capability context.
8. Navigate to the correct landing page.
9. Handle session refresh and sign-out.

Implementation requirements:

- Use Supabase Auth for identity.
- Do not create a separate application password system.
- Do not assume that OAuth callback success means profile initialization has completed.
- Handle missing profile data as an initialization state.
- Do not create duplicate profiles when an auth event is repeated.
- Do not grant Seller or Admin capability from a client-side registration field.
- Handle OAuth cancellation, callback errors, and expired sessions.
- Preserve a safe intended route only when it is valid and authorized.

Google OAuth must be tested in the actual configured development origin. A successful provider configuration alone is not proof of end-to-end authentication.

## 8.2 Buyer Home and Discovery

**Primary responsibility:** help users discover eligible products and stores.

Workflow:

1. Load the Home screen.
2. Retrieve eligible published products and active stores.
3. Display product cards using the Phase 04 design system.
4. Allow search and supported filters.
5. Navigate to product or Store detail.
6. Refresh or paginate results.
7. Handle empty, unavailable, and network states.

Implementation requirements:

- Public catalog reads must return only records permitted by the backend contract.
- Do not expose draft, suspended, or otherwise ineligible products.
- Do not assume that a product is purchasable merely because it is visible.
- Display the current eligible variant price according to the approved catalog contract.
- Distinguish unavailable/out-of-stock products from loading failures.
- Use stable pagination and avoid duplicate list items.
- Debounce search and avoid sending a request for every keystroke.
- Cancel or ignore stale search responses.
- Preserve filters when navigating back if Phase 04 specifies that behavior.

## 8.3 Product Detail and Variant Selection

Workflow:

1. Load product detail.
2. Load product images and available options/variants.
3. Display product, Store, price, and availability information.
4. Require a valid purchasable variant when variants exist.
5. Allow quantity selection within the permitted range.
6. Add the selected variant to Cart or start the approved Buy Now flow.
7. Revalidate availability on the backend when the transaction is created.

Implementation requirements:

- `Product` and `ProductVariant` remain separate domain concepts.
- Do not store selected variant attributes as arbitrary UI-only product fields.
- Derive the displayed price from the selected variant.
- Do not trust client-supplied price or stock.
- Handle unavailable variants explicitly.
- Keep image loading independent from the main product data state where practical.
- Preserve the selected variant when appropriate during navigation.
- A product detail read is not a stock reservation.

## 8.4 Favorites / Wishlist

Workflow:

1. Display eligible favorite products.
2. Add or remove a favorite.
3. Persist the change for authenticated users.
4. Refresh the visible list.
5. Handle products that become unavailable or unpublished.

Implementation requirements:

- Follow the Phase 02 `Wishlist` and `WishlistItem` model.
- Enforce user ownership in the backend.
- Prevent duplicate favorite records using the backend uniqueness contract.
- Use optimistic UI only when rollback is reliable.
- Do not treat a favorite as a Cart item or inventory reservation.
- Respect the approved Guest behavior; do not silently create a remote user record for an unauthenticated visitor.

## 8.5 Cart

Workflow:

1. Load the authenticated Buyer's active Cart.
2. Display items grouped according to the approved single-Store MVP rule.
3. Add a selected ProductVariant.
4. Update quantity.
5. Remove an item.
6. Recalculate the visible estimate.
7. Begin checkout.
8. Revalidate all items on the backend.

Implementation requirements:

- `Cart` is not an `Order`.
- Cart price and stock are not authoritative.
- Cart items reference purchasable variants.
- Enforce the approved one-Store-per-Cart MVP constraint.
- Prevent invalid quantities.
- Handle a deleted, unpublished, suspended, or unavailable product.
- Reconcile stale Cart items when loading or checking out.
- Show price changes before the user confirms checkout.
- Do not reserve inventory merely because an item was added to Cart.
- Do not allow a client to submit an authoritative Cart total.

## 8.6 Checkout

Checkout is a transaction boundary, not merely a screen.

Workflow:

1. Load the active Cart.
2. Select or create an eligible delivery address, or choose local pickup when permitted.
3. Select an available seller-defined shipping option when delivery is selected.
4. Validate Store operational status.
5. Validate product and variant eligibility.
6. Validate current prices and requested quantities.
7. Validate inventory availability.
8. Calculate subtotal, shipping fee, discounts if approved, and total on the backend.
9. Present the final server-calculated summary.
10. Require explicit Buyer confirmation.
11. Submit the order-creation request with an idempotency key.
12. Display the authoritative result returned by the backend.
13. Continue to payment when required by the approved payment workflow.

Implementation requirements:

- Treat checkout as a logical boundary. P2-DEC-03 does not require a dedicated `CheckoutSession` table.
- Preserve the separation between Cart, Order, Payment, and InventoryReservation.
- Use immutable address and shipping snapshots in the resulting transaction.
- Never trust client totals, variant prices, shipping fees, or stock values.
- Revalidate all data at the transaction boundary.
- Use a stable idempotency key for a single logical checkout attempt.
- Do not generate a new key on every retry of the same uncertain request.
- Do not keep database locks open while waiting for a payment provider.
- Do not create duplicate Orders or Payments after a timeout.
- Display a clear conflict when price or availability changes.
- If the result is uncertain, reconcile with the backend before allowing another checkout attempt.

## 8.7 Order Creation and Inventory Reservation

Order creation must be performed by the trusted backend transaction defined in Phase 03.

Expected logical sequence:

1. Authenticate the Buyer.
2. Validate Cart ownership and active state.
3. Lock or safely serialize relevant Cart and Inventory records.
4. Validate the Store and all selected Products/Variants.
5. Validate current prices and quantities.
6. Lock multiple variants in deterministic order to reduce deadlocks.
7. Verify available stock.
8. Create InventoryReservation records according to the approved lifecycle.
9. Update reserved inventory consistently.
10. Append StockMovement records.
11. Create the Order and immutable OrderItem snapshots.
12. Create the required Payment/PaymentAttempt records according to the approved backend contract.
13. Convert the Cart only when the required transaction operations succeed.
14. Return a stable, safe transaction result.

The exact database function signature and transaction sequence must match the verified Phase 03 contract. Do not assume the above steps are already implemented merely because a function with a similar name exists.

Concurrency requirements:

- Two simultaneous checkouts for the last unit must not both succeed.
- Reservation creation and balance updates must be atomic.
- Failed validation must not leave partial reservations.
- Duplicate requests must return or reconcile the original result.
- Expired or cancelled reservations must be released exactly once.
- Stock movements must remain auditable.

## 8.8 Payment — Midtrans Snap Sandbox

**Approved direction:** Midtrans Snap Sandbox is the first provider adapter. `MockPaymentProvider` supports deterministic development and testing.

Use a provider-independent application contract:

```dart
abstract interface class PaymentProvider {
  Future<PaymentSessionResult> createPaymentSession(
    PaymentSessionRequest request,
  );

  Future<PaymentStatusResult> getPaymentStatus(
    PaymentStatusRequest request,
  );
}
```

Adapt the exact types and operations to the verified Phase 03 payment contract.

Workflow:

1. Buyer confirms checkout.
2. Backend creates or retrieves the logical Payment attempt.
3. Backend initiates the Midtrans Snap transaction.
4. Backend returns only the safe client-facing payment information required to open Snap.
5. Flutter opens the approved payment experience.
6. Flutter displays pending/in-progress feedback.
7. Midtrans sends a server-to-server notification.
8. Backend verifies notification authenticity and transaction identity.
9. Backend deduplicates and processes the event.
10. Payment status is updated through the trusted backend.
11. Order and InventoryReservation are transitioned according to the approved lifecycle.
12. Flutter refreshes authoritative order/payment state.

Security requirements:

- Never place Midtrans Server Key or Signature Key in Flutter.
- Never commit provider secrets to Git.
- Never treat a client callback, redirect, or success screen as proof of payment.
- Verify provider notification signatures server-side using the correct current Midtrans contract.
- Verify order reference, amount, currency, and transaction identity.
- Deduplicate provider events.
- Use idempotent processing.
- Keep Payment and Order state machines separate.
- Do not map an ambiguous/pending provider response to a successful payment.
- Do not create a second Payment attempt because the UI timed out.
- Do not expose raw provider payloads to ordinary users.

`MockPaymentProvider` must support controlled outcomes such as success, pending, failure, timeout, and duplicate event simulation. It must never be confused with a real payment confirmation.

## 8.9 Buyer Order History and Detail

Workflow:

1. Load the Buyer's own Orders.
2. Display canonical status groups.
3. Open Order detail.
4. Display OrderItems using historical snapshots.
5. Display Payment status separately.
6. Display Shipment or pickup information where applicable.
7. Refresh authoritative state.
8. Expose only actions permitted by the current state and approved policy.

Canonical Order states:

- `pending_payment`
- `processing`
- `ready_to_ship`
- `shipped`
- `delivered`
- `cancelled`

Rules:

- Do not use competitor labels such as `unpaid` as internal state values.
- Localize status labels only in the presentation layer.
- Do not infer Order state from Payment state.
- Do not infer Payment success from navigation return.
- Do not calculate historical Order prices from the current Product.
- Do not expose another Buyer's Orders.
- Use server-side pagination for large histories.
- Refresh after payment return, notification tap, or an explicit user action.

## 8.10 Seller Onboarding and Store Verification

Workflow:

1. Authenticated Buyer opens Seller onboarding.
2. Load existing Store/capability state.
3. Create a draft Store when permitted.
4. Collect the approved Store and verification information.
5. Submit the verification request.
6. Display `submitted` / `under_review` progress.
7. Admin reviews the submission.
8. Admin approves or rejects with a reason.
9. Backend updates the verification and Store lifecycle consistently.
10. Seller sees the resulting capability and permitted actions.

Implementation requirements:

- Follow the approved simple academic verification process.
- Do not invent legal-document requirements beyond the approved OQ-10 decision.
- A draft Store may exist before verification.
- An unverified or suspended Store cannot publish products or receive new Orders.
- Verification status is not inferred merely from Store existence.
- Admin approval must be backend-authorized and audited.
- Seller UI must explain what remains incomplete.
- Repeated submission must not create duplicate active verification requests.
- Keep Store and StoreVerification as separate domain concepts.

## 8.11 Seller Dashboard

Display only metrics supported by available backend data.

Potential MVP information:

- Product count.
- Active and inactive products.
- Pending orders.
- Orders requiring fulfillment.
- Recent order activity.
- Inventory warnings where supported.

Requirements:

- Do not fabricate analytics or display hardcoded metrics as real data.
- Define the time range and meaning of each metric.
- Use efficient aggregate queries or a backend view/function when appropriate.
- Respect Store ownership.
- Show empty states for a new Store.
- Avoid loading every Order just to calculate dashboard totals on the client.

## 8.12 Seller Product Management

Workflow:

1. Load Seller's authorized Store.
2. Load Store products.
3. Create or edit Product information.
4. Select a valid Category.
5. Configure Product options and variants.
6. Set price and inventory values.
7. Upload product images.
8. Save as draft or submit/publish according to verification and moderation rules.
9. Display the persisted result and moderation state.

Implementation requirements:

- A Product belongs to one Store.
- A ProductVariant is the purchasable unit and inventory anchor.
- Do not merge Product and ProductVariant into one generic model.
- Keep product descriptive fields separate from variant-specific price and stock.
- Validate required fields before submission.
- Enforce price and currency rules on the backend.
- Preserve existing OrderItem snapshots when a Product changes.
- Prevent unauthorized Sellers from modifying another Store's products.
- Respect product moderation and Store verification.
- Do not allow a client to bypass publication eligibility by directly updating a status field.

## 8.13 Product Image Upload

Workflow:

1. Seller selects or captures an image.
2. Validate file type and size.
3. Display a local preview.
4. Compress/resize where appropriate.
5. Upload to the correct Storage bucket/path.
6. Persist image metadata using the approved backend contract.
7. Refresh the Product image list.
8. Clean up abandoned uploads safely when applicable.

Requirements:

- Follow Phase 03 bucket names, MIME types, size limits, and Storage policies.
- Do not assume public bucket access.
- Use signed URLs or the approved delivery mechanism for private media.
- Enforce Store ownership on upload and deletion.
- Never trust a client-supplied storage path as proof of ownership.
- Avoid uploading the same file repeatedly during retries.
- Handle upload success followed by metadata-save failure.
- Do not delete an existing image before the replacement is safely persisted.
- Provide progress, retry, and cancellation feedback.
- Do not expose private verification documents through product-media access rules.

## 8.14 Seller Inventory Management

Workflow:

1. Load ProductVariant inventory.
2. Display on-hand, reserved, and available quantities according to the backend contract.
3. Seller submits an adjustment.
4. Backend validates authorization and adjustment reason.
5. Backend enforces inventory invariants.
6. Backend records StockMovement.
7. UI refreshes authoritative balances.

Requirements:

- Inventory is anchored on ProductVariant (P2-DEC-02).
- Available stock must never be negative.
- Reserved quantity must never exceed on-hand quantity.
- Seller adjustments must not silently overwrite reserved stock.
- Do not update inventory using unprotected client-side arithmetic.
- Preserve stock movement history.
- Use a trusted transaction for inventory adjustments.
- Distinguish a manual adjustment from reservation, release, and sale consumption.

## 8.15 Seller Order Management

Workflow:

1. Load Orders belonging to the authorized Store.
2. Display actionable order groups.
3. Open Order detail.
4. Review purchased items and buyer-provided information permitted by policy.
5. Prepare the Order.
6. Transition `processing → ready_to_ship` when the approved conditions are satisfied.
7. Record dispatch or pickup readiness.
8. Transition fulfillment and Order state through the trusted backend.
9. Display updated status.

Requirements:

- Seller can only access Orders for an authorized Store.
- Seller cannot modify Payment confirmation.
- Seller cannot arbitrarily change Order totals or historical items.
- Invalid transitions must be rejected by the backend.
- Every significant transition must create an OrderStatusEvent.
- Do not let a Seller mark an Order delivered without the approved confirmation mechanism.
- Keep Order and Shipment states separate.
- Use explicit confirmation for consequential actions.

## 8.16 Shipping and Local Pickup

Approved MVP:

- Seller-defined flat-rate shipping.
- Manual tracking information.
- Local pickup as a separate fulfillment method.
- No mandatory courier aggregator integration.

Delivery workflow:

1. Seller configures eligible ShippingOptions.
2. Buyer selects an available option at checkout.
3. Backend validates the option and calculates the fee.
4. Order stores the required immutable shipping snapshot.
5. Seller prepares the Order.
6. Seller records dispatch and manual tracking details.
7. Shipment and Order transitions are validated by the backend.

Pickup workflow:

1. Buyer selects `store_pickup` when eligible.
2. Backend validates Store pickup availability.
3. Order stores the approved pickup information/snapshot.
4. Seller marks the Order ready for pickup.
5. Pickup completion follows the approved confirmation process.

Requirements:

- Do not represent local pickup as a courier Shipment.
- Do not hardcode courier integrations.
- Do not trust shipping fees sent by Flutter.
- Validate that a selected ShippingOption belongs to the relevant Store and is active.
- Preserve the shipping/pickup details needed for historical Orders.
- Do not change Payment status from a Shipment update.
- Manual tracking is informational; it is not proof of delivery by itself.

## 8.17 Cancellation, Returns, and Simulated Refunds

Follow the approved OQ-09 policy in `PROJECT_GUIDANCE.md`.

MVP boundaries:

- Buyer may request cancellation of an unpaid Order when permitted.
- Paid cancellation requires the approved review/authorization process.
- Return requests follow the approved three-calendar-day window after delivery.
- Admin review is part of the approved workflow.
- Refund processing is simulated for the academic MVP.
- Real financial refund execution and settlement are excluded.
- Inventory restoration must be idempotent and policy-controlled.

Implementation requirements:

- Keep `Order`, `ReturnRequest`, `ReturnItem`, and `Refund` separate.
- Do not model a refund as simply changing Order status to `refunded`.
- Record reasons and required evidence.
- Validate eligible purchased quantities.
- Prevent duplicate refund requests or duplicate stock restoration.
- Enforce the refundable amount ceiling.
- Preserve the history of decisions and transitions.
- Record Admin actions in the append-only audit trail.
- Clearly label simulated refund outcomes as simulated.
- Do not call a real Midtrans refund endpoint in the MVP simulation workflow.
- Do not invent a new refund policy in Flutter.

## 8.18 Reviews and Ratings

Workflow:

1. Load eligible delivered purchases.
2. Buyer selects an eligible Product.
3. Buyer submits rating and review content.
4. Backend verifies ownership and purchase eligibility.
5. Backend enforces rating range and uniqueness.
6. Review enters the approved moderation lifecycle.
7. UI displays the permitted result.

Requirements:

- Review eligibility must be validated server-side.
- Rating must be within the approved range of 1–5.
- Enforce one Review per Buyer/Product in the MVP (P2-DEC-07).
- Do not rely on a hidden or disabled button as eligibility enforcement.
- Do not let a Buyer review a Product absent from the eligible Order.
- Preserve the historical relationship to the purchase.
- Keep moderation status separate from purchase status.

## 8.19 Notifications

In-app notifications are the source of truth. FCM is an optional delivery adapter.

Requirements:

- Create notification records from trusted application events.
- Do not use notification delivery as proof that a transaction succeeded.
- Support read/unread state.
- Validate ownership.
- Handle duplicate event delivery.
- Keep notification content concise and avoid unnecessary private information.
- A notification tap must navigate to a resource the current user is authorized to access.
- If the resource is no longer available, show a safe fallback state.

## 8.20 Admin Operations

Admin features include:

- Seller verification review.
- Product and Store moderation.
- Authorized transaction oversight.
- Return/refund simulation review.
- Operational audit inspection.

Requirements:

- Admin UI is responsive Flutter Web/PWA and desktop-first.
- Admin authorization must be validated by the backend.
- Do not expose Admin-only data through ordinary Buyer/Seller queries.
- Record actor, action, target, reason, and timestamp.
- AdminAuditLog is append-only (P2-DEC-06).
- Do not allow update/delete of audit history through normal application flows.
- Require explicit confirmation for consequential actions.
- Do not invent bulk operations or destructive controls outside approved scope.
- Log safe identifiers and outcomes; never log credentials or secrets.

---

# 9. DOMAIN AND TRANSACTION RULES

## 9.1 Preserve Aggregate Boundaries

The following concepts must remain separate:

| Concepts | Implementation rule |
|---|---|
| User / RoleAssignment | Identity and authorization are separate concerns. |
| Store / StoreVerification | Store existence does not imply verification. |
| Product / ProductVariant | Variant is the purchasable and inventory-bearing unit. |
| Product / ProductModeration | Commercial state and moderation state are distinct. |
| Cart / Order | Cart is mutable pre-purchase data; Order is historical transaction data. |
| Order / Payment | Fulfillment and financial state machines are separate. |
| Order / OrderItem | OrderItem preserves the purchase snapshot. |
| Order / Shipment | Order is the transaction; Shipment is fulfillment. |
| ReturnRequest / Refund | Return decision and financial refund are separate. |
| InventoryBalance / StockMovement | Balance is current state; movement is history. |

Do not bypass these boundaries for widget convenience.

## 9.2 Canonical Internal States

Use canonical backend/domain values.

Order:

`pending_payment → processing → ready_to_ship → shipped → delivered`

Permitted cancellation branches must follow the approved policy.

Payment:

`pending`, `processing`, `paid`, `failed`, `expired`, `cancelled`, `partially_refunded`, `refunded`

InventoryReservation:

`active`, `consumed`, `released`, `expired`

Store:

`draft`, `pending_verification`, `active`, `suspended`, `closed`

Use the complete canonical states defined in Phase 02 for Product, Shipment, ReturnRequest, Refund, Review, and StoreVerification.

Never create UI-specific synonyms as persisted states.

## 9.3 Idempotency

Use idempotency for operations that may be retried:

- Order creation.
- Payment initiation.
- Payment notification processing.
- Inventory reservation and release.
- Refund simulation.
- Other consequential trusted mutations.

Rules:

- One logical user action must keep one stable idempotency key across retries.
- Enforce uniqueness in the backend.
- Do not rely only on a Flutter-side duplicate-submit guard.
- Return or reconcile the original operation result when the same key is repeated.
- Handle concurrent duplicate requests safely.
- Store provider event identifiers where applicable.
- Do not treat a timeout as proof of failure.

## 9.4 Concurrency

Use database transactions and row-level locking for shared mutable resources.

For inventory:

- Lock relevant rows.
- Lock multiple variants in deterministic order.
- Revalidate available quantity inside the transaction.
- Apply reservation changes atomically.
- Record movement history.
- Commit only when all required operations succeed.

Never hold a database lock while waiting for an external provider or user interaction.

## 9.5 Financial Integrity

- Use integer IDR values for monetary calculations.
- Never use floating-point arithmetic for authoritative totals.
- Keep currency explicit.
- Calculate totals on the backend.
- Preserve historical prices and shipping snapshots.
- Verify provider amount and currency.
- Prevent cumulative over-refunds.
- Never allow a client to directly confirm payment.
- Keep simulated refund behavior separate from real provider settlement.

---

# 10. SECURITY AND AUTHORIZATION

## 10.1 Security Boundary

Flutter is an untrusted client.

All security-sensitive checks must be enforced by the backend:

- Authentication.
- User ownership.
- Store ownership/membership.
- Admin capability.
- Product publication eligibility.
- Inventory availability.
- Order transitions.
- Payment confirmation.
- Return/refund authorization.
- Storage access.
- Audit integrity.

## 10.2 RLS and Grants

For every repository operation, verify:

1. Is the table exposed through the Data API?
2. Does the authenticated role have the required SQL privilege?
3. Is RLS enabled?
4. Does an applicable policy permit the intended operation?
5. Does the policy restrict rows to the correct user or Store?
6. Is a trusted function required instead?
7. Can the operation be abused by changing IDs or payload fields?

A missing grant and an RLS denial are different failures. Diagnose both.

Never resolve a permission error by disabling RLS or granting broad access.

## 10.3 Trusted Functions

Use narrowly scoped RPCs or Edge Functions for operations requiring:

- Multiple related database writes.
- Atomic inventory changes.
- Financial state transitions.
- Privileged role or verification changes.
- Payment event processing.
- Admin actions.
- Cross-aggregate invariants.

For `SECURITY DEFINER` functions:

- Use `search_path = ''`.
- Schema-qualify database objects.
- Validate caller identity and ownership.
- Restrict `EXECUTE` grants.
- Avoid dynamic SQL unless necessary and safely parameterized.
- Keep the function narrowly scoped.
- Review privilege escalation risks.

Do not move ordinary read operations into privileged functions without a clear reason.

## 10.4 Secret Management

Never put these in Flutter or Git:

- Supabase service-role/secret keys.
- Midtrans Server Key.
- Midtrans Signature Key.
- Other backend credentials.

Use Supabase-managed Edge Function secrets and trusted backend configuration.

The publishable key may be used by Flutter according to Supabase's client configuration. It does not replace RLS.

## 10.5 Storage

For each upload/download/delete operation, verify:

- Correct bucket.
- Correct path convention.
- Authenticated identity.
- Store or resource ownership.
- Allowed MIME type.
- File-size limit.
- Public/private access behavior.
- Signed URL expiry when applicable.

Do not use bucket-only policies for private Store or user documents.

Do not expose all product-media objects publicly if the bucket can contain draft, suspended, or otherwise restricted content.

---

# 11. UI IMPLEMENTATION AND UX CONSISTENCY

## 11.1 Mandatory UI Context

Before any meaningful UI/UX implementation, read:

- `context/UI_CONTEXT.md`
- `context/specs-feature/04_UI_UX_DESIGN_SYSTEM.md`
- Relevant screen and component sections.
- Relevant approved user journey.

Use the Harbor Estuary visual identity and centralized design tokens. Do not introduce isolated color, spacing, typography, or radius values when a shared token exists.

## 11.2 UI Research

Use Mobbin, Figma, and available design/research tools when they are actually connected and usable.

Use research to:

- Compare navigation patterns.
- Evaluate information hierarchy.
- Identify common marketplace interaction patterns.
- Improve forms, product cards, checkout, order management, and dashboards.
- Identify responsive behavior and accessibility patterns.

Do not copy competitor branding, proprietary assets, or complete screens without adaptation.

If a tool is unavailable, report the limitation and use available evidence. Never claim that a tool was used when it was not.

## 11.3 Responsive Behavior

Follow Phase 04 breakpoints:

- Compact: below 600 px.
- Medium: 600–839 px.
- Expanded: 840 px and above.

Validate:

- Phone portrait.
- Phone landscape where relevant.
- Tablet.
- Desktop/Web.

Do not merely stretch a mobile layout across a desktop screen. Use adaptive navigation, content width, grid columns, and information hierarchy.

## 11.4 Interaction States

Every screen must define the applicable states:

- Initial.
- Loading.
- Loaded.
- Empty.
- Error.
- Disabled.
- Submitting.
- Success.
- Offline/stale.
- Unauthorized/unavailable.

Use explicit feedback for consequential actions:

- Add to Cart.
- Remove item.
- Submit verification.
- Publish product.
- Adjust stock.
- Create Order.
- Initiate payment.
- Change Order status.
- Approve/reject a request.

Prevent accidental duplicate submissions while still supporting safe retry and reconciliation.

---

# 12. ERROR HANDLING, LOGGING, AND OBSERVABILITY

## 12.1 Error Handling

Every feature must distinguish:

- Validation error.
- Authentication failure.
- Authorization denial.
- Missing resource.
- Conflict or stale data.
- Insufficient inventory.
- Network failure.
- Timeout with unknown outcome.
- Storage failure.
- Payment/provider failure.
- Unexpected internal failure.

Do not show raw backend exceptions to users.

Provide actionable messages and safe retry options.

## 12.2 Logging

Record enough information to diagnose failures:

- Feature/workflow name.
- Safe operation identifier.
- Correlation or idempotency identifier.
- Error category.
- Relevant non-sensitive resource IDs.
- Retry attempt.
- Outcome.

Never log:

- Passwords.
- Access/refresh tokens.
- Secret keys.
- Payment credentials.
- Full private documents.
- Unnecessary personal data.

Use structured logs where supported.

## 12.3 Recovery

For a failed operation:

1. Determine whether the backend operation was never sent, rejected, or may have succeeded.
2. If the outcome is unknown, query the authoritative state.
3. Reuse the original idempotency key where appropriate.
4. Retry only when safe.
5. Refresh dependent providers after confirmed success.
6. Preserve user input when safe.
7. Display the actual final state, not an assumed result.

---

# 13. TESTING REQUIREMENTS FOR EACH FEATURE

Phase 06 owns the complete quality and release specification. Phase 05 still requires feature-level tests during implementation.

## 13.1 Unit Tests

Test:

- Domain validation.
- Mappers.
- Repository behavior.
- Use-case orchestration.
- Price/quantity calculations where client-side estimates are needed.
- State transitions represented in application logic.
- Error normalization.
- Idempotency-key reuse behavior.
- Offline/pending-operation rules.

Mock external dependencies. Do not use a live payment provider for ordinary unit tests.

## 13.2 Widget Tests

Test:

- Initial/loading state.
- Loaded state.
- Empty state.
- Error and retry.
- Form validation.
- Disabled/submitting state.
- Navigation behavior.
- Responsive layout where practical.
- Buyer/Seller mode presentation.
- Accessibility labels and interaction semantics.

## 13.3 Repository and Integration Tests

Test:

- Supabase query mapping.
- Insert/update/delete behavior where permitted.
- RLS visibility with real authenticated sessions.
- Data API grants.
- RPC success and failure.
- Storage access rules.
- Edge Function request/response behavior.
- Drift persistence and mapping.
- Remote/local reconciliation.

Do not use an Admin or service-role client to prove that ordinary Buyer/Seller access is secure.

## 13.4 Transaction Tests

Mandatory scenarios include:

- Two Buyers attempting to purchase the last unit.
- Duplicate checkout request.
- Checkout retry after timeout.
- Price changed between Cart and checkout.
- Product unpublished before checkout.
- Store suspended before checkout.
- Payment pending followed by success.
- Duplicate payment notification.
- Invalid payment signature.
- Payment success after a delayed client response.
- Reservation expiration.
- Reservation release after eligible cancellation.
- Duplicate stock restoration.
- Refund amount exceeding refundable balance.
- Unauthorized Seller attempting to update another Store's Order.

## 13.5 End-to-End Tests

Prioritize complete journeys:

**Buyer**
- Authentication.
- Discover Product.
- Select variant.
- Add to Cart.
- Checkout.
- Payment Sandbox/Mock.
- View Order.
- Track fulfillment.
- Request eligible cancellation/return.
- Review eligible purchase.

**Seller**
- Enter Seller onboarding.
- Submit Store verification.
- View verification status.
- Create Product.
- Upload images.
- Configure variants and inventory.
- Receive Order.
- Prepare and dispatch Order.
- Update permitted Store settings.

**Admin**
- Review Seller verification.
- Approve/reject with reason.
- Moderate Product/Store.
- Review simulated return/refund.
- Inspect audit records.

Do not mark E2E complete when only a screen has been opened.

---

# 14. PHASE 03/04 CONTRACT COORDINATION

Phase 05 must work with the current backend and UI implementation without pretending unresolved contracts are complete.

## 14.1 Backend Contract Verification

Before implementing a feature, inspect:

- Current migration files.
- Remote migration history.
- Actual table columns and constraints.
- SQL grants.
- RLS policies.
- RPC signatures and privileges.
- Trigger behavior.
- Edge Function source and deployment status.
- Storage buckets and policies.
- Existing tests.

Do not rely exclusively on an old progress entry or a specification table.

If local migrations and the remote database disagree, stop the affected implementation and document the discrepancy.

Do not apply destructive or irreversible remote changes without explicit authorization.

## 14.2 UI Contract Verification

Before implementing a screen, inspect:

- Phase 04 screen specification.
- Navigation structure.
- Shared components.
- Design tokens.
- Responsive rules.
- Form behavior.
- Required interaction states.
- Existing Flutter implementation.

Do not create a new visual system or duplicate shared widgets unnecessarily.

## 14.3 Contract Status Labels

Use these statuses in implementation notes:

| Status | Meaning |
|---|---|
| `VERIFIED` | Confirmed against the actual implementation or successful test. |
| `SPECIFIED` | Defined in an authoritative specification but not yet runtime-verified. |
| `PROVISIONAL` | Temporary implementation contract awaiting upstream reconciliation. |
| `BLOCKED` | Cannot be safely implemented until a dependency is resolved. |
| `MISMATCH` | Specification, local code, and/or remote behavior disagree. |
| `NOT_TESTED` | No valid verification evidence exists. |

A `SPECIFIED` contract is not automatically `VERIFIED`.

## 14.4 Known Coordination Risks to Recheck

The following are known issues from the 18 December project context. Recheck the current repository and remote project before acting; do not assume their status is unchanged.

1. Migration files have been applied through remote SQL execution, while migration-history registration was reported as incomplete. Reconcile local and remote migration history before relying on automated migration workflows.
2. Local Supabase CLI validation was blocked by unavailable Docker. Use a supported local/test environment when available; do not claim local database reset tests passed.
3. Seller write grants were reported as awaiting owner approval. Verify actual remote grants before implementing Seller mutations.
4. Order creation and related transaction functions require validation against the complete Phase 02 lifecycle and inventory invariants.
5. Payment Edge Functions and webhook processing require a complete security, signature, deduplication, and atomicity review.
6. Storage buckets and ownership policies require verification before image/document workflows are declared complete.
7. Drift persistence and synchronization were reported as not yet implemented in the 18 December tracker. Verify current source before adding or duplicating them.
8. Explore and Product Detail were added after the last recorded analyzer run. Re-run analysis and tests before extending those screens.
9. Several Buyer, Seller, and Admin screens remain incomplete according to the 18 December tracker. Inspect the current repository to establish the real status.
10. Google OAuth configuration must be verified through an actual browser callback and authenticated session, not merely dashboard settings.

Do not repeat an already resolved issue as open without checking current evidence.

---

# 15. REA RESEARCH APPLICATION RULES

## 15.1 Purpose of Competitor Research

Shopee and Tokopedia research is supporting evidence for product and engineering decisions.

Use it to understand:

- Marketplace navigation.
- Product discovery.
- Variant selection.
- Cart and checkout validation.
- Order status presentation.
- Seller product management.
- Inventory and fulfillment concepts.
- Returns and refund workflows.
- Seller operational dashboards.

Do not copy private APIs, endpoints, payloads, database schemas, credentials, or proprietary implementation details.

## 15.2 Evidence Classification

The REA archive includes static APK/DEX/class analysis, manifest information, structural workflow inference, limited runtime observations, and known emulator/runtime limitations.

Use these labels:

- `VERIFIED`: supported by direct validation or reliable evidence.
- `OBSERVED`: directly present in the inspected artifact or observed runtime.
- `INFERRED`: workflow interpretation based on structural evidence.
- `UNKNOWN`: insufficient evidence.
- `NOT_TESTED`: the workflow was not successfully exercised.

A class name or endpoint string is not proof of a complete working workflow.

The REA archive's Seller analysis includes TikTok Shop Seller Center terminology and evidence. Do not automatically attribute every Seller class or workflow to Tokopedia. The official Tokopedia/TikTok Seller Center integration is a separate contextual reference, not proof of the internal identity of an APK.

## 15.3 Adaptation Rules

| Research pattern | Lokara decision | Implementation direction |
|---|---|---|
| Buyer search and product discovery | ADAPT | Local catalog, Store context, filters, and responsive product cards |
| Variant selection | ADOPT | ProductVariant is the purchasable unit |
| Cart and pre-checkout validation | ADOPT | Revalidate price, stock, Store, and address on the backend |
| Order status groups | ADAPT | Use Lokara's canonical Phase 02 lifecycle |
| Seller product creation | ADAPT | Product form, images, options, variants, and moderation |
| Seller order processing | ADAPT | Store-scoped Order list and validated state transitions |
| Inventory management | ADAPT | ProductVariant inventory with atomic backend operations |
| Shipment tracking | ADAPT | Seller-defined shipping and manual tracking for MVP |
| Returns/refunds | ADAPT | Separate ReturnRequest and Refund workflows; simulation only |
| Seller marketing, ads, missions, rewards | DEFER / EXCLUDE | Outside approved MVP scope |
| Digital products and recharge | DEFER | Physical marketplace remains the initial scope |
| Competitor-specific private APIs | EXCLUDE | Implement against Lokara's own backend contracts |
| Competitor UI branding/assets | EXCLUDE | Use Lokara's Harbor Estuary identity |

Research informs implementation quality. It does not override Lokara's approved product scope.

---

# 16. PERFORMANCE AND MAINTAINABILITY

## 16.1 Flutter Performance

- Use `const` widgets where possible.
- Avoid expensive synchronous work in `build()`.
- Use lazy lists and grids for large collections.
- Use stable keys for stateful list items.
- Avoid unnecessary provider invalidation.
- Keep image dimensions predictable.
- Use image caching appropriately.
- Avoid repeated parsing of large payloads on the UI thread.
- Use pagination rather than loading entire histories.
- Profile before applying complex optimizations.

## 16.2 Network Performance

- Request only required columns.
- Debounce search.
- Avoid duplicate requests.
- Cache safe read data.
- Use pagination.
- Refresh after relevant mutations rather than reloading unrelated application data.
- Use timeouts and safe retry policies.
- Do not retry non-idempotent mutations without reconciliation.

## 16.3 Maintainability

- Keep features independently understandable.
- Reuse shared components when behavior and design are genuinely shared.
- Avoid over-generalized base classes.
- Keep provider and repository ownership clear.
- Document non-obvious transaction and security decisions.
- Remove obsolete code only after confirming it has no active references.
- Keep generated files synchronized with their source definitions.

---

# 17. DEFINITION OF DONE

A feature is complete only when all applicable conditions are satisfied.

## 17.1 Requirements

- [ ] Feature ID and requirement traceability are recorded.
- [ ] Scope matches Phase 01.
- [ ] Domain boundaries match Phase 02.
- [ ] Business rules are enforced.
- [ ] No unapproved product behavior was introduced.

## 17.2 Backend

- [ ] Required tables and fields are verified.
- [ ] Grants and RLS are verified.
- [ ] Trusted operations are used where necessary.
- [ ] Transactions and idempotency are correct.
- [ ] Storage access is verified where applicable.
- [ ] Errors are handled safely.
- [ ] No privileged secrets are exposed.

## 17.3 Flutter and UI

- [ ] Screen and navigation behavior match Phase 04.
- [ ] Riverpod state ownership is clear.
- [ ] UI does not directly access Supabase or Drift.
- [ ] Loading, empty, error, and success states exist.
- [ ] Responsive behavior is checked.
- [ ] Accessibility requirements are respected.
- [ ] No placeholder interaction is presented as completed functionality.

## 17.4 Data and Recovery

- [ ] Remote persistence is verified.
- [ ] Local cache behavior is correct where applicable.
- [ ] Offline behavior does not fabricate transaction success.
- [ ] Retry and reconciliation are safe.
- [ ] Historical snapshots remain stable.

## 17.5 Tests and Documentation

- [ ] Relevant unit tests pass.
- [ ] Relevant widget tests pass.
- [ ] Repository/integration tests pass.
- [ ] Security-sensitive behavior is tested.
- [ ] Critical transaction scenarios are tested.
- [ ] `flutter analyze` passes.
- [ ] Relevant documentation is updated.
- [ ] `PROJECT_GUIDANCE.md` and `PROGRESS_TRACKER.md` are synchronized.
- [ ] Remaining limitations are explicitly recorded.

Do not mark a feature complete merely because it compiles or its screen opens.

---

# 18. AGENT EXECUTION AND REPORTING RULES

For every meaningful implementation task:

1. Read the relevant context and upstream specifications.
2. Inspect existing code and actual backend state.
3. Identify dependencies and blockers.
4. Write a short implementation plan.
5. Implement the smallest coherent vertical slice.
6. Run targeted tests.
7. Run `flutter analyze` after meaningful Flutter changes.
8. Verify backend behavior using the appropriate test environment.
9. Review security and error handling.
10. Update relevant documentation and progress records.
11. Report actual evidence and remaining limitations.

Do not:

- Rewrite approved Phase 01 or Phase 02 decisions without approval.
- Implement all features in one large unreviewed change.
- Generate large volumes of placeholder code.
- Bypass RLS to make a feature work.
- Put backend secrets in Flutter.
- Trust client-side financial or inventory values.
- Claim an integration works without testing it.
- Mark a migration deployed without checking the remote database.
- Mark OAuth, payment, or webhook flows verified based only on configuration.
- Hide unresolved blockers to make progress appear higher.

## 18.1 Required Progress Update

After each meaningful task, update:

- `context/PROGRESS_TRACKER.md`
- `context/PROJECT_GUIDANCE.md` when an enduring decision, blocker, or engineering rule changes.

Record:

- Date.
- Feature or task ID.
- Work completed.
- Files changed.
- Backend objects changed, if any.
- Tests and exact results.
- Verification evidence.
- Remaining issues.
- Next actionable task.

Do not overwrite historical progress entries. Append or update the relevant current-status section.

## 18.2 Required Completion Report

Use this format:

```text
TASK:
FEATURE / REQUIREMENT IDs:

IMPLEMENTATION:
- ...

FILES CHANGED:
- ...

BACKEND IMPACT:
- ...

VERIFICATION:
- flutter analyze:
- flutter test:
- integration/E2E:
- database/RLS:
- responsive/accessibility:

CONTRACT STATUS:
- VERIFIED:
- SPECIFIED:
- PROVISIONAL:
- BLOCKED:
- NOT_TESTED:

REMAINING ISSUES:
- ...

NEXT ACTION:
- ...
```

---

# 19. PHASE 05 EXIT CRITERIA

Phase 05 is ready for Phase 06 validation when:

1. Major MVP features have implementation plans and traceability.
2. Buyer, Seller, and Admin workflows are implemented to their approved scope.
3. Flutter architecture and state management are consistent.
4. Repositories and backend operations use verified contracts.
5. Critical transactions use trusted backend operations.
6. Domain invariants are preserved.
7. Authentication and authorization boundaries are respected.
8. Payment Sandbox and MockPaymentProvider are separated correctly.
9. Storage and media workflows are secure.
10. Loading, empty, error, and success states are implemented.
11. Responsive behavior follows Phase 04.
12. Feature-level tests exist and pass.
13. Remaining Phase 03/04 blockers are documented rather than concealed.
14. Progress documentation reflects actual implementation evidence.

Phase 05 completion does not automatically mean the application is production-ready. Phase 06 owns integrated quality, security, performance, and release validation.

---

# 20. FINAL IMPLEMENTATION PRINCIPLES

1. Preserve Phase 01 and Phase 02 as the approved product/domain baseline.
2. Treat Phase 03 and Phase 04 as upstream contracts that must be verified against the actual implementation.
3. Build complete vertical slices, not disconnected screens.
4. Keep UI, application, domain, data, and backend responsibilities separate.
5. Use Riverpod and GoRouter consistently.
6. Keep Supabase as the remote source of truth.
7. Use Drift for approved local persistence, not as a competing transaction authority.
8. Enforce authorization and business invariants on the backend.
9. Use atomic transactions and idempotency for critical operations.
10. Keep Order, Payment, Inventory, Shipment, Return, and Refund lifecycles separate.
11. Treat Shopee/Tokopedia REA findings as evidence and inspiration, never as Lokara's specification.
12. Prefer simple, testable solutions over unnecessary abstractions.
13. Never claim success without verification.
14. Keep `PROJECT_GUIDANCE.md` and `PROGRESS_TRACKER.md` synchronized.

**The implementation objective is a coherent, secure, responsive, maintainable, and verifiable local marketplace—not merely a collection of screens or generated code.**
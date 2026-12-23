# 03 — DATABASE AND BACKEND SPECIFICATION

**Project:** Lokara — Local Marketplace Application  
**Phase:** 03 — Database and Backend  
**Status:** Implemented Baseline — Final Verification Pending  
**Upstream Dependencies:** `01_FOUNDATION_REQUIREMENTS.md`, `02_DOMAIN_DATA_MODEL.md`  
**Primary Stack:** Supabase, PostgreSQL, Supabase Auth, RLS, Storage, Edge Functions, Flutter  
**Region:** `ap-southeast-1`  
**Project Ref:** `xjdninjkieutaqjswfdw`  
**Last Live Review:** 2026-12-23

---

# 1. PURPOSE, AUTHORITY, AND SCOPE

## 1.1 Objective

This specification defines Lokara's authoritative database and backend contracts.

It covers:

- Supabase and PostgreSQL architecture.
- Database schema, relationships, constraints, and indexes.
- Authentication, authorization, RLS, and grants.
- Database functions, triggers, and transactions.
- Catalog, inventory, cart, checkout, and orders.
- Payment, Midtrans Sandbox, and webhook processing.
- Shipping, fulfillment, returns, and simulated refunds.
- Storage ownership and access policies.
- Edge Functions and external integrations.
- Flutter Data API, RPC, repositories, and offline synchronization.
- Migrations, testing, security, and operational verification.

This document must describe both the intended backend contract and the actual live implementation. Clearly distinguish implemented functionality from pending verification.

## 1.2 Specification Authority

Follow this hierarchy:

1. Explicit Product Owner decisions.
2. `01_FOUNDATION_REQUIREMENTS.md`.
3. `02_DOMAIN_DATA_MODEL.md`.
4. This specification.
5. `PROJECT_GUIDANCE.md`.
6. `PROGRESS_TRACKER.md`.
7. `AGENTS.md`.
8. Verified implementation and official technical documentation.

Live implementation evidence must be used to update technical status, not to silently redefine product or domain decisions.

When a conflict exists, identify its source, impact, and required correction. Do not change approved product/domain decisions without authorization.

## 1.3 Approved Product and Domain Decisions

| Area | Decision |
|---|---|
| Roles | Buyer, Seller, Admin |
| Buyer/Seller | Both capabilities may coexist in one account |
| Admin | Platform-level privilege; never self-assigned |
| Store | One primary active Store per Seller in MVP |
| Catalog | Product and ProductVariant are separate |
| Inventory | InventoryBalance, InventoryReservation, StockMovement |
| Cart | One Store per Cart in MVP |
| Order | One Buyer and one Store per Order |
| Checkout | Trusted backend transaction |
| Order snapshots | Preserve historical item, price, address, shipping, and discount values |
| Payment | Provider-neutral Payment domain |
| Initial provider | Midtrans Snap Sandbox only |
| Test fallback | MockPaymentProvider |
| Shipping | Seller-defined flat-rate options |
| Fulfillment | Manual tracking and local pickup |
| Shipment | One Shipment per Order in MVP |
| Returns | Request within three calendar days after delivery |
| Refunds | Simulated/manual workflow; no real financial refund |
| Reviews | Verified purchase; one review per Buyer/Product in MVP |
| Discounts | Simple Store-level discount |
| Language | Indonesian primary, English secondary |
| Currency | IDR |
| Persistence | Supabase source of truth; Drift/SQLite local cache |

## 1.4 Scope

Phase 03 covers backend foundations for identity, Store onboarding, catalog, moderation, inventory, checkout, orders, payments, fulfillment, returns, refunds, reviews, notifications, administration, and integrations.

Do not introduce real payment settlement, real provider refunds, courier aggregator integration, or unrelated infrastructure.

Phase 04–06 remain separate phases. This document defines their backend dependencies but does not authorize their implementation.

---

# 2. RESEARCH AND EVIDENCE RULES

Competitor research is supporting evidence, not an implementation authority.

Use it to validate marketplace workflows and domain boundaries. Do not copy private APIs, proprietary code, internal schemas, undocumented behavior, or competitor-specific architecture.

Use these evidence labels:

- `VERIFIED`: Directly supported by inspection or successful testing.
- `IMPLEMENTED`: Code or migration exists.
- `DEPLOYED`: Change exists in the remote project.
- `OBSERVED`: Behavior or configuration was directly observed.
- `INFERRED`: Reasonable interpretation, not directly verified.
- `UNKNOWN`: Insufficient evidence.
- `NOT_TESTED`: Required behavioral test has not been performed.
- `PENDING`: Work remains.
- `BLOCKED`: An external or technical dependency prevents completion.

Never describe an inferred or untested behavior as verified.

---

# 3. APPROVED BACKEND ARCHITECTURE

## 3.1 Technology Responsibilities

| Component | Responsibility |
|---|---|
| Flutter/Dart | UI and client workflows |
| Riverpod | State management and dependency injection |
| GoRouter | Navigation and route guards |
| Supabase Auth | Authentication |
| PostgreSQL | Authoritative business data |
| RLS and grants | Database authorization |
| Database functions | Atomic domain operations |
| Triggers | Database-enforced derived operations |
| Edge Functions | Trusted orchestration and external integrations |
| Supabase Storage | Product media and private evidence |
| Drift/SQLite | Local cache and permitted pending operations |
| FCM | Push notification delivery |
| Midtrans Snap Sandbox | Initial payment adapter |
| MockPaymentProvider | Deterministic payment tests |

PostgreSQL is the remote source of truth. Drift must never be treated as proof that a remote transaction succeeded.

Checkout, payment, inventory reservation, and other stock-sensitive operations require a successful backend connection.

## 3.2 Architecture Rules

- Flutter must not be authoritative for prices, stock, payment status, or privileged roles.
- PostgreSQL must enforce integrity and transactional invariants.
- RLS and database grants must enforce access restrictions.
- Database functions must own operations requiring atomic multi-table changes.
- Edge Functions must handle trusted orchestration, provider communication, secrets, and webhook verification.
- Do not duplicate transactional database logic in Edge Functions.
- Never expose privileged credentials to Flutter.

---

# 4. SUPABASE PROJECT AND LIVE ENVIRONMENT

## 4.1 Existing Live Project

The following values are the current known project baseline:

| Configuration | Live Value |
|---|---|
| Project | Lokara |
| Project Ref | `xjdninjkieutaqjswfdw` |
| Region | `ap-southeast-1` |
| Project Status | `ACTIVE_HEALTHY` |
| PostgreSQL | `17.12.0.009` |
| PostGIS | `3.3.7` |
| Authentication | Supabase Auth |
| Backend | Supabase Data API and Edge Functions |

The project already contains application data, database objects, migrations, Storage configuration, and deployed Edge Functions.

**Never treat the remote project as an empty database. Never create a replacement project to bypass an existing issue.**

Before any remote operation, inspect the actual state and dependencies.

## 4.2 Environment Strategy

| Environment | Purpose |
|---|---|
| Local | Migration development and automated tests |
| Development/Test | Integration and behavioral testing |
| Hosted project | Existing Lokara backend |

Do not assume that a separate staging project exists.

Never run destructive tests against live application data.

## 4.3 Client Configuration

Flutter may contain only the Supabase URL and publishable key.

Never place the following in Flutter:

- Supabase service-role or secret key.
- Database password.
- Midtrans Server Key.
- Webhook signature secret.
- FCM service-account private key.
- Other privileged credentials.

A publishable key does not replace RLS or database privileges.

## 4.4 Secret Management

Use Supabase Edge Function secrets for provider credentials.

Never print, commit, expose, or return secret values.

Use Sandbox credentials only. Do not silently switch between Sandbox and Production.

Production payment mode is outside this project's scope.

---

# 5. POSTGRESQL SCHEMA AND PHYSICAL DATA MODEL

## 5.1 Schema Rules

Use `public` for application tables unless a documented architectural reason requires another schema.

Use the existing `extensions` schema for extensions already installed there. Do not move or recreate an extension without verifying ownership and dependencies.

The live project contains application tables, PostGIS objects, functions, triggers, indexes, and policies. The actual remote catalog is authoritative for deployment status.

Do not assume that a conceptual table in this specification exists remotely. Verify it against the live schema and migration history.

## 5.2 Common Column Conventions

Use consistent conventions for:

- UUID primary keys where appropriate.
- `created_at` and `updated_at`.
- Explicit ownership references.
- Foreign keys and deletion behavior.
- Status fields with controlled allowed values.
- Monetary values using appropriate exact numeric types.
- Explicit currency values.
- Historical snapshots for transaction records.

Do not add redundant fields merely to simplify one UI screen.

## 5.3 Domain Table Inventory

Maintain the approved domain model and verify its physical implementation against the live database.

Required domain areas include:

**Identity and authorization**
- `user_profiles`
- `user_roles`

**Store management**
- `stores`
- `store_members`
- `store_verifications`
- `store_operating_hours`
- `store_closures`

**Catalog**
- `categories`
- `products`
- `product_variants`
- `product_options`
- `product_option_values`
- `product_images`
- `product_moderation_records`

**Inventory**
- `inventory_balances`
- `inventory_reservations`
- `stock_movements`

**Location and address**
- `addresses`
- Address snapshots
- `service_areas`

**Wishlist and cart**
- `wishlists`
- `wishlist_items`
- `carts`
- `cart_items`

**Orders and payments**
- `orders`
- `order_items`
- `order_status_events`
- `payments`
- `payment_attempts`
- `payment_events`

**Fulfillment and financial adjustments**
- `shipping_options`
- `shipments`
- `shipment_events`
- `return_requests`
- `return_items`
- `refunds`

**Other application features**
- `reviews`
- `discounts`
- `notifications`
- `device_registrations`
- `moderation_cases`
- `admin_audit_logs`

This is the domain inventory, not a claim that every listed object has been verified in the current remote schema. Record missing, renamed, merged, or intentionally deferred objects explicitly.

## 5.4 Existing Location and PostGIS Dependency

The live application uses PostGIS.

The known application dependency is:

- `public.stores.location` uses the `geography` type.
- PostGIS is installed in the `public` schema.
- The extension is owned by `supabase_admin`.
- The live `public.spatial_ref_sys` object is extension-owned and currently reports RLS disabled.

This is an accepted platform limitation for the current project.

**Mandatory restrictions:**

- Do not drop or recreate PostGIS.
- Do not use `DROP EXTENSION ... CASCADE`.
- Do not remove or recreate `stores.location`.
- Do not remove dependent indexes or functions.
- Do not attempt ownership escalation using `SET ROLE supabase_admin`.
- Do not use triggers or application workarounds to bypass extension ownership.
- Do not repeatedly retry owner-only RLS or REVOKE operations on extension-owned objects.
- Do not request a provider Support migration as a prerequisite for continuing the project.

Keep application-owned tables protected by their own RLS and grants. Treat the extension-owned `spatial_ref_sys` finding separately from application-table authorization.

---

# 6. RELATIONSHIPS, CONSTRAINTS, AND DATA INTEGRITY

## 6.1 Important Cardinalities

Preserve the approved MVP relationships:

- Auth User → UserProfile: 1 to 0..1.
- User → UserRole: 1 to many.
- Seller → primary active Store: 1 to 0..1.
- Store → Product: 1 to many.
- Product → ProductVariant: 1 to many.
- ProductVariant → InventoryBalance: 1 to 1.
- ProductVariant → InventoryReservation: 1 to many.
- Buyer → Cart: 1 to many.
- Cart → CartItem: 1 to many.
- Buyer → Order: 1 to many.
- Order → OrderItem: 1 to many.
- Order → Payment: 1 to 0..many.
- Payment → PaymentAttempt: 1 to many.
- Payment → PaymentEvent: 1 to many.
- Order → Shipment: 1 to 0..1.
- Shipment → ShipmentEvent: 1 to many.
- Payment → Refund: 1 to 0..many.
- Buyer → Product Review: one review per Product in MVP.

Enforce cardinalities through appropriate constraints, unique indexes, foreign keys, and trusted operations.

## 6.2 Required Constraints

At minimum, enforce:

- Positive order and cart quantities.
- Positive product prices.
- Nonnegative fees and totals.
- Valid ratings.
- Nonnegative inventory.
- Reserved quantity not exceeding on-hand quantity.
- Valid payment and order amounts.
- Valid status transitions.
- Valid currency.
- Valid reservation expiration.
- Valid Store membership.
- Valid Product/Variant relationships.
- Valid shipping and return eligibility.
- Refund amount not exceeding the refundable amount.

## 6.3 Unique Constraints

Enforce the appropriate uniqueness rules for:

- Profile per Auth User.
- Store slug.
- One primary active Store per Seller.
- Product slug within Store.
- SKU within Store.
- Inventory balance per ProductVariant.
- Wishlist item per Wishlist/Product.
- Active Cart per Buyer/Store.
- Cart item per Cart/Variant.
- Order number.
- Order idempotency key within its defined scope.
- Payment attempt number per Payment.
- Provider event identity.
- One Shipment per Order.
- Review per Buyer/Product.

### Payment and Refund Live Contract

The live backend includes:

- `payments.idempotency_key`.
- Unique order/idempotency protection.
- A partial uniqueness rule for one active Payment per Order.
- Payment initiation replay and race protection.
- Support for multiple cumulative Refund records.
- Partial and full refund states.

Do not restore a unique index that prevents multiple refund records for one Payment.

Refund totals must be validated against the remaining refundable amount.

## 6.4 Historical Integrity

Do not cascade-delete financial or historical transaction records.

Preserve:

- Order and OrderItem snapshots.
- Payment and PaymentEvent history.
- Shipment and ShipmentEvent history.
- StockMovement history.
- Refund records.
- AdminAuditLog records.

Use RESTRICT, archival, or controlled deletion where appropriate.

---

# 7. INDEXING AND QUERY PERFORMANCE

Use indexes based on actual query patterns.

Review:

- Foreign-key access paths.
- Store and Product listing.
- Product search and filtering.
- Cart and Order retrieval.
- Payment and webhook lookup.
- Inventory reservation expiration.
- Shipment tracking.
- RLS policy lookup paths.

Avoid duplicate, unused, or unnecessary indexes.

The live Security/Performance review has reported unused indexes and unindexed foreign keys. These are review candidates, not automatic instructions to create or remove indexes.

Do not mass-create indexes or drop unused indexes without checking workload, constraints, and dependencies.

For location search, preserve the existing PostGIS dependency and inspect the actual geography indexes before changing anything.

---

# 8. AUTHENTICATION AND AUTHORIZATION

## 8.1 Authentication

Supabase Auth owns authentication and session identity.

Use `auth.uid()` as the trusted current-user identity.

Never trust client-supplied user IDs for operations that should act on the authenticated user.

## 8.2 User Initialization

Profile initialization must be idempotent.

- Create or reconcile the user's profile.
- Assign only permitted default roles.
- Never assign Admin through signup metadata.
- Handle retries without duplicate profile or role records.

## 8.3 Buyer and Seller Coexistence

Buyer and Seller capabilities may coexist in one account.

A Seller must also have valid Store ownership or membership for Store operations.

Role-aware UI is not an authorization boundary.

## 8.4 Store Onboarding

A Seller may create and manage permitted draft Store information before verification.

Publishing restrictions must be enforced by trusted backend logic.

Store verification is Admin-managed. A Seller cannot approve their own verification.

## 8.5 Admin Authorization

Admin is a platform-level privilege.

Never trust client route access, Flutter role selection, user-editable metadata, or request-body role values.

Privileged operations must be auditable.

---

# 9. ROW LEVEL SECURITY AND DATABASE PRIVILEGES

## 9.1 Mandatory Rules

Every application table exposed through the Data API requires an explicit security design.

Use RLS, least-privilege grants, and default-deny behavior.

RLS and grants are separate authorization layers. Both must be reviewed.

Do not weaken security to resolve a Flutter client issue.

## 9.2 Authorization Layers

1. Authentication.
2. Schema and table privileges.
3. Column privileges where necessary.
4. RLS policies.
5. Trusted function authorization.
6. Business-state validation.
7. Audit logging for privileged operations.

## 9.3 Access Contract

- Guests may read only intentionally public data.
- Buyers may access their own profile, cart, orders, payments, and eligible reviews.
- Sellers may manage only authorized Store resources.
- Admins may perform explicitly authorized platform operations.
- Private verification evidence must not be publicly accessible.
- Ordinary users must not directly modify authoritative inventory, payment, or audit records.

## 9.4 Ownership Rules

- Profiles: users access only permitted fields of their own profile.
- Roles: users cannot assign or revoke privileged roles.
- Stores: access requires ownership or authorized membership.
- Products: Seller access requires authorization for the owning Store.
- Inventory: authoritative changes use trusted operations.
- Carts and wishlists: Buyer ownership is mandatory.
- Orders: Buyer and Seller access is restricted to their respective relationship.
- Payments: provider state changes use trusted processing.
- Shipments: access follows Order ownership and Store authorization.
- Returns/refunds: enforce Buyer, Order, Payment, and Store relationships.
- Reviews: enforce verified purchase and review eligibility.
- Notifications: users access their own records.
- Audit logs: ordinary clients cannot directly insert, update, delete, or truncate records.

## 9.5 Policy Design

Use explicit policies for SELECT, INSERT, UPDATE, and DELETE.

For UPDATE, review both `USING` and `WITH CHECK`.

Avoid broad permissive policies and unnecessary overlapping policies.

Test anonymous, authenticated owner, authenticated non-owner, Buyer, Seller, and Admin access where applicable.

## 9.6 Database Grants

Review:

- Schema USAGE.
- Table SELECT, INSERT, UPDATE, DELETE.
- TRUNCATE, REFERENCES, and TRIGGER.
- Sequence privileges.
- Column-level privileges.
- Function EXECUTE.
- Default privileges.

Do not grant broad privileges merely to make client code work.

## 9.7 Live Security Review — 2026-12-23

The latest known Security Advisor review reported:

| Category | Result |
|---|---|
| Critical | 1 |
| Warning | 6 |
| Informational | 2 |

The findings must be interpreted by object ownership and actual exploitability, not by count alone.

### Accepted platform limitation

The remaining Critical finding concerns `public.spatial_ref_sys`:

- It is associated with PostGIS.
- It is extension-owned.
- RLS is disabled.
- The extension is required by the application's geography dependency.

Disposition: `ACCEPTED_PLATFORM_LIMITATION`.

Do not attempt unsafe ownership or extension changes.

### Warning categories

The review identified:

- Three anonymous-executable PostGIS `st_estimatedextent` SECURITY DEFINER overloads.
- Fourteen authenticated-executable application SECURITY DEFINER functions.
- Leaked Password Protection disabled.
- RLS initialization-plan findings.
- Multiple permissive policy findings.
- PostGIS installed in `public`.

Do not automatically classify every finding as an exploitable vulnerability.

The application SECURITY DEFINER functions were audited in the latest review:

- `search_path=''` was configured.
- Owner was verified as `postgres`.
- Anonymous execution was disabled.
- Execution grants were limited to intended roles.
- Some authenticated RPC execution is intentional.

Leaked Password Protection is disabled because it is a plan-limited feature. Treat it as an accepted plan limitation, not a reason to introduce unsafe custom authentication logic.

RLS initialization-plan and multiple-permissive-policy findings should be reviewed individually. Fix only when behavior and authorization remain correct.

### Informational findings

The review also reported unindexed foreign keys and unused indexes.

Prioritize by actual query patterns and workload. Do not mass-fix them.

---

# 10. DATABASE FUNCTIONS AND TRANSACTION BOUNDARIES

## 10.1 General Rules

Use PostgreSQL functions for operations requiring atomic multi-table changes.

Every trusted operation must:

- Derive actor identity from trusted context.
- Validate authorization and business state.
- Validate input.
- Lock affected records where required.
- Apply related changes transactionally.
- Record required history and audit events.
- Be idempotent where retries are possible.
- Return safe structured results.
- Reject invalid or stale transitions.

Avoid generic privileged functions that can mutate arbitrary tables or columns.

## 10.2 Required Operations

Maintain and verify these operations:

### `create_order_from_cart`

- Authenticate Buyer.
- Validate Cart, Store, Product, and Variant.
- Recalculate prices and discounts.
- Validate shipping and address/pickup choice.
- Validate stock.
- Reserve inventory atomically.
- Create Order and immutable OrderItem snapshots.
- Record history.
- Handle identical idempotent retries safely.

### `initiate_payment`

- Authenticate Buyer.
- Verify Order ownership and payable state.
- Use authoritative amount and currency.
- Persist and enforce idempotency.
- Create or reuse PaymentAttempt.
- Protect against duplicate and concurrent initiation.

### `process_payment_event`

- Accept only verified provider events.
- Validate event identity, Order, Payment, amount, and currency.
- Reject duplicate processing.
- Handle legitimate subsequent events.
- Prevent stale state regression.
- Lock affected Payment, Order, and inventory records.
- Apply financial and inventory transitions atomically.
- Record processing outcome.

### `transition_order`

- Validate actor and resource authorization.
- Enforce the canonical Order transition matrix.
- Prevent Sellers from processing unpaid Orders.
- Protect financial snapshots.
- Record actor, reason, and transition history.

### `release_expired_reservations`

- Process only eligible expired reservations.
- Use safe row locking and bounded batches.
- Skip paid Orders.
- Release each active reservation exactly once.
- Maintain inventory consistency.

### `adjust_inventory`

- Verify Store authorization.
- Lock the authoritative balance.
- Prevent negative stock.
- Record StockMovement and actor/reason.

### `simulate_order_cancellation`

- Validate cancellation eligibility.
- Release active reservations exactly once.
- Prevent invalid paid/fulfilled Order cancellation.
- Record Order and inventory history.

### `simulate_refund`

- Validate Payment and return eligibility.
- Validate cumulative refundable amount.
- Support multiple refund records.
- Prevent duplicate or excessive refunds.
- Never call a real provider refund endpoint.

### Other trusted operations

- `verify_store`: Admin-only, with reviewer and decision history.
- `publish_product`: validate Store, verification, Product completeness, variants, and moderation.
- `create_review`: validate delivered Order, Buyer ownership, rating, and uniqueness.

## 10.3 Inventory Invariants

```text
available_quantity = on_hand_quantity - reserved_quantity
```

Always enforce:

```text
on_hand_quantity >= 0
reserved_quantity >= 0
reserved_quantity <= on_hand_quantity
```

A reservation can become consumed or released only once.

Successful payment consumes the matching active reservation exactly once.

Failure, expiry, or eligible cancellation releases it exactly once.

Paid Orders must not be released by expiration workers.

## 10.4 Payment and Order Invariants

Payment and Order are separate state machines.

A successful Payment must not regress to pending, failed, expired, or cancelled because of a late provider event.

A late event must not invalidate a paid Order.

Refund state must not erase the original successful Payment history.

Every state transition must be auditable.

## 10.5 Concurrency and Locking

For checkout:

1. Lock affected inventory balances.
2. Lock in deterministic ProductVariant ID order.
3. Recheck availability after acquiring locks.
4. Create reservations and Order records atomically.
5. Commit before external provider communication.

For payment processing:

1. Identify the provider event.
2. Lock Payment and Order.
3. Check duplicate processing.
4. Validate current state and provider semantics.
5. Apply changes atomically.

For scheduled work, use bounded batches and `SKIP LOCKED` where appropriate.

## 10.6 Live Payment Atomicity Remediation

The live payment/inventory path includes a deployed atomicity remediation.

The verified implementation contract includes:

- Payment, Order, and inventory records are locked in the active processing path.
- Expected inventory balance rows are validated.
- Reservation, balance, and StockMovement updates occur transactionally.
- `GET DIAGNOSTICS ROW_COUNT` is compared against the expected distinct variant count.
- A mismatch raises an exception and rolls back the transaction.
- Late-payment processing aggregates OrderItems by Variant and validates the required inventory rows.

The associated acceptance test reported **24/24 passing**.

This is evidence of the tested acceptance cases, not proof of full live concurrency and rollback behavior under every production race condition. Full database concurrency/rollback E2E remains a verification item.

## 10.7 Idempotency

Persist and enforce idempotency keys for retryable operations.

At minimum cover:

- Checkout.
- Payment initiation.
- Provider event processing.
- Reservation release.
- Cancellation.
- Refund simulation.

Define key scope, uniqueness, retention, retry behavior, conflicting reuse, and concurrent request handling.

Never claim idempotency merely because a request accepts an idempotency parameter.

---

# 11. MIDTRANS PAYMENT INTEGRATION

## 11.1 Approved MVP Direction

Use Midtrans Snap Sandbox only.

Use `MockPaymentProvider` for deterministic tests.

Do not enable Production mode or real financial settlement.

Keep the Payment domain provider-neutral.

## 11.2 Payment Initiation

The authenticated `initiate-payment` Edge Function must:

- Verify Buyer identity and Order ownership.
- Verify Order payable state.
- Use authoritative amount and currency.
- Call the trusted database operation.
- Create or reuse PaymentAttempt.
- Call Midtrans Sandbox.
- Persist safe provider references.
- Return the Snap token or redirect information.

Do not hold a database transaction open during the external provider call.

## 11.3 Webhook Verification

The webhook is the authoritative external payment confirmation path.

Midtrans signature verification uses:

```text
SHA512(order_id + status_code + gross_amount + ServerKey)
```

Preserve the original `gross_amount` string representation when computing the signature.

Do not convert it to a number before signature verification.

Validate:

- Required fields and types.
- Signature.
- Order reference.
- Stored Payment amount and currency.
- `status_code`.
- `transaction_status`.
- `fraud_status` where applicable.

Never trust Flutter callbacks or redirect parameters as payment confirmation.

Unknown, invalid, or unsafe provider states must not settle an Order.

## 11.4 Webhook Live Status

The latest known deployed Midtrans webhook is **version 22**, active on 2026-12-23.

Its documented security contract includes:

- `verify_jwt=false` for the public provider webhook endpoint.
- Mandatory Midtrans signature verification.
- Strict payload validation.
- Idempotent provider-event processing.
- Fraud-status validation.
- No settlement based solely on an unverified request.

The webhook must reject `deny`, `challenge`, and unknown fraud outcomes from settlement/capture processing. Handle accepted and missing fraud status only according to the validated provider contract.

`authorize` must remain pending; it must not be treated as settlement.

Deployment does not prove complete Sandbox E2E behavior. Full Midtrans Sandbox E2E remains pending until verified with actual provider transactions and webhook delivery.

## 11.5 Provider Event Idempotency

Use a persisted unique provider event identity.

The live implementation uses insert-first conflict handling:

```sql
ON CONFLICT (provider, provider_event_id) DO NOTHING
```

Duplicate events must not apply financial or inventory effects twice.

A provider transaction ID alone may not uniquely identify every status notification.

## 11.6 Out-of-Order Events

Prevent:

- Late pending events from regressing paid state.
- Late failure/expiry events from cancelling paid Orders.
- Duplicate settlement from consuming inventory twice.
- Earlier events from overwriting newer authoritative state.

---

# 12. STORAGE SECURITY AND OBJECT OWNERSHIP

## 12.1 Existing Bucket Contract

The current Storage implementation must be inspected before changing bucket names or object paths.

The existing `product_images` bucket is private and has a 5 MB upload limit with JPEG, PNG, and WebP MIME restrictions.

Its current ownership policy set includes user-owned INSERT, SELECT, UPDATE, and DELETE access.

Do not replace this existing bucket with the older conceptual `product-media` design without a coordinated migration and application update.

Other private evidence buckets must follow the approved feature scope and actual deployed configuration.

## 12.2 Object Ownership

Product image operations must verify the actual Store/Product ownership relationship.

Private evidence must remain private.

Never authorize an object only because its path contains a user-supplied ID.

Use Storage RLS and relational ownership validation.

## 12.3 Storage Tests

Verify:

- INSERT.
- SELECT.
- UPDATE.
- DELETE.
- Signed URL creation and download.
- Cross-account denial.
- Wrong Store/Product relationship denial.
- Unauthorized private evidence access.

Do not expose private objects through public URLs.

---

# 13. EDGE FUNCTIONS

## 13.1 Required Functions

At minimum:

- `initiate-payment`
- `midtrans-webhook`

Additional functions must have a documented trusted orchestration responsibility.

## 13.2 Security

Authenticated functions must verify JWT and resource ownership.

Public provider webhooks may use `verify_jwt=false` only when the provider cannot supply a Supabase JWT and the endpoint performs mandatory provider signature verification.

Validate payloads, apply safe timeouts, and return safe errors.

## 13.3 Service Role

Use service-role credentials only in trusted backend execution environments.

Never expose them to Flutter.

When service role bypasses RLS, the Edge Function must explicitly validate the complete actor/resource authorization chain.

## 13.4 Deployment and Source Parity

A deployed function version is not proof that the local source matches it.

Record and verify:

- Local function source.
- Deployed function version.
- Deployment timestamp.
- JWT verification configuration.
- Required secret names (never secret values).
- Runtime behavior.
- Error and webhook logs.

Local-versus-deployed source parity remains a verification requirement unless direct comparison evidence is recorded.

---

# 14. DATA API AND FLUTTER ACCESS

## 14.1 Data API

Use the Data API for authorized CRUD operations.

Use RPC for trusted operations requiring atomicity or business invariants.

Do not expose privileged database functions to anonymous users.

Review function execution grants and schema exposure.

## 14.2 Flutter Repositories

Repositories must:

- Use authenticated Supabase sessions.
- Map remote records into domain models.
- Handle safe errors and pagination.
- Respect RLS.
- Avoid trusting client-calculated financial values.
- Use RPC for protected operations.
- Keep local cache separate from remote confirmation.

## 14.3 Realtime

Subscribe only to data required by the active feature.

RLS must still restrict visibility.

Do not use Realtime as a substitute for authoritative transaction confirmation.

## 14.4 Views and RPCs

Review view security semantics and function grants.

A view must not unintentionally bypass underlying authorization.

A SECURITY DEFINER function must have a justified purpose, safe `search_path`, restricted execution grants, and validated inputs.

---

# 15. HYBRID OFFLINE-FIRST AND SYNCHRONIZATION

Supabase remains the remote source of truth.

Drift/SQLite stores permitted cache and pending operations.

- Mark unconfirmed operations as pending.
- Do not show locally queued checkout/payment as successful.
- Do not perform offline stock reservation or payment settlement.
- Define retry and conflict behavior.
- Prevent duplicate operations after reconnect.
- Preserve server-confirmed timestamps and states.

Transaction-sensitive operations require connectivity.

---

# 16. MIGRATION AND VERSION CONTROL

## 16.1 Migration Authority

All schema changes must be represented by version-controlled SQL migrations.

Local migration files and remote migration history must be reconciled.

A local migration file does not prove deployment.

A remote schema object does not prove that the corresponding local migration is reproducible.

## 16.2 Before Any Migration

Inspect:

- Local migration files.
- Remote migration history.
- Actual remote schema.
- Existing data and dependencies.
- Functions and triggers.
- Grants and policies.
- Indexes and constraints.
- Storage dependencies.

Compare migration effects, not only filenames or version counts.

## 16.3 Safe Migration Rules

- Prefer additive migrations.
- Preserve existing data.
- Use explicit constraints and indexes.
- Keep backfills bounded and recoverable.
- Avoid long locks and unnecessary table rewrites.
- Do not silently edit deployed migrations.
- Use corrective migrations for deployed changes.
- Never run `db reset` against live data.
- Never blindly run `db push` when migration history is inconsistent.
- Never delete or repair remote migration history without a verified reconciliation plan and explicit authorization.

## 16.4 Migration Parity Status

Migration parity is **NOT YET VERIFIED**.

Previous reports of equal local and remote migration counts are not sufficient proof of parity.

Verify:

1. Every local migration against its remote counterpart.
2. Duplicate or conflicting timestamps.
3. Missing local or remote versions.
4. Actual schema effects.
5. Whether deployed changes are represented locally.
6. Whether a clean environment can reproduce the intended schema.

Do not claim local and remote schemas are identical until this comparison is complete.

---

# 17. DATABASE TESTING AND SECURITY VALIDATION

## 17.1 Test Strategy

Separate:

- SQL/unit tests.
- RLS behavioral tests.
- Database integration tests.
- Concurrency and rollback tests.
- Edge Function tests.
- Midtrans Sandbox E2E.
- Flutter repository and workflow tests.

A passing SQL test does not prove the entire live integration works.

## 17.2 RLS Test Matrix

Test anonymous, authenticated owner, authenticated non-owner, Buyer, Seller, and Admin.

Verify both allowed and denied operations.

Use at least two real accounts for cross-account tests.

## 17.3 Inventory and Checkout Tests

Test:

- Available and insufficient stock.
- Concurrent checkout.
- Duplicate checkout.
- Reservation expiry.
- Payment success.
- Payment failure.
- Cancellation.
- Exact-once stock consumption and release.
- Rollback when expected inventory rows are missing.

## 17.4 Payment Tests

Test:

- Valid and invalid signatures.
- Original `gross_amount` string handling.
- Amount/currency mismatch.
- Duplicate provider events.
- Out-of-order events.
- Fraud status.
- Provider timeout.
- Payment initiation replay.
- Multiple payment attempts.
- Cumulative and partial refund simulation.

## 17.5 Storage Tests

Test all permitted operations and cross-account denials.

Verify that private objects cannot be read without authorization.

## 17.6 Function Security Tests

Review every SECURITY DEFINER function:

- Owner.
- `search_path`.
- Execution grants.
- Input validation.
- Authorization.
- Dynamic SQL safety.
- Intended exposed roles.

Do not classify functions as vulnerable solely because they use SECURITY DEFINER.

## 17.7 Security Advisor Review

Record each finding with:

- Object and schema.
- Finding category.
- Ownership.
- Actual exposure.
- Exploitability assessment.
- Remediation or accepted limitation.
- Verification evidence.

Do not mass-fix findings without understanding their impact.

---

# 18. OPERATIONAL SECURITY AND MAINTAINABILITY

## 18.1 General Security

- Keep secrets out of client code and logs.
- Use least privilege.
- Validate untrusted inputs.
- Preserve audit trails.
- Apply safe timeouts and bounded retries.
- Do not expose internal SQL errors or stack traces.
- Protect personal and payment information.

## 18.2 SECURITY DEFINER

Every SECURITY DEFINER function must have a documented purpose, trusted owner, safe `search_path`, limited execution grants, and explicit authorization checks.

Review anonymous and authenticated execution separately.

## 18.3 Audit and Logging

Use structured logs and correlation IDs across Flutter, Edge Functions, database operations, and provider requests.

Do not log secrets or unnecessary personal/payment data.

## 18.4 Performance

Use bounded pagination, selective columns, query-plan review, appropriate indexes, efficient RLS helpers, and bounded background processing.

Do not mass-add indexes or remove unused indexes without workload evidence.

---

# 19. LIVE IMPLEMENTATION STATUS AND REMAINING VERIFICATION

This section records the known live baseline as of **2026-12-23**.

## 19.1 Resolved Critical Issues

### CRIT-01 — Payment amount validation

Status: `RESOLVED / DEPLOYED / VERIFIED`.

- Migration: `20261223014211_fix_process_payment_regex.sql`.
- The payment amount validation regex was corrected.
- `'200.00'` passes the intended decimal validation.
- Integer values pass.
- Invalid nonzero fractional values are rejected by the split-part guard.
- Helper `_t_regex` had zero dependents, was rewritten with a bracket-class regex, uses `search_path=''`, and has execution revoked from PUBLIC, anon, and authenticated.

### CRIT-02 — Payment and inventory atomicity

Status: `RESOLVED / DEPLOYED / ACCEPTANCE TESTED`.

- Migration: `20261223015026_fix_payment_atomicity.sql`.
- Active payment processing locks relevant Payment, Order, and inventory records.
- Expected balance rows are validated.
- Reservation, balance, and stock movement changes are transactional.
- Row counts are checked against expected distinct variants.
- Mismatches raise exceptions and roll back.
- Late-payment inventory processing validates aggregated variant quantities.
- Acceptance tests: 24/24 passing.

Full live concurrency and rollback E2E remains pending.

### CRIT-03 — PostGIS extension-owned RLS finding

Status: `ACCEPTED_PLATFORM_LIMITATION`.

Do not attempt unsafe extension ownership changes or destructive workarounds.

## 19.2 Resolved Major Issues

The latest known implementation includes:

| ID | Area | Known Result |
|---|---|---|
| MAJ-01 | Payment idempotency | Persisted key and uniqueness protections implemented; full Sandbox E2E pending |
| MAJ-02 | Payment initiation | Order locking, replay handling, and race protection implemented |
| MAJ-03 | Refund records | Multiple cumulative refunds supported; partial/full refund states supported |
| MAJ-04 | Admin audit logs | Authenticated SELECT is protected by admin-only RLS; Buyer returns no rows |
| MAJ-05 | SECURITY DEFINER | Fourteen application functions audited; safe search path and restricted grants verified |
| MAJ-06 | Webhook event idempotency | Insert-first conflict handling implemented |
| MAJ-07 | `_t_regex` | Zero dependents; rewritten and execution revoked from ordinary roles |

Do not reintroduce already-resolved issues without new evidence.

## 19.3 Edge Function Status

- Midtrans webhook version 22 is the latest known active deployment.
- `verify_jwt=false` is intentional for the public webhook endpoint.
- Provider signature verification remains mandatory.
- Full Sandbox transaction and webhook E2E remains pending.
- Local-versus-deployed Edge Function source parity remains pending verification.

## 19.4 Remaining Verification Items

The following must not be marked complete without evidence:

1. Local/remote migration parity.
2. Local/deployed Edge Function source parity.
3. Two-account RLS behavioral tests.
4. Full Storage ownership and cross-account tests.
5. Auth and OAuth integration verification.
6. Database grants and column-level privilege review.
7. Cron/scheduled job behavior and authorization.
8. Flutter-to-backend CRUD and synchronization round-trip.
9. Full Midtrans Sandbox E2E.
10. Live database concurrency and rollback E2E.
11. Final Security Advisor disposition.
12. Documentation and implementation consistency.

Record exact evidence, date, test result, and blocker for each item.

---

# 20. IMPLEMENTATION AND VERIFICATION ORDER

For future Phase 03 work, follow this order:

1. Inspect repository, project guidance, and Phase 01–02 contracts.
2. Inspect actual live schema, migration history, policies, grants, functions, Storage, and Edge Functions.
3. Build a gap matrix between specification, local implementation, and live implementation.
4. Reconcile migrations without destructive history manipulation.
5. Verify schema and constraints.
6. Verify Auth, roles, RLS, grants, and SECURITY DEFINER functions.
7. Verify Storage ownership and policies.
8. Verify inventory, checkout, Order, and payment transactions.
9. Verify Midtrans Sandbox initiation and webhook behavior.
10. Verify Edge Function source/deployment parity.
11. Run integration, security, concurrency, and Flutter tests.
12. Update evidence, documentation, and acceptance status.

Do not repeat resolved remediation work without identifying a new defect.

---

# 21. SUPABASE PLUGIN, SKILLS, MCP, AND CLI

`AGENTS.md` is the authoritative guide for plugins, skills, MCP, and CLI.

Before using Supabase tools:

1. Read the mandatory Supabase skill.
2. Discover currently available MCP tools.
3. Confirm the correct project reference.
4. Inspect tool permissions and operation impact.
5. Prefer read-only inspection before modification.
6. Use narrow SQL queries.
7. Verify remote state after every authorized deployment.

Follow the installed CLI version and official Supabase documentation.

Never assume an old tool name, schema, or capability is still available.

Never expose credentials in tool output or documentation.

---

# 22. FINAL ACCEPTANCE CRITERIA

Phase 03 may be marked `IMPLEMENTATION_COMPLETE` only when the defined implementation scope exists.

It may be marked `FINAL_VERIFIED` only when the required verification evidence is complete or every remaining limitation has been explicitly accepted.

## 22.1 Database

- [ ] Schema matches the approved Phase 02 domain model.
- [ ] Relationships and constraints are enforced.
- [ ] Historical snapshots are protected.
- [ ] Migration history is reconciled.
- [ ] Local and remote schema parity is verified.

## 22.2 Security

- [ ] Auth identity mapping works.
- [ ] Buyer/Seller coexistence is supported.
- [ ] Admin privilege is protected.
- [ ] Application RLS is reviewed.
- [ ] Grants and column write surfaces follow least privilege.
- [ ] SECURITY DEFINER functions are audited.
- [ ] Storage ownership is verified.
- [ ] Cross-account denial tests pass.
- [ ] Security Advisor findings are resolved or dispositioned.

## 22.3 Transactions

- [ ] Checkout is atomic and idempotent.
- [ ] Inventory reservation is concurrency-safe.
- [ ] Payment success consumes reservations exactly once.
- [ ] Failure, expiry, and cancellation release reservations correctly.
- [ ] Paid Orders cannot be invalidated by stale events.
- [ ] Refund simulation cannot trigger real settlement.

## 22.4 Integrations

- [ ] Midtrans Sandbox initiation works.
- [ ] Webhook signature verification is correct.
- [ ] Provider fraud and status semantics are validated.
- [ ] Duplicate and out-of-order events are safe.
- [ ] Edge Function source and deployment are reconciled.
- [ ] Required secrets are configured.
- [ ] Storage authorization tests pass.

## 22.5 Quality

- [ ] SQL and RLS tests pass.
- [ ] Two-account tests pass.
- [ ] Checkout concurrency and rollback tests pass.
- [ ] Payment and webhook tests pass.
- [ ] Storage tests pass.
- [ ] Flutter analysis and relevant tests pass.
- [ ] Backend integration workflows pass.
- [ ] Documentation matches implementation.

## 22.6 Evidence Status

Every acceptance item must distinguish:

- `IMPLEMENTED`
- `DEPLOYED`
- `TESTED`
- `VERIFIED`
- `PENDING`
- `BLOCKED`
- `ACCEPTED_PLATFORM_LIMITATION`
- `NOT_APPLICABLE`

Deployment alone is not behavioral verification.

A passing unit test is not proof of full live integration.

A migration count is not proof of schema parity.

A Security Advisor warning is not automatically proof of an exploitable vulnerability.

Never claim final acceptance without evidence.

---

# 23. FINAL ENGINEERING RULES

1. Preserve Phase 01 product decisions and Phase 02 domain contracts.
2. Treat the live Supabase project as an existing system with data and dependencies.
3. Inspect before modifying.
4. Never trust Flutter for authorization, prices, stock, or payment status.
5. Use RLS and least-privilege grants.
6. Keep sensitive transactions atomic and idempotent.
7. Preserve historical financial and operational records.
8. Keep Midtrans Sandbox only; Production payment is out of scope.
9. Keep refunds simulated/manual; never call a real refund endpoint.
10. Preserve PostGIS and its application dependencies.
11. Do not use destructive extension, migration, or ownership workarounds.
12. Do not weaken security to bypass implementation problems.
13. Verify deployed behavior, not only source code or migration files.
14. Keep local migrations, remote schema, Edge Functions, and documentation consistent.
15. Do not restart already-resolved remediation without new evidence.
16. Keep Phase 04–06 outside Phase 03 implementation scope.
17. Follow `AGENTS.md` and the mandatory Supabase skill.
18. Update `PROJECT_GUIDANCE.md` and `PROGRESS_TRACKER.md` when material implementation, deployment, verification, or blocker status changes.
19. Never mark pending verification as complete.
20. Never claim Phase 03 final acceptance without evidence.
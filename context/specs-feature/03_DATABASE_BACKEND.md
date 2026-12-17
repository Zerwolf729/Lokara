# 03 — DATABASE AND BACKEND SPECIFICATION

**Project:** Lokara — Local Marketplace Application  
**Phase:** 03 — Database and Backend  
**Status:** Implementation Specification  
**Upstream Specifications:**
- `01_FOUNDATION_REQUIREMENTS.md`
- `02_DOMAIN_DATA_MODEL.md`

**Primary Stack:** Supabase, PostgreSQL, Supabase Auth, Row Level Security, Supabase Storage, Supabase Edge Functions, and Flutter.

---

# 1. PURPOSE AND AUTHORITY

## 1.1 Objective

This specification translates the approved Foundation Requirements and Domain Data Model into an implementable database and backend architecture.

It defines:

- PostgreSQL schema and physical data model.
- Entity-to-table mapping.
- Column types, keys, constraints, and indexes.
- Supabase Auth integration.
- Role and resource authorization.
- Row Level Security (RLS).
- Database functions, triggers, and transactions.
- Supabase Storage and access policies.
- Edge Functions and external provider integrations.
- Data consistency, idempotency, and concurrency handling.
- Migration, testing, deployment, and operational procedures.

The objective is to establish a secure and maintainable backend that supports Lokara's Buyer, Seller, and Admin workflows without introducing unnecessary complexity.

## 1.2 Specification Authority

Follow this hierarchy:

1. Approved Product Owner decisions.
2. `01_FOUNDATION_REQUIREMENTS.md`.
3. `02_DOMAIN_DATA_MODEL.md`.
4. This Phase 03 specification.
5. REA research and technical references.
6. Implementation assumptions explicitly documented and approved.

Phase 03 must not silently redefine Phase 01 or Phase 02.

If an implementation conflict is discovered:

1. Identify the conflicting requirement or domain decision.
2. Record its source and technical impact.
3. Propose a correction.
4. Obtain approval when a product or domain decision must change.
5. Update the affected upstream specification before changing the backend design.

## 1.3 Research Usage and Evidence Discipline

Shopee Buyer, Shopee Seller Center, Tokopedia Buyer, and Tokopedia Seller research provides supporting evidence for:

- Product and variant management.
- Cart and checkout validation.
- Order and payment separation.
- Inventory management.
- Shipping and fulfillment.
- Return and refund workflows.
- Seller onboarding and verification.
- Notifications and administrative operations.

The REA archive contains static application analysis, DEX/class inventories, structural API findings, and limited runtime observations.

Important limitations:

- A class name does not prove that a workflow works exactly as inferred.
- An endpoint string does not establish a complete API contract.
- Static analysis does not establish actual database schemas.
- Competitor request payloads and private endpoints must not be copied.
- Runtime behavior that was not tested must not be described as verified.

Use the research to validate domain requirements, not to reproduce competitor internals.

## 1.4 Implementation Boundaries

Phase 03 defines backend contracts and implementation methods.

It does not authorize an AI coding agent to:

- Reset the production database.
- Delete existing Supabase data.
- Apply unreviewed migrations remotely.
- Expose secret keys to Flutter.
- Bypass RLS for convenience.
- Implement deferred features without approval.
- Perform real financial refunds through the simulation-only MVP workflow.

---

# 2. APPROVED BACKEND ARCHITECTURE

## 2.1 Technology Responsibilities

| Component | Technology | Responsibility |
|---|---|---|
| Mobile application | Flutter / Dart | User interface and application workflows |
| Authentication | Supabase Auth | Account identity and authentication |
| Database | PostgreSQL | Authoritative business data |
| Authorization | PostgreSQL RLS | Resource and row access control |
| Database logic | PostgreSQL functions | Atomic and data-intensive operations |
| Backend orchestration | Supabase Edge Functions | Trusted workflows and external integrations |
| File storage | Supabase Storage | Product media and private documents |
| Push notifications | Firebase Cloud Messaging | Push delivery |
| Payment | Midtrans Snap Sandbox | Payment testing and integration |
| Development fallback | MockPaymentProvider | Deterministic payment testing |
| Local persistence | Drift / SQLite | Cache and pending operations |
| State management | Riverpod | Flutter state and dependency management |

PostgreSQL is the authoritative source of truth for remote business records.

Drift/SQLite is a local persistence layer. It must never be treated as proof that a remote transaction has succeeded.

## 2.2 Architectural Boundaries

Use the following logical architecture:

```text
Flutter Application
       |
       v
Riverpod / Application Layer
       |
       v
Feature Repository
       |
       +---------------------------+
       |                           |
       v                           v
Supabase Client               Local Drift
       |                           |
       v                           v
PostgREST / Storage           Cache / Pending Ops
       |
       +---------------------------+
       |                           |
       v                           v
PostgreSQL                  Edge Functions
       |                           |
       v                           v
RLS / RPC / Triggers       External Providers
                                   |
                     +-------------+-------------+
                     |             |             |
                     v             v             v
                  Midtrans        FCM        Other Future
                   Sandbox                    Adapters
```

### Responsibilities

**Flutter:**
- Collect user input.
- Display authorized data.
- Perform client-side validation for usability.
- Submit requests through repositories.
- Display server-confirmed results.
- Maintain local cache and pending-operation metadata.

**PostgreSQL:**
- Enforce relational integrity.
- Enforce database constraints.
- Protect records using RLS.
- Execute atomic database operations.
- Maintain authoritative business state.
- Record transaction and audit history.

**Edge Functions:**
- Authenticate and validate incoming requests.
- Coordinate trusted workflows.
- Communicate with external providers.
- Verify external webhook authenticity.
- Protect provider credentials.
- Return safe results to Flutter.

Do not move every business operation into an Edge Function. Use PostgreSQL for operations that require strong transactional consistency.

## 2.3 Backend Design Principles

1. Database constraints must protect critical data integrity.
2. RLS must protect every exposed business table.
3. Financial and inventory operations must execute through trusted operations.
4. Related state changes must be atomic.
5. External network requests must not run while database transactions hold locks.
6. Every important transaction must support idempotent retries.
7. Historical transaction snapshots must remain immutable.
8. Provider-specific payloads must remain outside the core domain model.
9. Authorization must use trusted backend data.
10. Database migrations must be version-controlled.

---

# 3. SUPABASE PROJECT AND ENVIRONMENT STRATEGY

## 3.1 Existing Project

Lokara already has a Supabase project.

| Configuration | Value |
|---|---|
| Project Ref | `xjdninjkieutaqjswfdw` |
| Region | `ap-southeast-1` |
| Database | PostgreSQL |
| Authentication | Supabase Auth |
| API | Supabase Data API |
| Backend | Supabase Edge Functions |

Do not create a replacement project or assume that the existing remote database is empty.

Before authoring implementation migrations, inspect the actual remote schema, migration history, enabled extensions, Data API configuration, Storage buckets, and existing policies.

The initial specification work is not permission to mutate the remote project.

## 3.2 Environment Separation

Use three logical environments:

| Environment | Purpose |
|---|---|
| Local | Development, migration testing, and automated tests |
| Development | Integration testing with Supabase services |
| Production | Approved application deployment |

A separate hosted staging project may be introduced when operationally necessary and approved.

Do not assume that the current project has a separate staging environment.

## 3.3 Flutter Environment Variables

Flutter may use:

```env
SUPABASE_URL=https://xjdninjkieutaqjswfdw.supabase.co
SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxxxx
```

The publishable key is intended for client applications. It is not a replacement for RLS.

Never place these credentials in Flutter:

- Supabase Secret Key.
- Legacy `service_role` key.
- Database password.
- Midtrans server key.
- FCM service-account private key.

Trusted credentials must be stored in the appropriate backend secret environment.

## 3.4 Secret Management

Use Supabase Edge Function secrets for external service credentials.

Recommended secret names:

```text
MIDTRANS_SERVER_KEY
MIDTRANS_CLIENT_KEY
MIDTRANS_IS_PRODUCTION
FCM_PROJECT_ID
FCM_SERVICE_ACCOUNT
```

Only configure secrets required by an implemented integration.

Rules:

- Never print secrets in logs.
- Never include secrets in API responses.
- Never commit `.env` files containing actual credentials.
- Never expose server keys through Flutter configuration.
- Rotate compromised credentials immediately.
- Use separate Sandbox and Production credentials.

---

# 4. POSTGRESQL SCHEMA ORGANIZATION

## 4.1 Schema Strategy

Use `public` for application tables that must be accessible through the Supabase Data API.

Use a non-exposed schema such as `private` for internal database helpers and implementation details.

Recommended structure:

```text
PostgreSQL
│
├── auth
│   └── users
│
├── public
│   ├── user_profiles
│   ├── user_roles
│   ├── stores
│   ├── store_members
│   ├── store_verifications
│   ├── store_operating_hours
│   ├── categories
│   ├── products
│   ├── product_variants
│   ├── inventory_balances
│   ├── carts
│   ├── orders
│   ├── payments
│   ├── shipments
│   └── other application tables
│
└── private
    ├── authorization_helpers
    ├── internal_validation
    └── trusted_database_helpers
```

Do not create unnecessary schemas for every feature.

A feature-first Flutter architecture does not require one PostgreSQL schema per feature.

## 4.2 Auth User Mapping

Supabase Auth owns authentication identity.

Use:

```text
auth.users.id
      |
      +---- public.user_profiles.user_id
      |
      +---- public.user_roles.user_id
      |
      +---- public.stores.owner_id
```

Do not duplicate passwords, authentication tokens, or credential records in public application tables.

`user_profiles` represents user-facing profile data, not a second authentication system.

## 4.3 Common Column Conventions

Use consistent naming across tables.

| Concept | PostgreSQL Type | Convention |
|---|---|---|
| Primary identifier | UUID | `id` |
| Foreign identifier | UUID | `<entity>_id` |
| Timestamp | TIMESTAMPTZ | UTC |
| Money | BIGINT | Integer amount |
| Currency | TEXT / CHAR(3) | ISO currency code |
| Quantity | INTEGER | Positive integer |
| Status | TEXT + CHECK | Canonical domain state |
| Optional metadata | JSONB | Non-core flexible data |
| Boolean | BOOLEAN | Explicit default |
| Coordinates | Geography / numeric | Location-specific |

Recommended common fields:

```sql
id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
```

Only add `updated_at` to records that can legitimately change.

Append-only records must not receive ordinary update behavior.

## 4.4 UUID Strategy

Use PostgreSQL-generated UUIDs as the default for persistent server records.

Use UUID values generated by Flutter only when an offline-first workflow explicitly requires a client-generated identifier.

Do not generate multiple unrelated identifiers for the same business entity.

Foreign keys must reference stable UUID identifiers.

## 4.5 Timestamp Strategy

Use `TIMESTAMPTZ` for all real-world timestamps.

Rules:

- Store timestamps in UTC.
- Convert to the user's or Store's timezone in the application.
- Use the Store timezone for operating schedules.
- Never store local timestamps without timezone context.
- Use `DATE` for calendar dates when time-of-day is irrelevant.
- Use `TIME` for recurring opening and closing times.

## 4.6 Money Strategy

Never use `FLOAT` or `DOUBLE PRECISION` for money.

Use:

```sql
amount BIGINT NOT NULL,
currency TEXT NOT NULL DEFAULT 'IDR'
```

The integer represents the smallest supported currency unit. For the initial IDR-only market, one unit represents one Rupiah.

All totals must be calculated by trusted backend logic.

Use separate fields for:

- Subtotal.
- Shipping fee.
- Discount.
- Final total.
- Refund amount.

Do not combine unrelated financial amounts into one ambiguous column.

## 4.7 Status and Enum Strategy

Use canonical internal state names from Phase 02.

Prefer `TEXT` with named `CHECK` constraints for lifecycle states that may evolve.

Example:

```sql
order_status TEXT NOT NULL
CHECK (
  order_status IN (
    'pending_payment',
    'processing',
    'ready_to_ship',
    'shipped',
    'delivered',
    'cancelled'
  )
)
```

Advantages:

- Easier controlled evolution.
- Clear migration behavior.
- Readable SQL.
- Consistency with domain specifications.

Do not introduce duplicate state names such as `unpaid` when `pending_payment` is the canonical domain state.

Localized Indonesian labels belong in Flutter, not in PostgreSQL.

---

# 5. PHYSICAL DATABASE MODEL

The following table mapping is the implementation baseline for the approved domain model.

Do not create unrelated tables merely because they exist in competitor applications.

## 5.1 Identity and Authorization

### `user_profiles`

Purpose: User-facing profile information.

Core fields:

```text
user_id UUID PK -> auth.users.id
display_name TEXT
avatar_path TEXT NULL
phone_number TEXT NULL
preferred_locale TEXT
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

Rules:

- One profile per Auth user.
- Profile information is not an authorization source.
- Separate public profile information from sensitive personal information.
- Do not store passwords or payment credentials.

### `user_roles`

Purpose: Trusted role assignments.

Core fields:

```text
id UUID PK
user_id UUID FK -> auth.users.id
role TEXT
granted_by UUID NULL
granted_at TIMESTAMPTZ
revoked_at TIMESTAMPTZ NULL
```

Allowed roles:

```text
buyer
seller
admin
```

Constraints:

- One active assignment per `(user_id, role)`.
- Buyer is the default capability.
- Seller capability is granted through approved onboarding and verification.
- Admin is granted only through trusted administrative authorization.
- Users cannot insert or update their own role assignments.

RoleAssignment is an authorization record, not a user-editable profile field.

## 5.2 Store Management

### `stores`

Purpose: Seller business presence.

Core fields:

```text
id UUID PK
owner_id UUID FK -> auth.users.id
name TEXT
slug TEXT
description TEXT NULL
logo_path TEXT NULL
banner_path TEXT NULL
contact_information JSONB NULL
location GEOGRAPHY(Point, 4326) NULL
address_snapshot JSONB NULL
store_status TEXT
verification_status TEXT
timezone TEXT
holiday_mode BOOLEAN
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
closed_at TIMESTAMPTZ NULL
```

Store states:

```text
draft
pending_verification
active
suspended
closed
```

Rules:

- One primary owner per Store.
- One non-closed Store per Seller in MVP.
- Draft Store creation is permitted before verification approval.
- Draft or unverified Stores cannot publish purchasable products.
- Suspended Stores cannot accept new purchases.
- Historical Orders must remain accessible after Store suspension or closure.
- Store ownership must never be inferred from a frontend mode selector.

Use a partial unique index to enforce the one-open-Store rule.

### `store_members`

Purpose: Store membership and operational permissions.

Core fields:

```text
id UUID PK
store_id UUID FK -> stores.id
user_id UUID FK -> auth.users.id
member_role TEXT
membership_status TEXT
invited_by UUID NULL
joined_at TIMESTAMPTZ
revoked_at TIMESTAMPTZ NULL
```

Initial role direction:

```text
owner
manager
catalog_manager
order_manager
```

MVP may expose owner operations only, but the model must preserve the membership boundary.

Store membership never grants platform Admin privileges.

### `store_verifications`

Purpose: Seller verification submissions and Admin decisions.

Core fields:

```text
id UUID PK
store_id UUID FK -> stores.id
submitted_by UUID FK -> auth.users.id
verification_status TEXT
submission_reference TEXT NULL
reviewer_id UUID NULL
reviewed_at TIMESTAMPTZ NULL
rejection_reason TEXT NULL
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

States:

```text
draft
submitted
under_review
approved
rejected
resubmission_required
```

Rules:

- Only authorized Admins may approve or reject verification.
- Verification documents must remain private.
- Verification decisions must be auditable.
- Approval must update the Store's verification state through a trusted operation.
- Seller capability must not be self-granted.

### `store_operating_hours`

Purpose: Recurring Store operating schedules.

Core fields:

```text
id UUID PK
store_id UUID FK -> stores.id
weekday SMALLINT
opening_time TIME NULL
closing_time TIME NULL
is_closed BOOLEAN
timezone TEXT
```

Use a separate closure table for temporary holidays or exceptional closures.

### `store_closures`

Purpose: Temporary Store closures.

Core fields:

```text
id UUID PK
store_id UUID FK -> stores.id
starts_at TIMESTAMPTZ
ends_at TIMESTAMPTZ
reason TEXT NULL
created_by UUID
created_at TIMESTAMPTZ
```

## 5.3 Catalog

### `categories`

Purpose: Marketplace product taxonomy.

Core fields:

```text
id UUID PK
parent_id UUID NULL FK -> categories.id
name TEXT
slug TEXT
description TEXT NULL
display_order INTEGER
is_active BOOLEAN
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

MVP supports a controlled two-level category hierarchy.

### `products`

Purpose: Seller product listings.

Core fields:

```text
id UUID PK
store_id UUID FK -> stores.id
category_id UUID FK -> categories.id
name TEXT
slug TEXT
description TEXT
product_status TEXT
moderation_status TEXT
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
archived_at TIMESTAMPTZ NULL
```

Product lifecycle:

```text
draft
active
inactive
out_of_stock
suspended
archived
```

Moderation lifecycle remains separate:

```text
pending
approved
rejected
suspended
```

A product must not become publicly purchasable unless:

- Its Store is permitted to sell.
- Its moderation status permits publication.
- It has at least one valid purchasable variant.
- Its required product data is valid.

### `product_variants`

Purpose: Purchasable product configurations.

Core fields:

```text
id UUID PK
product_id UUID FK -> products.id
sku TEXT
variant_name TEXT
price_amount BIGINT
currency TEXT
variant_attributes JSONB
variant_status TEXT
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

Rules:

- ProductVariant is the purchasing unit.
- SKU must be unique within its Store.
- Price must be positive for purchasable variants.
- Currency must be valid.
- Variant attributes must be validated against the product options.
- One active price per variant.
- Historical OrderItems must not depend on the current variant price.

### `product_options`

Purpose: Product variant dimensions.

Core fields:

```text
id UUID PK
product_id UUID FK -> products.id
name TEXT
display_order INTEGER
```

### `product_option_values`

Purpose: Values belonging to a product option.

Core fields:

```text
id UUID PK
option_id UUID FK -> product_options.id
value TEXT
display_order INTEGER
```

Example:

```text
Product: T-Shirt

Option: Size
  - S
  - M
  - L

Option: Color
  - Black
  - White
```

Do not create a separate hardcoded database column for every possible variant attribute.

### `product_images`

Purpose: Product media metadata.

Core fields:

```text
id UUID PK
product_id UUID FK -> products.id
storage_path TEXT
image_type TEXT
display_order INTEGER
is_primary BOOLEAN
alt_text TEXT NULL
created_at TIMESTAMPTZ
```

Rules:

- Store the Storage object path, not a permanent signed URL.
- Enforce one primary image per product.
- Validate file type and size.
- Public access is restricted to eligible published products.
- Draft product images must not be publicly accessible.

### `product_moderation_records`

Purpose: Product moderation history.

Core fields:

```text
id UUID PK
product_id UUID FK -> products.id
reviewer_id UUID
moderation_status TEXT
reason TEXT NULL
reviewed_at TIMESTAMPTZ
created_at TIMESTAMPTZ
```

Moderation must not overwrite the commercial Product lifecycle.

## 5.4 Inventory

### `inventory_balances`

Purpose: Current inventory balance for each ProductVariant.

Core fields:

```text
variant_id UUID PK FK -> product_variants.id
on_hand_quantity INTEGER
reserved_quantity INTEGER
updated_at TIMESTAMPTZ
```

Constraints:

```text
on_hand_quantity >= 0
reserved_quantity >= 0
reserved_quantity <= on_hand_quantity
```

Available stock:

```text
available_quantity = on_hand_quantity - reserved_quantity
```

One ProductVariant must have exactly one authoritative InventoryBalance.

### `inventory_reservations`

Purpose: Temporary stock reservations.

Core fields:

```text
id UUID PK
variant_id UUID FK -> product_variants.id
order_id UUID NULL FK -> orders.id
checkout_reference TEXT NULL
quantity INTEGER
reservation_status TEXT
expires_at TIMESTAMPTZ
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

States:

```text
active
consumed
released
expired
```

Rules:

- Quantity must be positive.
- Reservation cannot exceed available stock.
- A reservation may be consumed or released only once.
- Expired reservations must be released through trusted backend processing.
- Duplicate payment events must never consume inventory twice.

### `stock_movements`

Purpose: Append-only inventory history.

Core fields:

```text
id UUID PK
variant_id UUID FK -> product_variants.id
movement_type TEXT
quantity_delta INTEGER
reference_type TEXT NULL
reference_id UUID NULL
actor_id UUID NULL
reason TEXT NULL
created_at TIMESTAMPTZ
```

Examples:

```text
initial_stock
manual_adjustment
reservation_created
reservation_released
sale_confirmed
return_restock
```

Never allow ordinary clients to edit or delete historical StockMovement records.

## 5.5 Location and Address

### `addresses`

Purpose: Saved user addresses.

Core fields:

```text
id UUID PK
user_id UUID FK -> auth.users.id
label TEXT
recipient_name TEXT
phone_number TEXT
address_line TEXT
province TEXT
city TEXT
district TEXT NULL
subdistrict TEXT NULL
postal_code TEXT NULL
latitude NUMERIC NULL
longitude NUMERIC NULL
is_default BOOLEAN
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

Rules:

- One user owns an Address.
- Users may manage only their own saved addresses.
- Default address uniqueness must be enforced.
- Coordinates must be validated when provided.
- Historical orders must not change when an Address is edited.

### `service_areas`

Purpose: Store delivery and pickup coverage.

Core fields:

```text
id UUID PK
store_id UUID FK -> stores.id
region_code TEXT NULL
service_area_type TEXT
is_active BOOLEAN
created_at TIMESTAMPTZ
```

Keep regional delivery coverage extensible without introducing a courier aggregator in MVP.

## 5.6 Wishlist

### `wishlists`

Purpose: Buyer favorites collection.

Core fields:

```text
id UUID PK
user_id UUID FK -> auth.users.id
name TEXT
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

One default Wishlist is sufficient for MVP.

### `wishlist_items`

Purpose: Products saved by a Buyer.

Core fields:

```text
id UUID PK
wishlist_id UUID FK -> wishlists.id
product_id UUID FK -> products.id
added_at TIMESTAMPTZ
```

Enforce uniqueness on `(wishlist_id, product_id)`.

## 5.7 Cart and Checkout

### `carts`

Purpose: Temporary Buyer selection.

Core fields:

```text
id UUID PK
user_id UUID FK -> auth.users.id
store_id UUID FK -> stores.id
cart_status TEXT
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

States:

```text
active
abandoned
converted
```

MVP constraint:

- One active Cart per `(user_id, store_id)`.
- One Cart belongs to one Store.
- Multi-store checkout is deferred.

### `cart_items`

Purpose: Selected ProductVariants.

Core fields:

```text
id UUID PK
cart_id UUID FK -> carts.id
variant_id UUID FK -> product_variants.id
quantity INTEGER
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

Rules:

- Quantity must be positive.
- One variant appears at most once per Cart.
- Cart price is not authoritative.
- Product and stock information must be revalidated at checkout.

### CheckoutSession

CheckoutSession is a logical domain boundary, not a mandatory physical table.

P2-DEC-03 explicitly permits the implementation to avoid a dedicated CheckoutSession table.

Use trusted checkout functions and idempotency records on the resulting Order and Payment workflows.

Do not introduce a persistent checkout table without a demonstrated requirement.

## 5.8 Orders

### `orders`

Purpose: Confirmed commercial transaction.

Core fields:

```text
id UUID PK
order_number TEXT UNIQUE
buyer_id UUID FK -> auth.users.id
store_id UUID FK -> stores.id
order_status TEXT
currency TEXT
subtotal_amount BIGINT
shipping_amount BIGINT
discount_amount BIGINT
total_amount BIGINT
idempotency_key TEXT
address_snapshot JSONB
shipping_snapshot JSONB
buyer_note TEXT NULL
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
completed_at TIMESTAMPTZ NULL
cancelled_at TIMESTAMPTZ NULL
```

Canonical states:

```text
pending_payment
processing
ready_to_ship
shipped
delivered
cancelled
```

Rules:

- One Order belongs to one Buyer and one Store.
- One Cart may produce an Order for only its Store.
- All totals are calculated by the backend.
- Order financial fields are immutable after creation.
- Address and shipping snapshots are immutable.
- Order creation must be idempotent.
- Payment and fulfillment state must remain independent.

### `order_items`

Purpose: Historical purchase line items.

Core fields:

```text
id UUID PK
order_id UUID FK -> orders.id
product_id UUID NULL
variant_id UUID NULL
product_name_snapshot TEXT
variant_name_snapshot TEXT
sku_snapshot TEXT NULL
unit_price_amount BIGINT
quantity INTEGER
line_subtotal BIGINT
line_total BIGINT
created_at TIMESTAMPTZ
```

Rules:

- Quantity must be positive.
- Preserve product and variant names at purchase time.
- Preserve the unit price at purchase time.
- Historical records must not be rewritten when catalog data changes.
- Snapshots are authoritative for historical order display.

### `order_status_events`

Purpose: Order lifecycle history.

Core fields:

```text
id UUID PK
order_id UUID FK -> orders.id
previous_status TEXT NULL
new_status TEXT
actor_id UUID NULL
actor_type TEXT
reason TEXT NULL
metadata JSONB NULL
occurred_at TIMESTAMPTZ
```

Insert an event for every meaningful status transition.

Do not expose unrestricted status-event insertion to Flutter.

## 5.9 Payment

### `payments`

Purpose: Payment settlement lifecycle.

Core fields:

```text
id UUID PK
order_id UUID FK -> orders.id
payment_reference TEXT
provider TEXT
payment_method TEXT NULL
payment_status TEXT
amount BIGINT
currency TEXT
paid_at TIMESTAMPTZ NULL
expired_at TIMESTAMPTZ NULL
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

Payment states:

```text
pending
processing
paid
failed
expired
cancelled
partially_refunded
refunded
```

Payment status must never be combined with Order fulfillment status.

### `payment_attempts`

Purpose: Individual payment initiation attempts.

Core fields:

```text
id UUID PK
payment_id UUID FK -> payments.id
attempt_number INTEGER
provider_reference TEXT NULL
request_idempotency_key TEXT
attempt_status TEXT
request_reference TEXT NULL
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

Enforce unique attempt numbers per Payment and unique idempotency keys.

### `payment_events`

Purpose: Verified provider event history.

Core fields:

```text
id UUID PK
payment_id UUID FK -> payments.id
provider TEXT
provider_event_id TEXT
event_type TEXT
verification_status TEXT
received_at TIMESTAMPTZ
processed_at TIMESTAMPTZ NULL
payload_reference TEXT NULL
created_at TIMESTAMPTZ
```

Constraints:

- Unique `(provider, provider_event_id)`.
- Never trust a client-side payment result.
- Store only necessary provider metadata.
- Avoid storing sensitive payment credentials.
- Process events idempotently.

## 5.10 Shipping and Fulfillment

### `shipping_options`

Purpose: Store-defined delivery and pickup options.

Core fields:

```text
id UUID PK
store_id UUID FK -> stores.id
option_name TEXT
shipping_method TEXT
fee_amount BIGINT
currency TEXT
service_area_reference TEXT NULL
estimated_min_days INTEGER NULL
estimated_max_days INTEGER NULL
is_active BOOLEAN
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

MVP methods:

```text
seller_delivery
store_pickup
```

Rules:

- Seller defines flat-rate delivery fees.
- Local pickup is supported.
- Shipping options must belong to the relevant Store.
- The selected option must be valid at checkout.
- Shipping fee must be calculated on the server.
- Courier aggregator integration is deferred.

### `shipments`

Purpose: Physical fulfillment and tracking.

Core fields:

```text
id UUID PK
order_id UUID FK -> orders.id
shipment_number TEXT UNIQUE
shipping_method TEXT
courier_name TEXT NULL
tracking_number TEXT NULL
shipment_status TEXT
origin_snapshot JSONB
destination_snapshot JSONB
shipped_at TIMESTAMPTZ NULL
delivered_at TIMESTAMPTZ NULL
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

MVP cardinality:

- One Shipment per Order.
- Enforce `UNIQUE(order_id)`.
- Keep the design extensible for future split shipments.

For local pickup, preserve the pickup location in the fulfillment snapshot and use the appropriate pickup status.

### `shipment_events`

Purpose: Shipment tracking history.

Core fields:

```text
id UUID PK
shipment_id UUID FK -> shipments.id
event_type TEXT
description TEXT NULL
location TEXT NULL
source TEXT
occurred_at TIMESTAMPTZ
created_at TIMESTAMPTZ
```

Shipment events must be chronological and append-only.

## 5.11 Returns and Refunds

### `return_requests`

Purpose: Buyer claim and return/refund request tracking.

Core fields:

```text
id UUID PK
order_id UUID FK -> orders.id
buyer_id UUID FK -> auth.users.id
return_status TEXT
request_reason TEXT
description TEXT NULL
reviewed_by UUID NULL
reviewed_at TIMESTAMPTZ NULL
decision_reason TEXT NULL
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

States:

```text
requested
under_review
approved
rejected
item_in_transit
item_received
inspection_required
completed
cancelled
```

### `return_items`

Purpose: Item-level return information.

Core fields:

```text
id UUID PK
return_request_id UUID FK -> return_requests.id
order_item_id UUID FK -> order_items.id
requested_quantity INTEGER
accepted_quantity INTEGER NULL
inspection_result TEXT NULL
restock_decision TEXT NULL
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

Rules:

- Requested quantity cannot exceed eligible purchased quantity.
- Accepted quantity cannot exceed requested quantity.
- Restock decisions must be recorded.
- Return lifecycle remains independent from payment status.

### `refunds`

Purpose: Refund tracking linked to a Payment.

Core fields:

```text
id UUID PK
payment_id UUID FK -> payments.id
order_id UUID FK -> orders.id
return_request_id UUID NULL FK -> return_requests.id
refund_reference TEXT UNIQUE
refund_amount BIGINT
refund_status TEXT
execution_mode TEXT
reason TEXT NULL
approved_by UUID NULL
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

Rules:

- Refund references Payment.
- ReturnRequest reference is optional.
- Refund amount cannot exceed the eligible refundable amount.
- Duplicate refund processing must be prevented.
- Administrative decisions must be auditable.

**Critical MVP restriction:**

Cancellation and refund operations are simulation-only.

The MVP may create requests, review decisions, update simulation states, and display the simulated result.

It must not initiate an actual financial refund or transfer money.

Do not call a real Midtrans refund endpoint from the simulation-only workflow.

Store the execution mode explicitly so a simulated result cannot be mistaken for a real financial settlement.

## 5.12 Reviews and Ratings

### `reviews`

Purpose: Verified-purchase product feedback.

Core fields:

```text
id UUID PK
buyer_id UUID FK -> auth.users.id
order_id UUID FK -> orders.id
order_item_id UUID FK -> order_items.id
product_id UUID FK -> products.id
rating SMALLINT
body TEXT NULL
moderation_status TEXT
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

Rules:

- Rating must be between 1 and 5.
- Review requires an eligible delivered purchase.
- The Buyer must own the Order.
- The Product must match the purchased OrderItem.
- One Review per Buyer/Product.
- Enforce uniqueness using `(buyer_id, product_id)`.
- Review eligibility must be validated by trusted backend logic.
- Moderation must not modify the historical purchase.

## 5.13 Discounts

### `discounts`

Purpose: Simple Store-level discount support.

Core fields:

```text
id UUID PK
store_id UUID FK -> stores.id
discount_name TEXT
discount_type TEXT
discount_value BIGINT
minimum_order_amount BIGINT NULL
maximum_discount_amount BIGINT NULL
starts_at TIMESTAMPTZ
ends_at TIMESTAMPTZ
usage_limit INTEGER NULL
discount_status TEXT
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

MVP supports simple Store-level discounts.

A full voucher, campaign, coupon, and promotion engine is deferred.

All discount calculations must be server-side.

## 5.14 Notifications

### `notifications`

Purpose: User-facing notification records.

Core fields:

```text
id UUID PK
user_id UUID FK -> auth.users.id
notification_type TEXT
title TEXT
body TEXT
reference_type TEXT NULL
reference_id UUID NULL
payload JSONB NULL
read_at TIMESTAMPTZ NULL
created_at TIMESTAMPTZ
```

Rules:

- A Notification belongs to one User.
- Users can only read and update their own notification state.
- Notification delivery must not be the source of transaction truth.
- Transaction state must remain in its authoritative domain table.

### `device_registrations`

Purpose: Push notification endpoints.

Core fields:

```text
id UUID PK
user_id UUID FK -> auth.users.id
device_token TEXT
platform TEXT
device_status TEXT
last_seen_at TIMESTAMPTZ
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

Rules:

- A User may have multiple devices.
- Tokens must be updateable when rotated.
- Revoked devices must not receive notifications.
- Do not expose service-account credentials to clients.

## 5.15 Administration and Moderation

### `moderation_cases`

Purpose: Administrative review workflow.

Core fields:

```text
id UUID PK
target_type TEXT
target_id UUID
case_type TEXT
case_status TEXT
priority TEXT
assigned_admin_id UUID NULL
reason TEXT
resolution TEXT NULL
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

### `admin_audit_logs`

Purpose: Immutable record of privileged operations.

Core fields:

```text
id UUID PK
admin_id UUID
action_type TEXT
target_type TEXT
target_id UUID
before_snapshot JSONB NULL
after_snapshot JSONB NULL
reason TEXT NULL
created_at TIMESTAMPTZ
```

Rules:

- Append-only.
- No ordinary UPDATE or DELETE.
- Written by trusted backend operations.
- Record seller verification, suspension, moderation, cancellation, and refund simulation decisions.
- Never record passwords, tokens, private keys, or unnecessary personal information.

---

# 6. RELATIONSHIPS AND DATABASE CONSTRAINTS

## 6.1 Required Relationship Constraints

Implement the logical relationships defined in Phase 02.

Important MVP cardinalities:

| Relationship | Cardinality |
|---|---|
| Auth User → UserProfile | 1 : 0..1 |
| User → RoleAssignment | 1 : many |
| Seller → active Store | 1 : 0..1 |
| Store → StoreMember | 1 : many |
| Store → Product | 1 : many |
| Product → ProductVariant | 1 : many |
| ProductVariant → InventoryBalance | 1 : 1 |
| ProductVariant → InventoryReservation | 1 : many |
| User → Cart | 1 : many |
| Cart → CartItem | 1 : many |
| User → Order | 1 : many |
| Order → OrderItem | 1 : many |
| Order → Payment | 1 : 0..many |
| Payment → PaymentAttempt | 1 : many |
| Payment → PaymentEvent | 1 : many |
| Order → Shipment | 1 : 0..1 |
| Shipment → ShipmentEvent | 1 : many |
| Payment → Refund | 1 : 0..many |
| User → Notification | 1 : many |
| Buyer → Product Review | 1 : 0..1 per product |

The physical schema must enforce the MVP constraints, not merely describe them.

## 6.2 Required Unique Constraints

At minimum:

```text
user_profiles.user_id
active user_roles(user_id, role)
active Store per owner
store slug
product slug per Store
SKU per Store
product image primary per Product
product variant inventory balance
wishlist item per wishlist/product
active Cart per user/store
cart item per cart/variant
order number
order idempotency key
payment attempt number per payment
payment event per provider/event ID
shipment per order
review per buyer/product
```

Use partial unique indexes when uniqueness applies only to active records.

## 6.3 Required Check Constraints

Examples:

```sql
CHECK (quantity > 0)

CHECK (price_amount > 0)

CHECK (fee_amount >= 0)

CHECK (rating BETWEEN 1 AND 5)

CHECK (on_hand_quantity >= 0)

CHECK (reserved_quantity >= 0)

CHECK (reserved_quantity <= on_hand_quantity)

CHECK (total_amount >= 0)

CHECK (discount_amount >= 0)

CHECK (refund_amount > 0)
```

Also validate:

- Date ranges.
- Opening and closing schedules.
- Valid currency.
- Allowed lifecycle states.
- Accepted Store membership roles.
- Valid ProductVariant attributes.
- Shipping method consistency.
- Refund eligibility.

## 6.4 Foreign Key Deletion Rules

Choose deletion behavior deliberately.

Recommended defaults:

- Auth/profile references: use controlled account lifecycle handling.
- Historical Orders: RESTRICT physical deletion.
- OrderItems: retain historical records.
- Payments and payment events: retain.
- Shipments and tracking events: retain.
- Stock movements: retain.
- Admin audit records: retain.
- Product and Store: archive or soft-delete where appropriate.
- Temporary cart records: may be cleaned according to retention policy.

Do not use cascading deletion across financial and historical transaction records.

Account deletion must not silently erase legally or operationally necessary transaction history.

---

# 7. INDEXING AND QUERY PERFORMANCE

## 7.1 Index Principles

Create indexes based on:

1. Foreign key relationships.
2. RLS ownership predicates.
3. Common filters.
4. Sorting requirements.
5. Unique business constraints.
6. Search requirements.
7. Location-based discovery.

Do not create an index for every column.

Every additional index increases write and storage overhead.

## 7.2 Essential Index Groups

### Identity and Store

```text
user_roles(user_id, role)
stores(owner_id)
store_members(store_id, user_id)
store_verifications(store_id, verification_status)
```

### Catalog

```text
products(store_id, product_status)
products(category_id, product_status)
product_variants(product_id, variant_status)
product_images(product_id, display_order)
```

### Inventory

```text
inventory_reservations(variant_id, reservation_status)
inventory_reservations(expires_at)
stock_movements(variant_id, created_at DESC)
```

### Cart

```text
carts(user_id, store_id)
cart_items(cart_id)
```

### Orders

```text
orders(buyer_id, created_at DESC)
orders(store_id, order_status, created_at DESC)
order_items(order_id)
order_status_events(order_id, occurred_at)
```

### Payments

```text
payments(order_id)
payment_attempts(payment_id, attempt_number)
payment_events(provider, provider_event_id)
```

### Fulfillment

```text
shipments(order_id)
shipment_events(shipment_id, occurred_at)
```

### Notifications

```text
notifications(user_id, created_at DESC)
notifications(user_id, read_at)
```

### Reviews

```text
reviews(product_id, created_at DESC)
reviews(buyer_id, product_id)
```

Create additional indexes only when query plans or measured workloads justify them.

## 7.3 Partial Indexes

Use partial indexes for frequently accessed active records.

Examples:

- Active Carts.
- Active Store listings.
- Unread Notifications.
- Active Store membership.
- Primary Product images.
- Unexpired InventoryReservations.

This avoids unnecessary index entries for inactive historical records.

## 7.4 Local Search

Lokara needs location-aware product and Store discovery.

Use:

- PostgreSQL full-text search for text discovery.
- `pg_trgm` for fuzzy matching where appropriate.
- `unaccent` for normalized text search.
- PostGIS for proximity and geographical queries.

Verify the required extensions before depending on them.

For nearby Store discovery, use a spatial index and a distance query instead of retrieving all Stores and calculating distance in Flutter.

Do not expose private address coordinates unnecessarily.

## 7.5 Pagination

Use deterministic ordering.

For large lists, prefer cursor/keyset pagination using stable columns such as:

```text
created_at
id
```

For small lists and simple administrative filters, range/offset pagination may be sufficient.

Always:

- Set a maximum page size.
- Apply stable sorting.
- Avoid loading entire transaction histories.
- Index the filtering and sorting columns.
- Avoid returning large JSONB payloads in list responses.

---

# 8. AUTHENTICATION AND AUTHORIZATION

## 8.1 Authentication

Supabase Auth supports:

- Google OAuth.
- Email and Password.

Email confirmation remains enabled.

Guest is an unauthenticated visitor state, not a database role.

Authentication identifies the account. It does not automatically authorize access to every application resource.

## 8.2 User Initialization

On successful registration:

1. Supabase Auth creates the Auth user.
2. A trusted initialization mechanism creates the profile.
3. Buyer capability is assigned by trusted backend logic.
4. The application initializes the authenticated session.
5. The application loads the authorized account capabilities.
6. The user enters the appropriate Buyer experience.

A database trigger on `auth.users` may create the initial profile and Buyer assignment.

If such a trigger requires `SECURITY DEFINER`:

- Keep it narrowly scoped.
- Set an empty `search_path`.
- Fully qualify referenced tables.
- Revoke unnecessary function execution privileges.
- Test both successful and failed signup cases.

Never trust user-editable `user_metadata` for authorization.

## 8.3 Buyer and Seller Coexistence

One account may have both Buyer and Seller capabilities.

The application may switch modes without logging out.

However:

- Frontend mode selection is not authorization.
- Seller access requires approved onboarding.
- Store ownership is checked independently.
- Admin privileges are never selectable through ordinary UI.

## 8.4 Seller Onboarding

Approved behavior:

1. Authenticated Buyer starts seller onboarding.
2. User creates a draft Store.
3. User submits required verification information.
4. StoreVerification enters review.
5. Admin reviews the submission.
6. Admin approves or rejects the submission.
7. Approval activates the Store and grants Seller capability through trusted backend logic.
8. Rejection preserves the review history and supports the approved resubmission process.

A draft Store may exist before verification approval.

An unverified Store must not publish purchasable products.

## 8.5 Admin Authorization

Admin must be granted only through trusted backend authorization.

Never implement:

```dart
user.update({'role': 'admin'});
```

Never trust:

```text
profiles.is_admin
user_metadata.role
frontend_selected_role
```

Use `user_roles` and trusted authorization checks.

Admin operations must be auditable.

---

# 9. ROW LEVEL SECURITY (RLS)

## 9.1 Mandatory Rule

Enable RLS on every application table in exposed schemas.

Do not assume that a table is protected merely because the Flutter UI hides it.

RLS is the actual database authorization boundary.

Table privileges and RLS are separate:

- GRANT determines whether a database role can access a table.
- RLS determines which rows and operations are permitted.

Both must be configured.

## 9.2 Access Categories

Use these access categories:

| Category | Access |
|---|---|
| Public catalog | Read eligible published data |
| Authenticated Buyer | Own profile, addresses, cart, wishlist, orders |
| Verified Seller | Own Store and authorized Store resources |
| Pending Seller | Own draft Store and onboarding records |
| Admin | Authorized platform administration |
| Service role | Trusted backend operations only |

## 9.3 RLS Ownership Rules

### User Profiles

- Users may read and update their own permitted profile fields.
- Users cannot modify authorization fields.
- Admin access is controlled through trusted authorization.

### User Roles

- No ordinary user may insert or update role assignments.
- Users may read their own permitted capabilities.
- Trusted backend operations manage role changes.

### Stores

- Public users may read eligible active Store information.
- Store owners may access their own Store.
- Authorized members may access only permitted Store resources.
- Admin may access Stores according to administrative permissions.

### Products

- Public users may read published products belonging to eligible Stores.
- Sellers may manage products belonging to their authorized Store.
- Draft products must remain private to authorized Store users and Admin.
- Suspended products must not be purchasable.

### Inventory

- Public users may read only permitted availability information.
- Sellers may inspect their Store inventory.
- Inventory mutations must use trusted database operations.
- Clients must not directly change authoritative stock balances.

### Carts and Wishlists

- Buyers may access only their own records.
- Another user's cart or wishlist must never be visible.
- Seller access to Buyer carts is not permitted.

### Orders

- Buyer may read only their own Orders.
- Seller may read Orders belonging to authorized Stores.
- Seller updates are restricted to permitted fulfillment operations.
- Admin access requires trusted Admin authorization.

### Payments

- Buyer may read permitted payment information belonging to their own Orders.
- Seller must not access sensitive provider credentials or unrestricted payment events.
- Payment confirmation is performed through trusted backend processing.

### Shipments

- Buyer may read shipment information belonging to their own Orders.
- Seller may manage shipments belonging to authorized Store Orders.
- Shipment events must be created through authorized operations.

### Returns and Refunds

- Buyer may create and read their own eligible requests.
- Seller may review only requests related to authorized Store Orders.
- Admin may approve or reject authorized requests.
- Refund simulation decisions must be audited.

### Reviews

- Public users may read approved reviews.
- Eligible Buyers submit reviews through trusted eligibility validation.
- Sellers cannot arbitrarily create or rewrite Buyer reviews.

### Notifications

- Users may read and update their own notification read state.
- Users must never access another user's notifications.

### Admin Audit Logs

- No ordinary user may read or mutate audit records.
- Authorized administrative read access may be provided.
- Inserts occur through trusted backend operations.
- Updates and deletes are prohibited.

## 9.4 RLS Policy Implementation Rules

Use explicit target roles:

```sql
TO authenticated
```

Do not rely on deprecated `auth.role()` checks.

Use ownership predicates:

```sql
USING ((SELECT auth.uid()) = user_id)
```

For UPDATE policies, use both:

```sql
USING (...)
WITH CHECK (...)
```

An UPDATE policy also requires an appropriate SELECT policy.

Without SELECT permission, updates may silently affect zero rows.

For Store-owned records, check Store ownership or authorized membership through a controlled authorization helper.

Do not assume that:

```sql
TO authenticated
```

alone is sufficient authorization.

## 9.5 RLS Helper Functions

Create reusable authorization helpers only when they simplify policy design without weakening security.

Examples:

```text
private.has_app_role(user_id, role)
private.is_store_member(user_id, store_id)
private.can_manage_store(user_id, store_id)
private.is_store_owner(user_id, store_id)
```

Prefer `SECURITY INVOKER`.

If a helper genuinely requires `SECURITY DEFINER`:

1. Place it in a non-exposed schema.
2. Set `search_path = ''`.
3. Fully qualify every referenced object.
4. Validate the caller's identity inside the function.
5. Revoke execution from PUBLIC and unauthorized roles.
6. Grant execution only to the required roles.
7. Review the function for privilege escalation.
8. Run Supabase security advisors.

Never use `SECURITY DEFINER` simply to bypass an inconvenient RLS policy.

## 9.6 Data API Grants

Do not assume that newly created tables automatically receive the correct Data API privileges.

Use explicit grants.

Example direction:

```sql
GRANT USAGE ON SCHEMA public TO anon, authenticated;

GRANT SELECT ON public.categories TO anon, authenticated;

GRANT SELECT ON public.products TO anon, authenticated;

GRANT SELECT ON public.stores TO anon, authenticated;
```

Additional privileges must be granted only where required.

Do not grant broad INSERT, UPDATE, or DELETE access merely to make Flutter CRUD operations work.

Every granted table must have appropriate RLS.

Keep automatic privileges for new tables disabled when using explicit permission management.

---

# 10. DATABASE FUNCTIONS AND TRANSACTION BOUNDARIES

## 10.1 General Strategy

Use PostgreSQL functions for operations requiring:

- Atomic multi-table changes.
- Row locking.
- Inventory consistency.
- State transition validation.
- Idempotency.
- Trusted validation.
- Cross-aggregate consistency.

Use Edge Functions for:

- External HTTP communication.
- Payment provider integration.
- Push notification delivery.
- Secret-dependent operations.
- Webhook verification.
- Multi-step backend orchestration.

Do not implement a transaction-sensitive workflow as a sequence of independent Flutter requests.

## 10.2 Required Trusted Operations

Implement the following operations as controlled database functions and/or Edge Function workflows.

### A. `create_order_from_cart`

Responsibilities:

1. Validate authenticated Buyer.
2. Validate Cart ownership.
3. Validate one-Store checkout.
4. Lock the relevant Cart and Inventory rows.
5. Revalidate Product and Variant status.
6. Revalidate current prices.
7. Validate quantity and stock.
8. Validate Store status and operating conditions.
9. Validate Address or local pickup selection.
10. Validate ShippingOption.
11. Calculate subtotal, shipping, discounts, and final total.
12. Create immutable Order snapshots.
13. Create OrderItems.
14. Reserve Inventory atomically.
15. Append StockMovement records.
16. Create the initial Payment record.
17. Record the idempotency result.
18. Return a safe transaction result.

Use database transactions and appropriate row locks.

The client must never supply an authoritative final Order total.

### B. `initiate_payment`

Responsibilities:

1. Validate the Order belongs to the Buyer.
2. Validate the Order is awaiting payment.
3. Validate Payment status.
4. Create a PaymentAttempt.
5. Generate or reuse the idempotency key.
6. Return the internal Payment reference to the Edge Function.

The Edge Function then calls Midtrans.

Never hold database row locks while waiting for an external payment request.

### C. `process_payment_event`

Responsibilities:

1. Receive a provider event after external signature verification.
2. Deduplicate by provider and event identifier.
3. Validate the Payment reference.
4. Validate amount and currency.
5. Validate that the transition is allowed.
6. Update Payment.
7. Consume or release InventoryReservation as appropriate.
8. Transition Order where permitted.
9. Append PaymentEvent and OrderStatusEvent.
10. Generate notification work.
11. Return an idempotent result.

Duplicate events must return a safe existing result without repeating side effects.

### D. `transition_order`

Responsibilities:

- Validate current status.
- Validate target status.
- Validate actor permissions.
- Validate Store ownership.
- Validate lifecycle rules.
- Append OrderStatusEvent.
- Update Order atomically.

Do not allow arbitrary status changes through direct client updates.

### E. `release_expired_reservations`

Responsibilities:

- Find expired active reservations.
- Lock reservation and inventory records.
- Release reserved quantities exactly once.
- Append StockMovement.
- Update reservation state.
- Apply the approved order/payment expiration behavior.

This operation must be safe to retry.

### F. `adjust_inventory`

Responsibilities:

- Validate Seller or Admin authorization.
- Lock the relevant InventoryBalance.
- Validate the quantity change.
- Prevent negative stock.
- Update the balance.
- Append StockMovement.
- Return the confirmed result.

Never allow Flutter to directly overwrite `on_hand_quantity`.

### G. `simulate_order_cancellation`

Responsibilities:

- Validate Buyer/Admin authorization.
- Validate the Order lifecycle.
- Apply only permitted cancellation transitions.
- Release eligible inventory reservations.
- Record status events.
- Record the simulation result.
- Create notifications where appropriate.

Do not initiate a real financial refund.

### H. `simulate_refund`

Responsibilities:

- Validate Admin authorization.
- Validate the related Order and Payment.
- Validate the refundable amount.
- Validate ReturnRequest when applicable.
- Prevent duplicate simulation.
- Record the simulated Refund.
- Record the administrative decision.
- Append AdminAuditLog.

No actual money transfer is performed.

### I. `verify_store`

Responsibilities:

- Validate Admin authorization.
- Validate the submitted verification record.
- Apply the approved decision.
- Update Store verification status.
- Grant Seller capability after approval.
- Append audit history.
- Generate notification work.

### J. `publish_product`

Responsibilities:

- Validate Store ownership and membership.
- Validate Store approval.
- Validate Product and Variant data.
- Validate required images.
- Validate moderation status.
- Validate at least one purchasable variant.
- Publish the Product through trusted logic.

### K. `create_review`

Responsibilities:

- Validate Buyer identity.
- Validate Order ownership.
- Validate delivered purchase eligibility.
- Validate Product and OrderItem relationship.
- Enforce one review per Buyer/Product.
- Insert the Review.
- Return the created Review.

## 10.3 Idempotency

Idempotency is mandatory for:

- Order creation.
- Payment initiation.
- Payment webhook processing.
- Reservation creation.
- Reservation release.
- Refund simulation.
- Notification generation where duplicate delivery is undesirable.

Use a unique key scoped to the appropriate user or business operation.

Example:

```text
buyer_id + idempotency_key
```

For provider events:

```text
provider + provider_event_id
```

Rules:

- Store the idempotency key with the transaction.
- Enforce uniqueness in PostgreSQL.
- Return the existing result for a duplicate request.
- Do not rely only on client-side request prevention.
- Preserve idempotency records for an appropriate retention period.

## 10.4 Concurrency Control

Use row-level locks for inventory and transaction-sensitive operations.

Recommended pattern:

```sql
SELECT *
FROM public.inventory_balances
WHERE variant_id = p_variant_id
FOR UPDATE;
```

Then validate availability and update the balance inside the same transaction.

For conditional updates, an atomic update pattern may also be used:

```sql
UPDATE public.inventory_balances
SET reserved_quantity = reserved_quantity + p_quantity,
    updated_at = now()
WHERE variant_id = p_variant_id
  AND on_hand_quantity - reserved_quantity >= p_quantity
RETURNING variant_id;
```

If no row is returned, treat the reservation as unavailable.

Never implement stock validation as:

1. Read stock.
2. Compare stock in Flutter.
3. Send a separate update request.

That pattern is vulnerable to race conditions and overselling.

## 10.5 Transaction Design

A PostgreSQL function call executes within a database transaction.

Use one transaction for related database changes.

Example:

```text
Create Order
    |
    +-- Create OrderItems
    |
    +-- Reserve Inventory
    |
    +-- Create Payment
    |
    +-- Record Events
    |
    +-- Save Idempotency Result
```

If any required operation fails, the database transaction must roll back.

Do not place an external HTTP request inside the database transaction.

External integrations must use a safe sequence:

1. Commit the local transaction.
2. Call the external provider.
3. Record the provider result.
4. Retry safely when required.

---

# 11. PAYMENT PROVIDER INTEGRATION

## 11.1 Approved MVP Direction

Payment provider:

**Midtrans Snap Sandbox**

Development/testing fallback:

**MockPaymentProvider**

The core Payment domain must remain provider-independent.

Do not embed Midtrans-specific fields throughout Order or Product tables.

## 11.2 Provider Abstraction

Define a backend provider interface with operations equivalent to:

```text
createPayment
getPaymentStatus
verifyWebhook
normalizePaymentEvent
```

Implement:

```text
MidtransSnapSandboxProvider
MockPaymentProvider
```

The mock provider is for local development, automated testing, and deterministic failure simulation.

It must never be mistaken for a real payment provider.

## 11.3 Payment Flow

```text
Buyer Checkout
      |
      v
Backend Order Creation
      |
      v
Inventory Reservation
      |
      v
Payment Record
      |
      v
Edge Function
      |
      v
Midtrans Snap Sandbox
      |
      v
Payment Presentation
      |
      v
Buyer Completes Payment
      |
      v
Midtrans Webhook
      |
      v
Server-side Verification
      |
      v
process_payment_event
      |
      +------------------+
      |                  |
      v                  v
Update Payment       Update Order
      |                  |
      +--------+---------+
               |
               v
      Inventory Consumption
               |
               v
       Notification Work
```

## 11.4 Payment Security

- Midtrans Server Key exists only in the backend.
- Never trust a Flutter success screen.
- Verify provider webhook authenticity server-side.
- Validate transaction reference, amount, and currency.
- Deduplicate provider events.
- Handle late and duplicate notifications.
- Never expose raw provider credentials.
- Do not allow the Buyer to update Payment status.

## 11.5 Payment Failure Handling

Explicitly handle:

- Pending.
- Processing.
- Paid.
- Failed.
- Expired.
- Cancelled.
- Partially refunded.
- Refunded.

Payment failure must not be interpreted as successful fulfillment.

Payment expiry and inventory release must follow the approved lifecycle.

## 11.6 Sandbox and Production Separation

Keep Sandbox and Production credentials separate.

Do not silently switch to live payment mode.

Production payment activation requires:

- Approved provider configuration.
- Valid production credentials.
- Verified webhook endpoint.
- Tested duplicate-event handling.
- Verified transaction reconciliation.
- Product Owner authorization.

---

# 12. SHIPPING AND FULFILLMENT

## 12.1 Approved MVP Scope

MVP supports:

- Seller-defined flat-rate delivery.
- Manual courier selection or entry.
- Manual tracking-number entry.
- Local Store pickup.

Deferred:

- Automated courier aggregator.
- Live courier-rate calculation.
- Automated shipping-label generation.
- Complex multi-package fulfillment.

## 12.2 Shipping Calculation

Shipping fees must be calculated by the backend using the selected valid ShippingOption.

The client may display an estimated amount but cannot define the authoritative fee.

Preserve:

- Selected method.
- Fee.
- Currency.
- Store.
- Relevant delivery or pickup location.

Store the transaction-time ShippingSnapshot.

Changing a Store's shipping configuration must not change an existing Order.

## 12.3 Shipment Lifecycle

Use the canonical Shipment lifecycle from Phase 02.

Typical progression:

```text
prepared
ready_for_pickup
picked_up
in_transit
out_for_delivery
delivered
```

Failure states may include:

```text
delivery_failed
returned_to_sender
```

Use only transitions supported by the approved fulfillment rules.

For local pickup, use the appropriate pickup-specific progress states.

## 12.4 Shipment Cardinality

MVP:

```text
One Order = Zero or One Shipment
```

Enforce:

```sql
UNIQUE(order_id)
```

Keep the model extensible for future split shipments.

Do not implement multi-shipment logic in MVP without approval.

---

# 13. SUPABASE STORAGE

## 13.1 Storage Responsibilities

Supabase Storage handles:

- Product images.
- Store logos.
- Store banners.
- Seller verification documents.
- Review evidence where required.
- Other approved user media.

Do not store image binary data directly in PostgreSQL.

Store only object paths and related metadata.

## 13.2 Bucket Strategy

Recommended buckets:

| Bucket | Access |
|---|---|
| `product-media` | Controlled public catalog access |
| `store-media` | Controlled public Store media |
| `seller-verification` | Private |
| `review-evidence` | Private |

Verify existing buckets before creating new ones.

Do not create duplicate buckets for the same purpose.

## 13.3 Object Path Convention

Use predictable, ownership-aware paths.

```text
product-media/
    {store_id}/{product_id}/{image_id}.webp

store-media/
    {store_id}/logo/{image_id}.webp

store-media/
    {store_id}/banner/{image_id}.webp

seller-verification/
    {store_id}/{verification_id}/{document_id}

review-evidence/
    {order_id}/{review_id}/{file_id}
```

Never accept arbitrary storage paths supplied by a client without ownership validation.

## 13.4 Upload Validation

Validate:

- MIME type.
- File size.
- File extension.
- Ownership.
- Store authorization.
- Product ownership.
- Target bucket.
- Object path.

Do not trust a filename or extension as proof of file content.

Compress product images before upload where appropriate.

Generate optimized previews when required.

## 13.5 Storage RLS

Use `storage.objects` policies to enforce:

- Public access only for permitted published media.
- Seller upload only to authorized Store paths.
- Seller modification only to authorized Store media.
- Private verification documents accessible only to authorized Seller and Admin operations.
- Review evidence accessible only to permitted participants.

Storage policies must not rely only on the Flutter UI.

---

# 14. EDGE FUNCTIONS

## 14.1 Responsibilities

Use Edge Functions for trusted orchestration and integrations.

Recommended initial functions:

| Function | Responsibility |
|---|---|
| `create-order` | Coordinate checkout and Order creation |
| `initiate-payment` | Create Midtrans Snap Sandbox transaction |
| `midtrans-webhook` | Verify and process provider notifications |
| `verify-store` | Execute authorized Admin verification |
| `publish-product` | Validate and publish eligible Products |
| `cancel-order` | Process permitted cancellation |
| `simulate-refund` | Record simulation-only refund decisions |
| `send-notification` | Deliver FCM notifications |
| `register-device` | Manage push device registration |

Function names may be adjusted to project conventions, but responsibilities must remain explicit.

## 14.2 Edge Function Security

For authenticated functions:

1. Validate the incoming request.
2. Validate the user's authentication.
3. Resolve the trusted user identity.
4. Validate authorization.
5. Validate the resource ownership.
6. Validate request data.
7. Execute the required database operation.
8. Return a safe response.

For provider webhooks:

1. Validate the expected provider.
2. Verify the webhook signature.
3. Validate the payment reference.
4. Validate amount and transaction state.
5. Process idempotently.
6. Log safe operational information.
7. Return the appropriate HTTP response.

Never trust arbitrary user IDs sent in the request body.

## 14.3 Service Role Usage

Use privileged credentials only in trusted backend environments.

Service-role operations bypass normal RLS protections.

Therefore:

- Validate user identity and resource ownership explicitly.
- Keep privileged functions narrowly scoped.
- Do not expose privileged credentials to Flutter.
- Avoid using service role for ordinary user CRUD.
- Log important privileged operations.
- Test unauthorized access paths.

---

# 15. NOTIFICATION BACKEND

## 15.1 Approved Direction

Use:

- In-app Notification records.
- Firebase Cloud Messaging through a provider abstraction.

FCM is the approved initial push provider.

## 15.2 Notification Triggers

Create notification work for:

- Order created.
- Payment status changed.
- Order accepted or processed.
- Order shipped.
- Order delivered.
- Cancellation status changed.
- Refund simulation status changed.
- Seller verification result.
- Important Store or Product moderation events.

## 15.3 Delivery Reliability

Do not make push delivery part of the core transaction's success condition.

The Order or Payment transaction must remain valid even if FCM delivery fails.

Use retryable notification processing.

Prevent duplicate notification generation where appropriate.

Store the in-app Notification independently from the push delivery attempt.

Push delivery is a side effect, not the source of transaction truth.

---

# 16. DATA API AND DATABASE ACCESS

## 16.1 Data API

Use Supabase Data API for authorized application data access.

The `public` schema must be exposed only as required.

Do not assume that every newly created table is automatically accessible.

For every exposed table:

1. Define explicit table privileges.
2. Enable RLS.
3. Add the required policies.
4. Test each access category.
5. Confirm the Data API can access the intended resource.

## 16.2 Flutter Data Access

Use the repository pattern.

Example:

```text
Flutter Screen
      |
      v
Riverpod Provider
      |
      v
Use Case
      |
      v
Repository Interface
      |
      v
Supabase Repository
      |
      v
Supabase Client
```

Avoid direct Supabase queries inside widgets.

Keep database DTOs separate from domain entities where appropriate.

Do not let the UI become responsible for constructing authoritative transaction payloads.

## 16.3 Views

Views may be used for safe read models and summaries.

PostgreSQL views can bypass RLS unless configured appropriately.

On supported PostgreSQL versions, use:

```sql
WITH (security_invoker = true)
```

Do not expose sensitive data through unrestricted views.

Test view access independently from the underlying table policies.

## 16.4 Realtime

Use Supabase Realtime only when a feature requires timely updates.

Potential uses:

- Order status changes.
- Seller order notifications.
- In-app notification updates.

Do not enable Realtime for every table.

Do not treat Realtime delivery as authoritative transaction confirmation.

The client must be able to reload the authoritative record from PostgreSQL.

---

# 17. HYBRID OFFLINE-FIRST AND SYNCHRONIZATION

## 17.1 Source of Truth

Supabase PostgreSQL remains the remote source of truth.

Drift/SQLite provides:

- Local caching.
- Offline-readable data where supported.
- Pending-operation storage.
- Local persistence required by feature workflows.

## 17.2 Synchronization Rules

Every pending operation must have an explicit state.

Suggested local metadata:

```text
pending
syncing
synced
failed
conflict
```

Do not confuse local synchronization state with domain lifecycle state.

Example:

An Order may be locally displayed as pending synchronization, but that does not mean an authoritative Order exists remotely.

## 17.3 Transaction-Sensitive Operations

The following operations require server confirmation:

- Order creation.
- Inventory reservation.
- Payment initiation.
- Payment confirmation.
- Order transition.
- Shipment dispatch.
- Refund simulation decisions.
- Seller verification.

Do not optimistically mark these operations as successfully completed before the backend confirms them.

## 17.4 Retry and Conflict Handling

- Reuse idempotency keys for retries.
- Preserve failed pending operations.
- Do not silently discard unsynchronized user data.
- Reconcile local records with server-confirmed results.
- Apply feature-specific conflict rules.
- Avoid automatic last-write-wins for financial or inventory data.

Detailed local synchronization contracts belong to the relevant implementation specifications.

---

# 18. MIGRATION AND VERSION CONTROL STRATEGY

## 18.1 Migration Authority

All database schema changes must be version-controlled.

Use Supabase CLI migrations.

Do not use manual Dashboard SQL changes as the permanent schema-management workflow.

Dashboard inspection is allowed.

Schema changes must be reproducible from the repository.

## 18.2 Recommended Structure

```text
supabase/
├── config.toml
├── migrations/
│   ├── <timestamp>_foundation_extensions.sql
│   ├── <timestamp>_identity_and_authorization.sql
│   ├── <timestamp>_store_management.sql
│   ├── <timestamp>_catalog_and_inventory.sql
│   ├── <timestamp>_cart_and_checkout.sql
│   ├── <timestamp>_orders_and_payments.sql
│   ├── <timestamp>_shipping_and_returns.sql
│   ├── <timestamp>_reviews_and_notifications.sql
│   ├── <timestamp>_rls_and_grants.sql
│   ├── <timestamp>_database_functions.sql
│   └── <timestamp>_storage_policies.sql
│
├── seed.sql
└── tests/
    ├── rls/
    ├── domain/
    └── transactions/
```

This is a logical organization, not a requirement to create all migrations immediately.

Use actual timestamped filenames generated by the Supabase CLI.

## 18.3 Initial Database Inspection

Before the first migration:

1. Inspect repository state.
2. Inspect `.gitignore`.
3. Confirm `.env` and secrets are excluded.
4. Check whether `supabase/` already exists.
5. Check Supabase CLI version.
6. Check current migration files.
7. Check remote migration history.
8. Inspect the remote schema read-only.
9. Check existing extensions.
10. Check existing Storage buckets and policies.
11. Identify existing Dashboard-created schema changes.
12. Reconcile the local migration baseline with the remote database.

Do not assume that a newly created Supabase project contains no existing objects.

If the remote schema contains existing changes, capture and review them before generating new migrations.

## 18.4 CLI Workflow

Discover command support through:

```bash
supabase --help
supabase db --help
supabase migration --help
```

Initialize only if the repository does not already have a Supabase configuration:

```bash
supabase init
```

Authenticate and link the existing project when authorized:

```bash
supabase login

supabase link --project-ref xjdninjkieutaqjswfdw
```

Create migrations through:

```bash
supabase migration new identity_and_authorization
```

Do not invent migration timestamps manually.

## 18.5 Local Validation

Use the local Supabase stack.

Typical workflow:

```bash
supabase start

supabase db reset

supabase migration list
```

`db reset` is intended for the local development database.

Never use a remote destructive reset as an ordinary development shortcut.

After modifying migrations:

- Reapply them locally.
- Check for SQL errors.
- Run database tests.
- Validate constraints.
- Validate RLS.
- Validate Storage policies.
- Run security advisors.

## 18.6 Remote Deployment

Before deployment:

1. Review the migration diff.
2. Confirm the target project.
3. Confirm the remote migration history.
4. Back up or establish recovery procedures.
5. Run local validation.
6. Run RLS and integration tests.
7. Review Supabase security advisors.
8. Obtain deployment authorization.

Use a dry run where supported:

```bash
supabase db push --dry-run
```

Deploy only after approval:

```bash
supabase db push --remote
```

Never execute an unreviewed migration against the production project.

---

# 19. DATABASE TESTING AND VALIDATION

## 19.1 Testing Strategy

Test the database independently from Flutter UI behavior.

Recommended test layers:

| Layer | Purpose |
|---|---|
| Migration tests | Schema creation and reproducibility |
| Constraint tests | Keys, uniqueness, checks, and relationships |
| RLS tests | Unauthorized row access prevention |
| Function tests | Trusted operation correctness |
| Transaction tests | Atomicity and rollback |
| Concurrency tests | Inventory and duplicate requests |
| Integration tests | Edge Functions and external providers |
| Flutter integration | End-to-end application workflows |

## 19.2 RLS Test Matrix

At minimum, test:

| Scenario | Expected |
|---|---|
| Guest reads published catalog | Allowed |
| Guest reads private Buyer data | Denied |
| Buyer reads own Cart | Allowed |
| Buyer reads another Cart | Denied |
| Buyer reads own Order | Allowed |
| Buyer reads another Order | Denied |
| Seller reads own Store Orders | Allowed |
| Seller reads unrelated Store Orders | Denied |
| Seller updates unrelated Product | Denied |
| Pending Seller publishes Product | Denied |
| Verified Seller publishes eligible Product | Allowed |
| Buyer changes own role to Admin | Denied |
| Seller changes own role to Admin | Denied |
| Non-Admin verifies Store | Denied |
| Admin performs authorized verification | Allowed |
| User reads another user's Notifications | Denied |
| Ordinary user modifies AdminAuditLog | Denied |

Test both positive and negative cases.

A test that proves the owner can access a row is insufficient without proving that another user cannot access it.

## 19.3 Domain Invariant Tests

Test all DM-01 through DM-22 invariants from Phase 02.

Critical cases include:

- One active Store per Seller.
- Product belongs to one Store.
- Variant has one authoritative inventory balance.
- Inventory cannot become negative.
- Reservations cannot exceed available stock.
- Cart belongs to one Buyer and one Store.
- Cart price is not authoritative.
- Order belongs to one Buyer and one Store.
- Order snapshots remain immutable.
- Order transitions follow allowed states.
- Payment state is independent of fulfillment.
- Provider events are idempotent.
- Shipping snapshots remain immutable.
- Refund does not exceed eligible amount.
- Return quantity does not exceed eligible purchased quantity.
- Reviews require an eligible purchase.
- Notifications belong to the intended User.
- Admin decisions are auditable.

## 19.4 Concurrency Tests

Simulate multiple Buyers attempting to purchase the last available unit.

Expected:

- Only a valid reservation succeeds.
- Available stock never becomes negative.
- Failed attempts return a clear error.
- Duplicate requests do not create duplicate Orders.
- Reservation release occurs exactly once.

## 19.5 Payment Tests

Test:

- Successful Sandbox payment.
- Failed payment.
- Expired payment.
- Cancelled payment.
- Invalid webhook signature.
- Duplicate webhook event.
- Unknown transaction reference.
- Amount mismatch.
- Late webhook.
- Provider timeout.
- Payment initiation retry.

No test may use real money.

## 19.6 Refund Simulation Tests

Test:

- Eligible request creation.
- Ineligible request rejection.
- Admin authorization.
- Duplicate simulation prevention.
- Refund amount validation.
- Audit history.
- No real provider refund request.

## 19.7 Validation Tools

Use appropriate tools supported by the installed environment:

```text
Supabase CLI
PostgreSQL
pgTAP where available
Supabase security advisors
Flutter integration tests
Edge Function tests
```

Do not report a test as passed unless it was actually executed.

---

# 20. SECURITY, PERFORMANCE, AND MAINTAINABILITY

## 20.1 Security Baseline

Mandatory:

- RLS enabled on exposed application tables.
- Explicit database grants.
- Ownership-based policies.
- Trusted role assignment.
- Server-side payment verification.
- Server-side financial calculations.
- Atomic inventory operations.
- Private verification documents.
- Protected Storage paths.
- Append-only administrative audit records.
- Idempotent transaction operations.
- No client-side privileged credentials.

## 20.2 Common Security Mistakes to Avoid

Never:

1. Trust `user_metadata` for authorization.
2. Trust frontend role selection.
3. Allow clients to modify payment status.
4. Allow clients to set Order totals.
5. Allow clients to overwrite stock balances.
6. Use `SECURITY DEFINER` to bypass RLS casually.
7. Expose service-role credentials.
8. Create unrestricted public views.
9. Grant broad table privileges without policies.
10. Trust payment callback parameters without server verification.
11. Allow Storage access based only on guessed paths.
12. Delete financial history through cascading foreign keys.

## 20.3 Performance Recommendations

- Index RLS ownership columns.
- Avoid N+1 queries.
- Select only required columns.
- Paginate large collections.
- Avoid unbounded Realtime subscriptions.
- Keep API responses small.
- Use efficient search indexes.
- Use PostGIS for spatial queries.
- Avoid excessive JSONB usage for relational data.
- Monitor slow queries before adding speculative indexes.

## 20.4 Maintainability

- Keep domain naming consistent across Phase 01–03.
- Keep database functions narrowly scoped.
- Separate provider adapters from domain logic.
- Use explicit error codes.
- Document migration dependencies.
- Keep RLS policies understandable.
- Avoid duplicate business rules across Flutter, Edge Functions, and SQL.
- Preserve an audit trail for privileged changes.
- Prefer reversible migrations when practical.

---

# 21. DEFERRED AND EXCLUDED BACKEND SCOPE

Do not implement these as part of the initial MVP unless separately approved.

| Feature | Decision |
|---|---|
| Buyer-Seller chat | Deferred |
| Live commerce | Excluded |
| Digital recharge and bill payment | Deferred |
| Full voucher and campaign engine | Deferred |
| Automated courier aggregator | Deferred |
| Automated shipping labels | Deferred |
| Multi-store checkout | Deferred |
| Split shipments | Deferred |
| Advanced analytics | Deferred |
| Complex seller staff permissions | Deferred |
| Real financial refund processing | Not part of simulation-only MVP |
| Advanced offline conflict resolution | Separate implementation specification |

Keep extension points where useful, but do not build unnecessary infrastructure for deferred capabilities.

---

# 22. IMPLEMENTATION ORDER

Implement the backend through controlled vertical slices.

## Phase 03.1 — Baseline and Infrastructure

- Inspect the existing Supabase project.
- Inspect migration history.
- Establish local Supabase workflow.
- Confirm environment and secret handling.
- Establish extension requirements.
- Establish explicit grants and RLS baseline.

## Phase 03.2 — Identity and Authorization

- User profiles.
- Buyer capability initialization.
- Role assignments.
- Store ownership.
- Store membership.
- Admin authorization helpers.
- Initial RLS policies.

## Phase 03.3 — Store and Catalog

- Stores.
- Store verification.
- Operating schedules.
- Categories.
- Products.
- Variants.
- Product options.
- Product images.
- Moderation records.
- Storage buckets and policies.

## Phase 03.4 — Inventory

- Inventory balances.
- Reservations.
- Stock movements.
- Atomic inventory operations.
- Concurrency tests.

## Phase 03.5 — Buyer Shopping

- Addresses.
- Wishlists.
- Carts.
- Cart items.
- Checkout validation.
- Order creation.
- Order snapshots.
- Order history.

## Phase 03.6 — Payment

- Payment records.
- Payment attempts.
- Payment events.
- Midtrans Snap Sandbox adapter.
- MockPaymentProvider.
- Webhook verification.
- Idempotent payment processing.

## Phase 03.7 — Fulfillment

- Shipping options.
- Local pickup.
- Shipments.
- Shipment events.
- Seller order transitions.
- Manual tracking.

## Phase 03.8 — Returns and Reviews

- Return requests.
- Return items.
- Simulation-only refunds.
- Verified-purchase reviews.
- Review uniqueness.
- Moderation.

## Phase 03.9 — Notifications and Admin

- Notifications.
- Device registrations.
- FCM integration.
- Moderation cases.
- Admin audit logs.
- Administrative trusted operations.

## Phase 03.10 — Final Validation

- Full migration replay.
- RLS matrix.
- Domain invariant tests.
- Concurrency tests.
- Payment tests.
- Storage tests.
- Edge Function tests.
- Security advisors.
- Performance review.
- Specification-to-implementation traceability.

Do not proceed to broad feature implementation before the foundational backend contracts are stable.

---

# 23. PHASE 03 ACCEPTANCE CRITERIA

Phase 03 is complete only when the following are satisfied.

## Database

- [ ] Every approved domain entity has an explicit physical mapping.
- [ ] Primary and foreign keys are defined.
- [ ] Required unique constraints are enforced.
- [ ] Required check constraints are enforced.
- [ ] Indexes support important queries and RLS.
- [ ] Historical transaction snapshots are protected.
- [ ] Inventory consistency is database-enforced.
- [ ] Payment and fulfillment lifecycles remain separate.

## Authentication and Authorization

- [ ] Supabase Auth integration is documented and validated.
- [ ] Buyer initialization is trusted.
- [ ] Seller verification controls Seller capability.
- [ ] Draft Store creation is supported.
- [ ] Admin privilege cannot be self-assigned.
- [ ] Store ownership and membership are enforced.
- [ ] RLS is enabled on all exposed application tables.
- [ ] Grants and policies are tested independently.

## Backend Operations

- [ ] Order creation is atomic and idempotent.
- [ ] Inventory reservation is concurrency-safe.
- [ ] Payment events are verified and deduplicated.
- [ ] Order transitions are backend-controlled.
- [ ] Shipment transitions are authorized.
- [ ] Cancellation/refund is simulation-only.
- [ ] Review eligibility is backend-enforced.
- [ ] Admin operations are auditable.

## Integrations

- [ ] Midtrans Snap Sandbox adapter is defined.
- [ ] MockPaymentProvider is available for development/testing.
- [ ] No payment secret is exposed to Flutter.
- [ ] FCM uses a provider abstraction.
- [ ] Storage policies protect private documents and draft media.
- [ ] External provider failures do not corrupt core database state.

## Engineering Quality

- [ ] Migrations are reproducible.
- [ ] Local database validation succeeds.
- [ ] RLS tests cover allowed and denied access.
- [ ] Domain invariant tests pass.
- [ ] Concurrency tests pass.
- [ ] Supabase security advisors are reviewed.
- [ ] No destructive remote operation is performed without authorization.
- [ ] Documentation and implementation remain traceable.

---

# 24. FINAL ENGINEERING RULES

1. Phase 01 and Phase 02 remain the authoritative product and domain baselines.
2. This document translates those baselines into backend implementation contracts.
3. REA research informs engineering decisions but never overrides approved Lokara requirements.
4. PostgreSQL owns authoritative remote business data.
5. RLS protects exposed records.
6. Database constraints protect critical invariants.
7. Trusted operations control financial, inventory, and lifecycle transitions.
8. External integrations must remain behind provider abstractions.
9. Payment and refund operations must follow the approved Sandbox and simulation-only scope.
10. Historical Orders, Payments, Shipments, and audit records must remain consistent.
11. All schema changes must be version-controlled through migrations.
12. Never bypass security or consistency controls to accelerate development.
13. Inspect the existing project before creating or changing infrastructure.
14. Validate every meaningful implementation change.
15. Update `context/PROGRESS_TRACKER.md` and relevant project documentation after meaningful work.

**End of Phase 03 Database and Backend Specification.**
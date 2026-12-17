# 02 — DOMAIN DATA MODEL

**Project:** Lokara  
**Document:** `02_DOMAIN_DATA_MODEL.md`  
**Specification Phase:** 02 — Domain and Data Modeling  
**Status:** APPROVED Domain Baseline — decisions APPROVED under Owner delegation (Guidance §7, §8.1); formal Owner acceptance recorded as owner-side item  
**Primary Market:** Balikpapan, East Kalimantan, Indonesia  
**Technology Context:** Flutter, Dart, Supabase, PostgreSQL, Riverpod, Drift  
**Reference Research:** Shopee Buyer, Shopee Seller Center, Tokopedia Buyer, TikTok Shop Seller Center

**Related Specifications:**
- `01_FOUNDATION_REQUIREMENTS.md`
- `03_DATABASE_BACKEND.md`
- `04_UI_UX_DESIGN_SYSTEM.md`
- `05_FEATURE_IMPLEMENTATION.md`
- `06_QUALITY_INTEGRATION_RELEASE.md`

---

# 1. PURPOSE AND MODELING PRINCIPLES

## 1.1 Objective

This document defines Lokara's conceptual domain model, core entities, relationships, value objects, lifecycle models, ownership boundaries, and domain invariants.

It translates the approved product requirements into a consistent business-domain structure.

It must provide enough detail for downstream specifications to define:

- PostgreSQL tables and relationships.
- Foreign keys and database constraints.
- Supabase RLS policies.
- Edge Functions and trusted operations.
- Flutter domain entities and DTOs.
- Repository boundaries.
- Drift persistence and synchronization mapping.
- Domain and integration tests.

This document defines **what the business data represents and how the concepts relate**. It does not finalize SQL migrations, RLS expressions, indexes, API payloads, or Flutter screen designs.

## 1.2 Modeling Principles

Apply these principles throughout the model:

1. **Business-oriented:** Model real marketplace concepts rather than copying competitor class names.
2. **Single responsibility:** Separate catalog, inventory, cart, order, payment, fulfillment, and returns.
3. **Explicit ownership:** Every private entity must have a clear owner or access boundary.
4. **Historical integrity:** Transaction records must preserve the information that applied when the transaction occurred.
5. **Controlled lifecycle:** Important entities must use explicit and validated state transitions.
6. **Referential integrity:** Relationships must prevent orphaned or inconsistent records.
7. **Extensibility:** Support future regional expansion and additional providers without redesigning core entities.
8. **Security by design:** Data ownership and authorization must be representable at the domain level.
9. **Minimal duplication:** Do not maintain multiple independent representations of the same business fact without a clear reason.
10. **Evidence discipline:** Competitor structures are research inputs, not authoritative definitions of Lokara's schema.

## 1.3 Requirement and Evidence Labels

Use these classifications when documenting domain decisions:

| Label | Meaning |
|---|---|
| REQUIRED | Mandatory domain behavior from approved product requirements. |
| MVP | Required for the initial marketplace release. |
| PROPOSED | Recommended domain design awaiting validation or owner approval. |
| APPROVED | Authorized decision under explicit Owner delegation (`PROJECT_GUIDANCE.md` §7). |
| DEFERRED | Reserved for a future release. |
| EXCLUDED | Not part of the intended product. |
| OPEN | Requires additional investigation or owner decision. |
| OBSERVED | Directly supported by documented reference-app evidence. |
| INFERRED | Supported by structural or indirect evidence, not fully verified at runtime. |

A domain concept may be REQUIRED for Lokara even when it was not directly observed in a reference application.

---

# 2. DOMAIN OVERVIEW

## 2.1 Core Business Domains

Lokara is organized around the following domain areas:

| Domain | Responsibility | Main Entities |
|---|---|---|
| Identity and Access | User identity, profiles, roles, permissions | User, Profile, RoleAssignment |
| Store Management | Seller stores, ownership, verification, operating conditions | Store, StoreMember, StoreVerification |
| Catalog | Product information, categories, variants, media | Category, Product, ProductVariant, ProductImage |
| Inventory | Available stock, reservations, stock movements | InventoryBalance, InventoryReservation, StockMovement |
| Location | User addresses, store locations, delivery regions | Address, ServiceArea |
| Favorites | Buyer product preferences | Wishlist, WishlistItem |
| Cart | Buyer-selected products before purchase | Cart, CartItem |
| Checkout | Validated purchase preparation | CheckoutSession, CheckoutItem |
| Order Management | Purchase records and purchased item snapshots | Order, OrderItem |
| Payment | Payment intents, attempts, confirmations, refunds | Payment, PaymentAttempt, Refund |
| Fulfillment | Delivery options, shipment packages, tracking | ShippingOption, Shipment, ShipmentEvent |
| Returns | Return requests and item inspection | ReturnRequest, ReturnItem |
| Reviews | Verified-purchase product feedback | Review |
| Discounts | Simple MVP discounts | Discount |
| Notifications | User-facing event notifications | Notification, DeviceRegistration |
| Administration | Moderation and privileged operations | ModerationCase, AdminAuditLog |

These are conceptual boundaries. They do not require one table per concept or a separate Flutter package for every entity.

## 2.2 High-Level Relationship

```mermaid
flowchart TD
    U[User / Profile] --> RA[Role Assignments]
    U --> S[Store]
    S --> SM[Store Members]
    S --> P[Products]
    P --> V[Product Variants]
    P --> C[Categories]
    P --> PI[Product Images]
    V --> IB[Inventory Balance]
    IB --> IM[Stock Movements]
    U --> A[Addresses]
    U --> W[Wishlist]
    U --> CART[Cart]
    CART --> CI[Cart Items]
    CI --> V
    U --> O[Orders]
    O --> OI[Order Items]
    OI --> V
    O --> PAY[Payments]
    O --> SH[Shipments]
    SH --> SE[Shipment Events]
    O --> RR[Return Requests]
    RR --> RF[Refunds]
    U --> REV[Reviews]
    REV --> OI
    U --> N[Notifications]
    ADMIN[Admin] --> AUD[Admin Audit Log]
```

This diagram is conceptual. Detailed cardinalities and constraints are defined in the following sections.

## 2.3 Aggregate Boundaries

Use the following aggregate boundaries to protect business consistency.

| Aggregate | Root Entity | Main Responsibility |
|---|---|---|
| User | User | Account identity and profile lifecycle |
| Store | Store | Store ownership, status, verification and settings |
| Catalog Product | Product | Product description, variants and media |
| Inventory | InventoryBalance / ProductVariant | Stock and reservation consistency |
| Cart | Cart | Temporary buyer purchase selection |
| Checkout | CheckoutSession | Validated purchase preparation |
| Order | Order | Immutable commercial transaction snapshot |
| Payment | Payment | Payment lifecycle and provider references |
| Fulfillment | Shipment | Package and delivery lifecycle |
| Return | ReturnRequest | Return eligibility and inspection |
| Review | Review | Verified-purchase feedback |
| Moderation | ModerationCase | Administrative review and decision |

Do not allow unrelated features to mutate another aggregate's protected state without a defined domain operation.

For example:

- A Product update must not rewrite an existing OrderItem.
- A Payment webhook must not directly edit a product's current price.
- A Review operation must not change order fulfillment status.
- A Shipment update must not independently mark a payment as successful.

---

# 3. IDENTITY AND ACCESS DOMAIN

## 3.1 User

**Purpose:** Represents an authenticated Lokara account.

Core attributes:

| Attribute | Description |
|---|---|
| id | Stable UUID identity |
| auth_subject | Supabase Auth user identifier |
| account_status | Account lifecycle status |
| created_at | Account creation time |
| updated_at | Last update time |
| deleted_at | Optional account deletion marker |

Rules:

- A User represents one account, not one application role.
- The same User may act as Buyer and Seller.
- Admin access is explicitly granted through trusted authorization.
- Never derive privileged access from a user-editable profile field.
- Do not duplicate Supabase Auth credentials in the domain database.

Recommended account states:

- `active`
- `suspended`
- `deletion_pending`
- `deleted`

The exact deletion and retention policies belong in `03_DATABASE_BACKEND.md`.

## 3.2 UserProfile

**Purpose:** Stores user-facing profile information separately from authentication credentials.

Core attributes:

- user_id
- display_name
- avatar_path
- phone_number
- preferred_locale
- created_at
- updated_at

Rules:

- One User has at most one primary Profile.
- Profile data is not an authorization source.
- Public profile fields must be separated from private personal information.
- Sensitive information must not be returned through public catalog queries.

Avoid storing authentication passwords, access tokens, or payment credentials in Profile.

## 3.3 RoleAssignment

**Purpose:** Represents a user's granted application capabilities.

Supported roles:

- `buyer`
- `seller`
- `admin`

Core attributes:

- user_id
- role
- granted_by
- granted_at
- revoked_at

Relationships:

- One User may have multiple role assignments.
- A Seller role does not automatically grant ownership of every Store.
- Admin privileges must be granted through trusted administrative operations.

Rules:

- Buyer capability is available to normal authenticated users.
- Seller capability requires the appropriate seller onboarding process.
- Admin privileges cannot be self-assigned.
- Role revocation must not silently delete historical transaction ownership.

A role is a permission category, not a replacement for resource-level ownership.

## 3.4 Authorization Context

For every protected operation, evaluate:

1. Authenticated user identity.
2. Assigned role.
3. Resource ownership.
4. Store membership where applicable.
5. Resource lifecycle status.
6. Operation-specific permission.

Example:

A Seller role alone is insufficient to update a Product. The user must also have an authorized membership in the Product's owning Store.

Detailed permissions belong in `03_DATABASE_BACKEND.md`.

---

# 4. STORE MANAGEMENT DOMAIN

## 4.1 Store

**Purpose:** Represents a marketplace seller's business presence.

Core attributes:

- id
- owner_id
- name
- slug
- description
- logo_path
- banner_path
- contact_information
- location_reference
- store_status
- verification_status
- timezone
- business_hours
- holiday_mode
- created_at
- updated_at

Relationships:

- One Store has one primary owner.
- One Store may have multiple StoreMembers.
- One Store owns multiple Products.
- One Store may define multiple ShippingOptions.
- One Store may have one or more operational addresses.

MVP proposal:

- One primary Store per Seller.
- Keep the ownership model extensible for future multi-store operations.
- Do not permanently encode `unique(owner_id)` into every domain assumption without considering future B2B or multi-brand requirements.

Recommended store states:

- `draft`
- `pending_verification`
- `active`
- `suspended`
- `closed`

A closed store and a suspended store are not equivalent:

- Closed means the business is not currently operating.
- Suspended means the platform has restricted the store.

## 4.2 StoreMember

**Purpose:** Represents a user's membership and operational access to a Store.

Attributes:

- store_id
- user_id
- member_role
- membership_status
- invited_by
- joined_at

Recommended roles:

- `owner`
- `manager`
- `catalog_manager`
- `order_manager`

MVP:

- Owner access is required.
- Additional staff roles may remain deferred.
- The model should still distinguish ownership from membership to avoid future redesign.

Rules:

- A member may only perform operations permitted by their store-level role.
- Membership does not grant platform Admin privileges.
- Revoked members must lose access to private store resources.
- Historical orders remain associated with the Store, not the former member.

## 4.3 StoreVerification

**Purpose:** Records seller verification submissions and decisions.

Attributes:

- id
- store_id
- submitted_by
- verification_status
- submission_reference
- reviewer_id
- reviewed_at
- rejection_reason
- created_at

Suggested states:

- `draft`
- `submitted`
- `under_review`
- `approved`
- `rejected`
- `resubmission_required`

Rules:

- Verification decisions must be auditable.
- A rejected submission may be resubmitted according to policy.
- An approved store may still be suspended later.
- Verification status must not be inferred from the existence of a Store.

Private verification documents must be stored separately from public Store media.

## 4.4 StoreOperatingSchedule

**Purpose:** Represents normal business hours and temporary closures.

Conceptual information:

- store_id
- weekday
- opening_time
- closing_time
- is_closed
- timezone

Temporary closure information:

- store_id
- starts_at
- ends_at
- reason
- created_by

Rules:

- Use the Store's timezone for operating-hour interpretation.
- Handle overnight opening hours explicitly.
- A store may be visible while closed.
- New checkout operations must respect applicable closure rules.
- Historical orders must not change when operating hours are edited.

Do not store a single ambiguous `is_open` value as the only representation of store availability.

---

# 5. CATALOG DOMAIN

## 5.1 Category

**Purpose:** Organizes products into a manageable product taxonomy.

Attributes:

- id
- parent_id
- name
- slug
- description
- display_order
- is_active

Relationships:

- A Category may have one parent Category.
- A Category may contain multiple child Categories.
- A Category may contain multiple Products.

MVP recommendation:

- Use a two-level category hierarchy.
- Keep category records platform-managed.
- Seed categories from a Lokara-owned source file.
- Do not hardcode category names inside Flutter widgets.

Rules:

- Prevent circular category relationships.
- Do not allow inactive categories for new product publication.
- Existing products must remain historically understandable when a category is renamed or deactivated.

## 5.2 Product

**Purpose:** Represents a seller's catalog listing.

Attributes:

- id
- store_id
- category_id
- name
- slug
- description
- brand_name (optional)
- product_status
- moderation_status
- published_at
- created_at
- updated_at
- deleted_at

Relationships:

- One Store owns many Products.
- One Category may contain many Products.
- One Product has one or more ProductVariants.
- One Product may have multiple ProductImages.
- One Product may receive multiple eligible Reviews.
- One Product may be included in multiple WishlistItems.

Recommended product states:

- `draft`
- `active`
- `inactive`
- `out_of_stock`
- `suspended`
- `archived`

Keep product lifecycle and moderation lifecycle conceptually separate.

For example, a product may be active in the seller's catalog but blocked from public visibility by moderation.

Rules:

- Product ownership is inherited from its Store.
- A Seller may only manage products belonging to an authorized Store.
- A product cannot be publicly purchasable if its Store is not permitted to sell.
- A product cannot be published without valid purchasable variant information.
- A product with no available stock may remain visible but must be non-purchasable.
- Product edits must not rewrite historical order snapshots.

## 5.3 ProductVariant

**Purpose:** Represents a specific purchasable configuration of a Product.

Examples:

- Size: M, Color: Black.
- Size: L, Color: Black.
- Package: 500 g.
- One product with no meaningful options may still have a default variant.

Attributes:

- id
- product_id
- sku
- variant_name
- attributes
- price_amount
- currency
- compare_at_price (optional)
- variant_status
- created_at
- updated_at

Relationships:

- One Product has one or more ProductVariants.
- One ProductVariant has one inventory balance.
- One ProductVariant may appear in multiple CartItems.
- One ProductVariant may be referenced by multiple OrderItems.

Rules:

- Every purchasable item must resolve to a valid variant.
- A product without selectable options should have a default variant.
- SKU uniqueness should be scoped appropriately, normally per Store.
- Attributes must be validated against the product's configured options.
- Variant prices must use integer monetary values.
- Only one current active price should apply to a given variant at a time.
- Existing OrderItems must retain their historical price.

Do not place every product's price and stock only at the Product level.

The variant is the actual purchasable unit.

## 5.4 ProductOption and ProductOptionValue

**Purpose:** Defines the available variant dimensions.

Examples:

- Color.
- Size.
- Weight.
- Packaging.

Conceptual attributes:

ProductOption:
- id
- product_id
- name
- display_order

ProductOptionValue:
- id
- option_id
- value
- display_order

A ProductVariant stores the selected option values.

Implementation guidance:

- Keep option definitions separate from purchasable variants when configurable options are required.
- Validate selected values against the Product's option definitions.
- Prevent duplicate combinations of active variant attributes.
- Avoid building an unnecessarily complex configurable product engine for the MVP.

## 5.5 ProductImage

**Purpose:** Represents product media.

Attributes:

- id
- product_id
- storage_path
- image_type
- display_order
- is_primary
- alt_text
- created_at

Rules:

- One Product may have multiple images.
- A Product should have at most one primary image.
- Store paths, not arbitrary client-provided public URLs, as the canonical media reference.
- Validate ownership before upload, update, or deletion.
- Enforce file size and MIME-type restrictions.
- Generate optimized image variants where appropriate.
- Preserve display ordering.

MVP:

- Product images are stored in Supabase Storage.
- Public access is permitted only according to the approved publication policy.
- Original files and optimized previews should have a defined lifecycle.

Do not store binary image content directly in product database rows.

## 5.6 ProductModeration

**Purpose:** Records product review and moderation decisions.

Attributes:

- id
- product_id
- reviewer_id
- moderation_status
- reason
- reviewed_at
- created_at

Possible outcomes:

- `pending`
- `approved`
- `rejected`
- `suspended`

A moderation record must not replace the Product's commercial lifecycle status.

---

# 6. INVENTORY DOMAIN

## 6.1 InventoryBalance

**Purpose:** Represents the current stock position of a ProductVariant.

Conceptual attributes:

- variant_id
- on_hand_quantity
- reserved_quantity
- updated_at

Derived available quantity:

`available_quantity = on_hand_quantity - reserved_quantity`

Rules:

- Quantities must never become negative.
- Reserved quantity must not exceed on-hand quantity.
- Stock operations must be atomic.
- Buyers must not modify inventory directly.
- Sellers may request permitted stock adjustments.
- Backend operations must enforce the actual quantity changes.

Do not allow Flutter clients to calculate and write authoritative inventory totals independently.

## 6.2 InventoryReservation

**Purpose:** Represents stock temporarily held for a checkout or order.

Attributes:

- id
- variant_id
- order_id or checkout_reference
- quantity
- reservation_status
- expires_at
- created_at
- released_at

Suggested states:

- `active`
- `consumed`
- `released`
- `expired`

Rules:

- A reservation must reference a valid variant.
- Reservation quantity must be positive.
- Expired reservations must not remain available indefinitely.
- A reservation can only be consumed or released once.
- Duplicate payment notifications must not consume inventory twice.

Reservation timing must align with the approved payment policy.

## 6.3 StockMovement

**Purpose:** Provides an auditable record of inventory changes.

Attributes:

- id
- variant_id
- movement_type
- quantity_delta
- reference_type
- reference_id
- actor_id
- reason
- created_at

Movement examples:

- `initial_stock`
- `manual_adjustment`
- `reservation_created`
- `reservation_released`
- `sale_confirmed`
- `return_restocked`
- `damaged_stock`
- `correction`

Rules:

- Stock movement history must not be silently rewritten.
- Every material stock change must have a reason or business reference.
- The current balance must remain reconcilable with movement history.
- Corrections must be recorded as new movements rather than editing historical movements.

## 6.4 Inventory Concurrency Strategy

Recommended implementation:

1. Receive the requested variant and quantity.
2. Execute the stock operation in a trusted backend transaction.
3. Lock or atomically update the inventory balance.
4. Validate available quantity.
5. Create a reservation or perform the approved stock decrement.
6. Record the movement.
7. Commit the transaction.
8. Return a clear success or insufficient-stock result.

Use database-level atomicity. Do not implement stock reservation as separate unprotected Flutter requests.

---

# 7. LOCATION AND ADDRESS DOMAIN

## 7.1 Address

**Purpose:** Represents a user's saved address.

Attributes:

- id
- user_id
- label
- recipient_name
- phone_number
- address_line
- province
- city
- district
- subdistrict
- postal_code
- latitude (optional)
- longitude (optional)
- delivery_instructions (optional)
- is_default
- created_at
- updated_at

Rules:

- An Address belongs to one User.
- A User may have multiple Addresses.
- A User may have at most one default address per applicable address purpose.
- A user can only modify their own addresses.
- Location coordinates must be validated when supplied.

Use one reusable Address domain rather than separate unrelated buyer and seller address models.

However, distinguish address purposes:

- Buyer delivery address.
- Store business address.
- Store shipping origin.
- Pickup location.

These purposes may use shared address value objects but have different ownership and access rules.

## 7.2 AddressSnapshot

**Purpose:** Preserves the delivery address used by an order.

When checkout creates an order, copy the relevant address fields into an immutable order-level snapshot.

This prevents a buyer changing their saved address from altering a previous transaction.

The snapshot should preserve:

- Recipient.
- Contact number.
- Full address.
- Relevant administrative region.
- Postal code.
- Delivery instructions.
- Coordinates where relevant.

The snapshot is historical transaction data, not a live reference to the Address record.

## 7.3 ServiceArea

**Purpose:** Represents where a Store can provide delivery.

Conceptual attributes:

- id
- store_id
- region_code or location_reference
- service_area_type
- is_active

The initial implementation may use manually configured regions or city/district coverage.

Do not assume all stores support identical delivery areas.

Geospatial radius calculations and advanced logistics coverage are post-MVP unless explicitly approved.

---

# 8. WISHLIST DOMAIN

## 8.1 Wishlist

**Purpose:** Represents a buyer's collection of favorite products.

Attributes:

- id
- user_id
- name (optional)
- created_at
- updated_at

MVP:

- One default wishlist per Buyer is sufficient.

## 8.2 WishlistItem

Attributes:

- id
- wishlist_id
- product_id
- added_at

Rules:

- A Wishlist belongs to one User.
- A WishlistItem references one Product.
- Duplicate active favorites must be prevented.
- A product may become unavailable after being favorited.
- Removing a favorite must not delete or modify the Product.

**Research decision:** ADAPT.

Tokopedia Buyer has verified wishlist-related class evidence, including `WishListFragment` and Lynx wishlist namespaces. Shopee's exact equivalent naming was not confirmed by the keyword pass. Lokara should implement a simple independent favorites domain.

---

# 9. CART AND CHECKOUT DOMAIN

## 9.1 Cart

**Purpose:** Stores temporary purchase selections belonging to a Buyer.

Attributes:

- id
- user_id
- store_id
- cart_status
- created_at
- updated_at

Relationships:

- One User may have multiple historical carts.
- One active Cart belongs to one User.
- One Cart belongs to one Store in the MVP.
- One Cart contains multiple CartItems.

MVP rule:

- One cart is limited to one Store.
- Multi-store combined checkout is deferred.

## 9.2 CartItem

Attributes:

- id
- cart_id
- variant_id
- quantity
- added_at
- updated_at

Rules:

- A CartItem references one valid ProductVariant.
- Quantity must be greater than zero.
- One variant should appear at most once per cart.
- Cart price is informational and is not authoritative.
- Cart items must be revalidated before checkout.
- Unavailable variants must be clearly identified.

Do not treat a cart as an order.

## 9.3 CheckoutSession

**Purpose:** Represents a buyer's validated checkout attempt.

Attributes:

- id
- user_id
- cart_id
- checkout_status
- idempotency_key
- calculated_subtotal
- calculated_shipping
- calculated_discount
- calculated_total
- expires_at
- created_at

Suggested states:

- `initiated`
- `validating`
- `validated`
- `order_created`
- `failed`
- `expired`

A CheckoutSession is optional as a persistent domain record if the final implementation uses a shorter-lived trusted operation.

However, the conceptual checkout boundary must exist even if no dedicated table is created.

## 9.4 CheckoutItem

Represents the validated items at checkout time.

Conceptual attributes:

- variant_id
- product_id
- quantity
- validated_unit_price
- validated_store_id
- availability_result

Rules:

- Revalidate stock and price.
- Revalidate product and Store status.
- Validate delivery address and eligible shipping option.
- Calculate monetary totals on the backend.
- Reject inconsistent client-supplied totals.
- Prevent duplicate transaction creation.
- Do not create a payment intent before required validation succeeds.

## 9.5 Checkout Boundary

Checkout is the transition from temporary purchase intent to a durable commercial transaction.

The checkout operation must coordinate:

- Cart.
- Product and variant.
- Inventory.
- Store status.
- Address.
- Shipping option.
- Discount eligibility.
- Order creation.
- Payment initiation.

It must not be implemented as unrelated client-side writes.

---

# 10. ORDER MANAGEMENT DOMAIN

## 10.1 Order

**Purpose:** Represents a confirmed commercial transaction between one Buyer and one Store.

Attributes:

- id
- order_number
- buyer_id
- store_id
- order_status
- currency
- subtotal_amount
- shipping_amount
- discount_amount
- total_amount
- idempotency_key
- address_snapshot
- shipping_snapshot
- buyer_note (optional)
- created_at
- updated_at
- completed_at
- cancelled_at

Relationships:

- One Buyer may own many Orders.
- One Store may receive many Orders.
- One Order contains one or more OrderItems.
- One Order may have multiple PaymentAttempts.
- One Order may have one or more Shipments.
- One Order may have ReturnRequests.
- One Order may have multiple OrderStatusEvents.

MVP:

- One Order represents one Store.
- Multi-store checkout must create a future order group or multiple linked orders rather than mixing multiple sellers into one Store-owned Order.

## 10.2 OrderItem

**Purpose:** Preserves the exact product information purchased at transaction time.

Attributes:

- id
- order_id
- product_id
- variant_id
- product_name_snapshot
- variant_name_snapshot
- sku_snapshot
- unit_price_amount
- quantity
- line_subtotal
- discount_amount
- line_total
- created_at

Rules:

- OrderItems must preserve transaction-time prices.
- Product edits must not change historical order data.
- Variant deletion must not destroy order history.
- Product and variant references should remain traceable where possible.
- Snapshot fields are authoritative for historical display.

Do not render historical order information solely by joining the current Product table.

A product name, image, or price may change after the purchase.

## 10.3 OrderStatusEvent

**Purpose:** Records the history of order lifecycle transitions.

Attributes:

- id
- order_id
- previous_status
- new_status
- actor_id
- reason
- metadata
- occurred_at

Rules:

- Every meaningful status transition must be recorded.
- Status history must not be silently overwritten.
- The actor must be authorized to perform the transition.
- The backend must reject invalid transitions.
- Buyers may read their own permitted order history.
- Sellers may read the history of their Store's orders.

## 10.4 Canonical Order Lifecycle

Use these canonical internal states:

- `pending_payment`
- `processing`
- `ready_to_ship`
- `shipped`
- `delivered`
- `cancelled`

Mapping to familiar Buyer terminology:

| Internal State | User-Facing Meaning |
|---|---|
| pending_payment | Belum Dibayar |
| processing | Sedang Diproses |
| ready_to_ship | Siap Dikirim |
| shipped | Dikirim |
| delivered | Selesai |
| cancelled | Dibatalkan |

The reference applications expose unpaid, to-ship, to-receive, completed, and cancelled concepts. Lokara adds explicit preparation stages for seller operations.

**Consistency note:** The earlier technical specification v1.1 uses `unpaid` as an internal example. Use `pending_payment` as the canonical domain term in this specification and reconcile the database/API enum during Phase 03. Do not maintain two independent internal states for the same meaning.

## 10.5 Order Transition Rules

| Current State | Allowed Next State | Condition |
|---|---|---|
| pending_payment | processing | Payment confirmed by trusted backend |
| pending_payment | cancelled | Payment expired or permitted cancellation |
| processing | ready_to_ship | Authorized Seller completes preparation |
| processing | cancelled | Approved cancellation condition |
| ready_to_ship | shipped | Seller records dispatch |
| shipped | delivered | Verified delivery or approved confirmation |
| delivered | — | Terminal fulfillment state |
| cancelled | — | Terminal state |

Return and refund operations must not be represented as ordinary backward order transitions.

## 10.6 Order Financial Snapshot

Preserve:

- Product subtotal.
- Applied discount.
- Shipping charge.
- Final amount.
- Currency.
- Relevant pricing breakdown.

Use integer monetary amounts.

For MVP, IDR is the only active currency. Still preserve the currency code to avoid hardcoding currency assumptions into every model.

---

# 11. PAYMENT DOMAIN

## 11.1 Payment

**Purpose:** Represents the financial settlement lifecycle associated with an Order.

Attributes:

- id
- order_id
- payment_reference
- provider
- payment_method
- payment_status
- amount
- currency
- created_at
- updated_at
- paid_at
- expired_at

Relationships:

- An Order may have one or more PaymentAttempts.
- A Payment may contain multiple provider events.
- A successful Payment may settle an Order.
- Refunds reference an eligible payment.

Do not assume that an Order and a Payment are the same entity.

## 11.2 PaymentAttempt

**Purpose:** Represents one attempt to initiate or complete payment.

Attributes:

- id
- payment_id
- attempt_number
- provider_reference
- request_idempotency_key
- attempt_status
- initiated_at
- completed_at
- failure_code

A failed attempt must not overwrite the history of a previous attempt.

## 11.3 PaymentEvent

**Purpose:** Records trusted provider notifications or payment status changes.

Attributes:

- id
- payment_id
- provider_event_id
- event_type
- verification_status
- received_at
- processed_at
- payload_reference

Rules:

- Verify provider authenticity server-side.
- Deduplicate provider events.
- Process events idempotently.
- Never treat a client success screen as payment confirmation.
- Avoid storing sensitive payment credentials or raw card information.

## 11.4 Payment Status

Suggested states:

- `pending`
- `processing`
- `paid`
- `failed`
- `expired`
- `cancelled`
- `partially_refunded`
- `refunded`

Payment status and Order status are separate state machines.

Example:

An Order may be `pending_payment` while its Payment is `pending`.

After verified successful payment, the backend transitions the Order to `processing`.

## 11.5 Payment Provider Boundary

Use a provider-independent payment domain.

Per Owner delegation (`PROJECT_GUIDANCE.md` §7.1), the first payment adapter is Midtrans Snap Sandbox via Supabase Edge Functions, implemented behind a `PaymentProvider` abstraction with `MockPaymentProvider` as a fallback for demos and automated tests.

Provider-specific payload structures and commercial implementation details remain outside the core domain model. Live commercial payment processing is not an academic requirement.

---

# 12. FULFILLMENT AND SHIPPING DOMAIN

## 12.1 ShippingOption

**Purpose:** Represents a delivery or pickup option offered by a Store.

Attributes:

- id
- store_id
- option_name
- shipping_method
- fee_amount
- currency
- service_area_reference
- estimated_min_days
- estimated_max_days
- is_active

Suggested methods:

- `seller_courier`
- `local_delivery`
- `store_pickup`

Only approved MVP methods should be exposed.

Rules:

- A ShippingOption belongs to one Store.
- Checkout validates the selected option.
- Shipping fees are snapshotted into the Order.
- Editing a ShippingOption must not change existing orders.

## 12.2 Shipment

**Purpose:** Represents a package or fulfillment unit for an Order.

Attributes:

- id
- order_id
- shipment_number
- shipping_method
- courier_name
- tracking_number
- shipment_status
- origin_snapshot
- destination_snapshot
- shipped_at
- delivered_at
- created_at

Relationships:

- One Order may have one or more Shipments.
- One Shipment may have multiple ShipmentEvents.
- A Shipment may contain multiple OrderItems through a shipment-item association if partial fulfillment is supported.

MVP recommendation:

- One shipment per Order.
- Preserve a model that can support split packages later.

Do not assume one Order must always equal one physical package.

## 12.3 ShipmentEvent

**Purpose:** Records shipment tracking and fulfillment progress.

Attributes:

- id
- shipment_id
- event_type
- description
- location
- occurred_at
- source

Possible events:

- `prepared`
- `ready_for_pickup`
- `picked_up`
- `in_transit`
- `out_for_delivery`
- `delivered`
- `delivery_failed`
- `returned_to_sender`

Manual tracking entries are acceptable for MVP.

External courier integrations may later populate the same conceptual event model.

## 12.4 Shipping Snapshot

An Order must preserve the shipping choice and fee used at checkout.

A later change to a Store's shipping configuration must not rewrite a previous transaction.

---

# 13. RETURNS AND REFUNDS DOMAIN

## 13.1 ReturnRequest

**Purpose:** Represents a Buyer's request to return an eligible purchased item or request a transaction remedy.

Attributes:

- id
- order_id
- buyer_id
- return_status
- request_reason
- description
- submitted_at
- reviewed_by
- reviewed_at
- decision_reason

Suggested states:

- `requested`
- `under_review`
- `approved`
- `rejected`
- `item_in_transit`
- `item_received`
- `inspection_required`
- `completed`
- `cancelled`

The exact state sequence depends on the approved return policy.

## 13.2 ReturnItem

**Purpose:** Represents the specific OrderItem and quantity included in a return.

Attributes:

- id
- return_request_id
- order_item_id
- requested_quantity
- accepted_quantity
- inspection_result
- restock_decision

Rules:

- A ReturnItem must reference an actual OrderItem.
- Requested quantity must not exceed eligible purchased quantity.
- Partial returns must be representable.
- Stock must only be restored according to the approved inspection and restocking policy.

## 13.3 Refund

**Purpose:** Represents a financial amount returned to a Buyer.

Attributes:

- id
- payment_id
- order_id
- return_request_id (optional)
- refund_reference
- refund_amount
- refund_status
- provider_reference
- reason
- initiated_at
- completed_at

Suggested states:

- `requested`
- `approved`
- `processing`
- `succeeded`
- `failed`
- `cancelled`

Rules:

- A Refund must not exceed the refundable amount.
- Partial refunds must be supported at the domain level.
- Duplicate refund processing must be prevented.
- Refund status must be confirmed by trusted provider/backend handling.
- A refund is not automatically equivalent to an Order cancellation.
- Every administrative refund decision must be auditable.

## 13.4 Return and Refund Separation

Keep these concepts separate:

- ReturnRequest: buyer's claim.
- ReturnItem: physical products involved.
- Refund: financial reimbursement.
- Shipment: physical logistics.

A refund may occur without a physical return if the approved policy permits it.

A physical return does not automatically mean the refund has succeeded.

---

# 14. REVIEW DOMAIN

## 14.1 Review

**Purpose:** Represents verified-purchase feedback.

Attributes:

- id
- buyer_id
- order_id
- order_item_id
- product_id
- rating
- body
- moderation_status
- created_at
- updated_at

Rules:

- A Review must reference an eligible delivered purchase.
- The Buyer must own the referenced Order.
- The reviewed Product must correspond to the purchased OrderItem.
- Rating must be within the permitted range, recommended 1–5.
- Duplicate reviews must be prevented according to the approved uniqueness policy.
- Review moderation must not rewrite the underlying purchase.
- Public review queries must expose only permitted fields.

MVP recommendation:

- One review per Buyer per Product.
- Enforce eligibility on the backend, not through UI checks alone.

Research basis:

Shopee and Tokopedia contain extensive review-related class evidence. Lokara adopts the verified-purchase concept with its own independent model.

---

# 15. DISCOUNT DOMAIN

## 15.1 Discount

**Purpose:** Supports simple MVP discounts without introducing a complete voucher engine.

Attributes:

- id
- store_id
- discount_name
- discount_type
- discount_value
- minimum_order_amount
- maximum_discount_amount
- starts_at
- ends_at
- usage_limit
- status

MVP scope:

- Simple Store-level discounts.
- Explicit validity period.
- Basic minimum purchase condition where needed.

Rules:

- Discount eligibility is validated on the backend.
- Discounts must not create negative order totals.
- Applied discount values must be snapshotted in the Order.
- Sellers cannot apply discounts to unrelated Stores.
- Full voucher stacking, complex campaigns, and reward systems remain DEFERRED.

Do not build a generic promotion engine prematurely.

---

# 16. NOTIFICATION DOMAIN

## 16.1 Notification

**Purpose:** Stores user-facing marketplace events.

Attributes:

- id
- user_id
- notification_type
- title
- body
- reference_type
- reference_id
- payload
- read_at
- created_at

Typical events:

- Order created.
- Payment confirmed.
- Order processing.
- Order shipped.
- Order delivered.
- Order cancelled.
- Return/refund updated.
- Seller verification result.
- Store or product moderation action.

Rules:

- Notifications belong to one User.
- Users can only read their own private notifications.
- Notification delivery must not be the source of truth for transaction status.
- Duplicate event delivery must be handled safely.
- Payloads must not expose sensitive information.

## 16.2 DeviceRegistration

**Purpose:** Represents an endpoint used for push notifications.

Attributes:

- id
- user_id
- device_token
- platform
- device_status
- last_seen_at
- created_at

Rules:

- A device registration belongs to one User.
- Tokens may rotate.
- Revoked or invalid tokens must be deactivated.
- Device tokens must be treated as sensitive operational data.

FCM is the approved initial delivery provider behind a notification abstraction (Guidance §7.4); in-app notifications remain primary.

---

# 17. ADMINISTRATION AND MODERATION DOMAIN

## 17.1 ModerationCase

**Purpose:** Tracks a platform review or moderation case.

Possible targets:

- Store.
- Product.
- Review.
- User.
- Order or transaction issue.

Attributes:

- id
- target_type
- target_id
- case_type
- case_status
- priority
- assigned_admin_id
- reason
- resolution
- created_at
- resolved_at

Suggested statuses:

- `open`
- `under_review`
- `action_required`
- `resolved`
- `rejected`
- `closed`

Rules:

- Only authorized Admin users may perform privileged moderation operations.
- Decisions must preserve the original reported content and relevant evidence.
- Moderation must not silently erase transaction history.

## 17.2 AdminAuditLog

**Purpose:** Records privileged administrative operations.

Attributes:

- id
- admin_id
- action_type
- target_type
- target_id
- before_snapshot
- after_snapshot
- reason
- created_at

Rules:

- Audit records must be append-only for ordinary application operations.
- Admins must not silently modify historical audit records.
- Record sensitive operations such as seller verification, suspension, refund approval, and moderation.
- Avoid logging passwords, access tokens, payment credentials, or unnecessary personal data.

## 17.3 Administrative Identity

Admin is a platform role, not a Store membership.

An Admin must not be represented as a Seller or Store owner merely to gain access to management operations.

---

# 18. ENTITY RELATIONSHIPS AND CARDINALITY

The following table summarizes the principal relationships.

| Parent | Child | Cardinality | Rule |
|---|---|---|---|
| User | UserProfile | 1 : 0..1 | One primary profile |
| User | RoleAssignment | 1 : many | Multiple roles permitted |
| User | Store | 1 : 0..many | MVP recommends one primary store |
| Store | StoreMember | 1 : many | Owner and future staff |
| Store | StoreVerification | 1 : many | Verification history retained |
| Store | Product | 1 : many | Store owns catalog |
| Category | Product | 1 : many | Product has one primary category in MVP |
| Product | ProductVariant | 1 : many | At least one purchasable variant |
| Product | ProductImage | 1 : many | Ordered media |
| ProductVariant | InventoryBalance | 1 : 1 | One current stock balance |
| ProductVariant | StockMovement | 1 : many | Inventory history |
| ProductVariant | InventoryReservation | 1 : many | Reservation history |
| User | Address | 1 : many | User-owned addresses |
| User | Wishlist | 1 : 0..many | One default wishlist in MVP |
| Wishlist | WishlistItem | 1 : many | Unique active product per wishlist |
| User | Cart | 1 : many | One active cart per store |
| Cart | CartItem | 1 : many | Variant selections |
| User | Order | 1 : many | Buyer ownership |
| Store | Order | 1 : many | Seller transaction ownership |
| Order | OrderItem | 1 : many | Historical purchase lines |
| Order | Payment | 1 : 0..many | Payment attempts and lifecycle |
| Payment | PaymentEvent | 1 : many | Provider event history |
| Order | Shipment | 1 : 0..many | One shipment in MVP |
| Shipment | ShipmentEvent | 1 : many | Tracking history |
| Order | ReturnRequest | 1 : 0..many | Eligible claims |
| ReturnRequest | ReturnItem | 1 : many | Item-level return details |
| Payment | Refund | 1 : 0..many | Partial or full refunds |
| OrderItem | Review | 1 : 0..1 | Subject to uniqueness policy |
| User | Notification | 1 : many | Private notification ownership |
| User | AdminAuditLog | 1 : 0..many | Admin actor only |

These cardinalities describe the logical model. Phase 03 must translate them into actual constraints and decide which relationships are optional at the database level.

---

# 19. CORE DOMAIN INVARIANTS

The following rules must remain true regardless of UI or API implementation.

| ID | Invariant | Enforcement Direction |
|---|---|---|
| DM-01 | A User may hold Buyer and Seller capabilities simultaneously. | Role model |
| DM-02 | Admin privileges cannot be self-assigned. | Trusted role management |
| DM-03 | A Store has an authorized owner. | Ownership constraint |
| DM-04 | Store members can only access permitted Store resources. | Membership authorization |
| DM-05 | A Product belongs to one Store. | Foreign key and ownership validation |
| DM-06 | A purchasable Product resolves to a valid ProductVariant. | Domain validation |
| DM-07 | A ProductVariant has one authoritative current inventory balance. | Inventory model |
| DM-08 | Available inventory cannot become negative. | Atomic update and database constraint |
| DM-09 | Reservations cannot exceed available inventory. | Transactional validation |
| DM-10 | A Cart belongs to one User and one Store in MVP. | Ownership and Store constraint |
| DM-11 | Cart price is not authoritative for checkout. | Server-side validation |
| DM-12 | An Order belongs to one Buyer and one Store. | Referential integrity |
| DM-13 | An OrderItem preserves historical product and price information. | Immutable snapshot |
| DM-14 | Order transitions must follow the approved lifecycle. | Trusted transition operation |
| DM-15 | Payment status is independent of Order fulfillment status. | Separate state models |
| DM-16 | Provider payment events are idempotently processed. | Unique event reference |
| DM-17 | Historical addresses and shipping charges remain unchanged. | Transaction snapshots |
| DM-18 | Refunds cannot exceed the eligible refundable amount. | Financial validation |
| DM-19 | Return quantities cannot exceed eligible purchased quantities. | Item-level validation |
| DM-20 | Reviews require an eligible purchase. | Trusted review validation |
| DM-21 | Notifications belong to their intended User. | Ownership authorization |
| DM-22 | Administrative decisions are auditable. | Append-only audit records |

---

# 20. DATA MODELING AND IMPLEMENTATION TECHNIQUES

## 20.1 Entity vs Value Object

Use Entities when identity and lifecycle matter.

Examples:

- User.
- Store.
- Product.
- ProductVariant.
- Cart.
- Order.
- Payment.
- Shipment.

Use Value Objects for concepts defined by their values rather than independent identity.

Examples:

- Money.
- AddressSnapshot.
- ProductVariantAttributes.
- ShippingSnapshot.
- OrderPriceBreakdown.
- ContactInformation.
- DateRange.

A Value Object should be immutable where practical.

## 20.2 Money Modeling

Represent monetary values using integer minor units.

For IDR:

- `amount = 25000` represents Rp25,000.
- `currency = IDR`.

Recommended conceptual value object:

```dart
class Money {
  final int amount;
  final String currency;

  const Money({
    required this.amount,
    required this.currency,
  });
}
```

Rules:

- Never use floating-point arithmetic for financial calculations.
- Validate currency consistently.
- Keep product price, shipping fee, discount, and final total separately identifiable.
- Use server-calculated amounts for checkout.
- Define rounding behavior before introducing percentage discounts.

## 20.3 Product Variant Attributes

Use structured option/value relationships for important variant definitions.

JSONB may be used for flexible descriptive attributes, but:

- Do not put every product property into an unvalidated JSON document.
- Keep SKU, price, stock, and purchasable status as explicit fields.
- Validate variant attribute combinations.
- Avoid querying critical business fields through deeply nested JSONB without justification.

## 20.4 Historical Snapshots

Snapshot data when a transaction must preserve historical truth.

Examples:

- Product name at purchase.
- Variant name and SKU at purchase.
- Unit price at purchase.
- Shipping method and fee at purchase.
- Delivery address at purchase.
- Discount applied at purchase.

A snapshot must not be treated as a live editable copy of the original entity.

## 20.5 Soft Delete and Archiving

Do not use physical deletion indiscriminately.

Recommended behavior:

- Products may be archived or deactivated.
- Stores may be suspended or closed.
- Addresses may be deleted when not protected by a historical reference.
- Orders and payment records must preserve transaction history.
- Stock movements and audit logs must remain traceable.

Use explicit lifecycle status when it communicates business meaning better than a generic `deleted_at`.

## 20.6 Enum Strategy

Use a controlled set of domain states.

Recommended practices:

- Define canonical internal names.
- Keep localized display labels outside the domain enum.
- Avoid using screen-specific labels as database values.
- Document allowed transitions.
- Reject unknown or invalid state changes.
- Avoid storing multiple synonymous states.

For example:

`pending_payment` is an internal state.

`Belum Dibayar` is an Indonesian display label.

Do not make both values independent lifecycle states.

## 20.7 Aggregate Consistency

Keep transaction-sensitive operations inside trusted boundaries.

Examples:

- Create order + reserve inventory.
- Confirm payment + consume reservation.
- Expire payment + release reservation.
- Approve refund + initiate provider refund.
- Approve product publication + validate Store status.

Do not allow Flutter clients to update related aggregate fields independently.

## 20.8 Idempotency

Use idempotency for operations that may be retried.

Required candidates:

- Checkout submission.
- Order creation.
- Payment initiation.
- Payment webhook processing.
- Refund initiation.
- Inventory reservation.
- Inventory release.

An idempotency key must have a defined scope and retention policy.

A duplicate request should return the original result where appropriate rather than creating a second business transaction.

---

# 21. FLUTTER DOMAIN MODEL GUIDANCE

## 21.1 Separation of Models

Keep these model categories distinct:

| Model | Responsibility |
|---|---|
| Domain Entity | Represents business concepts and rules |
| Value Object | Represents immutable values |
| DTO | Represents API/database transfer structure |
| Drift Model | Represents local persistence structure |
| UI Model | Represents presentation-specific state |

Do not use one generated Supabase row model as the domain entity, Drift record, and widget state simultaneously.

## 21.2 Recommended Feature Ownership

| Feature | Main Domain Models |
|---|---|
| auth | User, UserProfile, RoleAssignment |
| seller_store | Store, StoreMember, StoreVerification, StoreOperatingSchedule |
| catalog | Category, Product, ProductVariant, ProductOption, ProductImage |
| inventory | InventoryBalance, InventoryReservation, StockMovement |
| addresses | Address, AddressSnapshot |
| wishlist | Wishlist, WishlistItem |
| cart | Cart, CartItem |
| checkout | CheckoutSession, CheckoutItem |
| orders | Order, OrderItem, OrderStatusEvent |
| payment | Payment, PaymentAttempt, PaymentEvent, Refund |
| fulfillment | ShippingOption, Shipment, ShipmentEvent |
| returns | ReturnRequest, ReturnItem |
| reviews | Review |
| discounts | Discount |
| notifications | Notification, DeviceRegistration |
| admin | ModerationCase, AdminAuditLog |

This is a logical ownership map, not a requirement to create all models in one implementation step.

## 21.3 Serialization

Use Freezed and JSON Serializable where appropriate.

Rules:

- Serialize DTOs at the data boundary.
- Map DTOs into domain entities.
- Do not expose Supabase response maps directly to UI widgets.
- Keep domain entities independent of Supabase SDK types.
- Use explicit date/time and monetary conversion.
- Validate nullable fields at the repository boundary.

## 21.4 Drift and Offline Mapping

Lokara's broader architecture uses a local persistence/cache and synchronization strategy.

Keep domain identity separate from local synchronization metadata.

If an entity requires local persistence, use a dedicated local representation containing the necessary synchronization fields, such as:

- local_id where needed.
- remote_id.
- sync_status.
- local_updated_at.
- last_synced_at.
- pending_operation.

Do not add synchronization columns to every domain entity merely because Drift exists.

Rules:

- Supabase remains the remote source of truth.
- Local cache must not become an authorization authority.
- Pending operations must be validated before remote acceptance.
- Transaction-sensitive operations must follow the approved online/server workflow.
- Avoid synchronizing payment credentials, privileged role grants, or unverified order transitions from local state.

The precise offline scope must remain consistent with the approved `ARCHITECTURE_CONTEXT.md` and be finalized in Phase 03 and Phase 05.

---

# 22. DOMAIN TESTING REQUIREMENTS

Every major domain invariant must have test coverage.

## 22.1 Identity and Store

- One User can hold Buyer and Seller capabilities.
- A Buyer cannot grant themselves Admin privileges.
- A Store cannot be managed by an unrelated user.
- Revoked Store membership removes operational access.
- Suspended Stores cannot publish or sell products.

## 22.2 Catalog and Inventory

- A Product must belong to a valid Store.
- A ProductVariant must belong to a valid Product.
- Invalid variant combinations are rejected.
- A Product with no available variants cannot be purchased.
- Stock cannot become negative.
- Concurrent reservations cannot oversell inventory.
- Product edits do not change historical OrderItems.

## 22.3 Cart and Checkout

- Cart ownership is enforced.
- A cart cannot contain an unrelated Store's variant in the MVP.
- Quantity must be positive.
- Checkout rejects stale prices.
- Checkout rejects unavailable products.
- Duplicate checkout requests are idempotent.

## 22.4 Order and Payment

- Orders belong to the correct Buyer and Store.
- OrderItem snapshots remain unchanged after catalog edits.
- Invalid Order transitions are rejected.
- Payment success requires trusted confirmation.
- Duplicate provider events do not duplicate processing.
- Payment failure and expiration follow the reservation policy.

## 22.5 Fulfillment, Returns, and Reviews

- Shipment must reference the correct Order.
- Tracking events preserve chronological history.
- Return quantity cannot exceed purchased quantity.
- Refund cannot exceed eligible amount.
- A review requires an eligible delivered purchase.
- Duplicate reviews are rejected according to the selected uniqueness rule.

## 22.6 Authorization

Test every relevant combination of:

- Buyer.
- Seller owner.
- Store member.
- Admin.
- Unauthenticated visitor.

A hidden UI action is not a security test.

Use actual backend authorization and database policy tests.

---

# 23. RESEARCH TRACEABILITY

The following research findings informed this domain model.

## 23.1 Buyer Reference Findings

| Reference | Evidence | Lokara Domain Impact |
|---|---|---|
| Shopee Buyer | `ValidateCheckoutRequest`, `ValidateCheckoutResponse`, checkout item and shop-order models | CheckoutSession, CheckoutItem, Order |
| Shopee Buyer | Cart request and response classes; `/api/v4/cart/*` static strings | Cart, CartItem |
| Shopee Buyer | Buyer order namespaces: unpaid, to-ship, to-receive, cancelled | Order and OrderStatusEvent |
| Tokopedia Buyer | `OrderSubmitActivity`, `CombinedSkuOrderSubmitActivity` | Checkout and Order |
| Tokopedia Buyer | Generic and `TokoAddress*` activity families | Shared Address domain with distinct purposes |
| Tokopedia Buyer | `/api/v1/pay/*` and payment-related classes | Payment and PaymentAttempt |
| Tokopedia Buyer | `WishListFragment` and Lynx wishlist namespaces | Wishlist and WishlistItem |
| Shopee/Tokopedia Buyer | Extensive review-related class matches | Review |

## 23.2 Seller Reference Findings

| Reference | Evidence | Lokara Domain Impact |
|---|---|---|
| Shopee Seller Center | `ui.product.add.*` | Product and ProductVariant |
| Shopee Seller Center | `CustomerOrdersActivity_` | Seller order management |
| Shopee Seller Center | `RREligibleOrdersActivity_`, refund-related classes | ReturnRequest and Refund |
| Shopee Seller Center | Inventory and stock-related classes | InventoryBalance and StockMovement |
| TikTok Shop Seller Center | `product.data.Product`, `SKU`, `Price` | Product and ProductVariant |
| TikTok Shop Seller Center | `PriceStocksData`, `PriceStocksEditData` | Variant price and inventory |
| TikTok Shop Seller Center | `fulfillment.data.Package`, `LogisticDetail` | Shipment and fulfillment |
| TikTok Shop Seller Center | `ShippingOptions`, `ShipmentDoc` | ShippingOption and Shipment |
| TikTok Shop Seller Center | `reverse.*`, `ReverseSubmitDetail` | ReturnRequest, ReturnItem, Refund |
| TikTok Shop Seller Center | `trade.data.*`, `order.data.*` | Order and seller transaction management |

## 23.3 Reference Application Identity

The analyzed applications were:

- Shopee Buyer: `com.shopee.id`, version `3.87.12`.
- Shopee Seller Center: `com.shopee.shopeeseller`, version `3.62.74`.
- Tokopedia Buyer: `com.tokopedia.tkpd`, version `45.4.5`.
- TikTok Shop Seller Center: `com.tiktokshop.seller`, version `11.3.1`.

The last application is an integrated TikTok Shop/Tokopedia Seller Center. Do not treat it as a clean standalone legacy Tokopedia Seller application.

## 23.4 Evidence Limitations

The archive provides substantial static evidence:

- DEX class inventories.
- Domain namespace analysis.
- Model class inspection.
- Static endpoint strings.
- Manifest and component inventory.
- Selected runtime observations.

However:

- Static endpoint strings do not prove successful network operations.
- Obfuscated fields do not provide reliable business semantics.
- A model class does not prove every field's meaning.
- Static class counts do not prove feature reachability.
- Runtime workflow coverage remains incomplete.
- No complete reference request/response contract should be copied into Lokara.

Use REA evidence as domain discovery input, not as a schema specification.

---

# 24. DOMAIN DECISIONS AND APPROVED POLICIES

| ID | Decision | Current Direction | Status |
|---|---|---|---|
| DM-DEC-01 | Buyer/Seller coexistence | Multiple role assignments for one User | APPROVED — Guidance §7.11 (P2-DEC-01) |
| DM-DEC-02 | Store ownership | Owner plus extensible membership model | PROPOSED BASELINE |
| DM-DEC-03 | Multi-store seller | One primary Store per Seller in MVP | APPROVED — Guidance §7.6 (OQ-06) |
| DM-DEC-04 | Product purchasing unit | ProductVariant | REQUIRED |
| DM-DEC-05 | Product attributes | Structured options plus limited flexible attributes | PROPOSED |
| DM-DEC-06 | Inventory consistency | Balance, reservation, and movement history | REQUIRED |
| DM-DEC-07 | Cart checkout | Single Store per Cart in MVP | APPROVED — Guidance §7.11 (one Store per Cart constraint) |
| DM-DEC-08 | Order lifecycle | `pending_payment` through `delivered`, plus `cancelled` | REQUIRED |
| DM-DEC-09 | Payment lifecycle | Separate from Order lifecycle | REQUIRED |
| DM-DEC-10 | Order snapshots | Preserve price, item, address, and shipping data | REQUIRED |
| DM-DEC-11 | Shipping model | Seller-defined flat-rate option and manual tracking | APPROVED — Guidance §7.2 (OQ-02/DEC-021) |
| DM-DEC-12 | Payment provider | Provider-independent Payment domain | REQUIRED; provider APPROVED — Guidance §7.1 (OQ-01/DEC-020: Midtrans Snap Sandbox first adapter, `MockPaymentProvider` fallback) |
| DM-DEC-13 | Reviews | Verified purchase and one review per Buyer/Product in MVP | APPROVED — Guidance §7.11 (P2-DEC-07) |
| DM-DEC-14 | Returns/refunds | Separate ReturnRequest and Refund domains | REQUIRED |
| DM-DEC-15 | Promotions | Simple Store-level discount only | PROPOSED; full engine DEFERRED |
| DM-DEC-16 | Chat | Separate future domain | DEFERRED |
| DM-DEC-17 | Live commerce | No domain implementation | EXCLUDED |
| DM-DEC-18 | Digital products | Separate future vertical | DEFERRED |
| DM-DEC-19 | Offline synchronization | Separate persistence/sync metadata from domain truth | PROPOSED |
| DM-DEC-20 | Split shipments | Domain supports future extension; MVP may use one shipment per order | APPROVED — Guidance §7.11 (one Shipment per Order in MVP) |

Status legend: `REQUIRED`, `PROPOSED BASELINE`, `PROPOSED`, `APPROVED`, `DEFERRED`, `EXCLUDED`, and `REQUIRED; provider APPROVED` as defined in §1.3. `APPROVED` means the decision is approved under the Project Owner's explicit delegation recorded in `context/PROJECT_GUIDANCE.md` §7 and §8.1; it does not substitute for formal Owner acceptance of this specification baseline.

When a decision changes, update the affected domain relationships and downstream specifications.

Do not silently convert an APPROVED or PROPOSED decision into a permanent schema restriction.

---

# 25. PHASE 02 DELIVERABLES AND VALIDATION GATE

## 25.1 Required Deliverables

Phase 02 must establish:

- Domain glossary.
- Entity inventory.
- Entity responsibilities.
- Aggregate boundaries.
- Entity relationships and cardinalities.
- Ownership boundaries.
- Core value objects.
- Product and variant model.
- Inventory and reservation model.
- Cart and checkout model.
- Order and payment model.
- Shipment and fulfillment model.
- Return and refund model.
- Review and notification model.
- Admin and moderation model.
- Lifecycle definitions.
- Domain invariants.
- Research traceability.
- Open decisions.

## 25.2 Validation Checklist

Before approving this specification:

- [ ] Every major MVP feature maps to a domain.
- [ ] Buyer and Seller responsibilities are reflected in ownership.
- [ ] One User can hold Buyer and Seller capabilities.
- [ ] Admin is modeled as a platform-level role.
- [ ] Store ownership and Store membership are distinct.
- [ ] Seller verification is modeled independently from Store existence.
- [ ] Product and ProductVariant are separate concepts.
- [ ] Inventory is not represented only as an unprotected integer field.
- [ ] Reservation and stock movement behavior is defined.
- [ ] Address snapshots are preserved for historical Orders.
- [ ] Cart and Order are separate domains.
- [ ] Checkout is an explicit transaction boundary.
- [ ] OrderItem snapshots preserve historical values.
- [ ] Payment and Order statuses are separate.
- [ ] Shipment and Order are not assumed to be identical.
- [ ] ReturnRequest, ReturnItem, and Refund are separated.
- [ ] Review eligibility is tied to a valid purchase.
- [ ] Ownership and access boundaries are clear.
- [ ] Domain invariants are testable.
- [ ] Deferred features do not accidentally enter MVP scope.
- [ ] Research evidence is not overstated.
- [ ] No private competitor API or data structure is copied.
- [ ] The model remains compatible with the approved product requirements.

## 25.3 Phase 02 Exit Criteria

Phase 02 may be marked **APPROVED** when:

1. All critical product requirements have corresponding domain concepts.
2. Entity ownership is unambiguous.
3. Relationships and cardinalities are documented.
4. Transaction-sensitive aggregates have clear boundaries.
5. Core invariants are explicit and testable.
6. Order, payment, inventory, and refund lifecycles are consistent.
7. No unresolved critical domain contradiction remains.
8. The Product Owner accepts important product-level assumptions.

## 25.4 Next Specification Dependency

After approval, proceed to:

`03_DATABASE_BACKEND.md`

Phase 03 must translate this domain model into:

- PostgreSQL table design.
- Primary and foreign keys.
- Unique constraints.
- Check constraints.
- Indexes.
- RLS policies.
- Storage ownership and policies.
- Trusted database functions.
- Edge Function contracts.
- Transaction boundaries.
- Idempotency implementation.
- Migration and rollback strategy.

Do not treat this document's conceptual entity list as an instruction to create every table exactly as named.

Some conceptual entities may be implemented as:

- Database tables.
- Database views.
- Composite types.
- JSON snapshots.
- Transactional functions.
- Derived values.

The database design must preserve the domain invariants even when its physical structure differs.

---

# 26. CHANGE MANAGEMENT

Any material domain change must:

1. Identify the affected entities and relationships.
2. Identify the affected domain invariants.
3. Identify downstream database and API impacts.
4. Identify migration and historical-data implications.
5. Identify authorization and privacy implications.
6. Update this document.
7. Record meaningful changes in the project tracker and issue register.
8. Request Product Owner approval where the change affects product behavior.

Never delete a domain concept merely to reduce implementation complexity without evaluating its business responsibility.

Never add a new domain solely because a competitor has a similarly named class.

**Final principle:** Lokara's domain model must represent its own marketplace business accurately, protect historical transaction integrity, and remain simple enough to implement and maintain with Flutter and Supabase.
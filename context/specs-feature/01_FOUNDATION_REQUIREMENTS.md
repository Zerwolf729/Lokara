# 01 — FOUNDATION REQUIREMENTS

**Project:** Lokara  
**Document:** `01_FOUNDATION_REQUIREMENTS.md`  
**Specification Phase:** 01 — Product Foundation  
**Status:** Proposed Product Baseline — Requires Product Owner Review  
**Primary Market:** Balikpapan, East Kalimantan, Indonesia  
**Expansion Scope:** Indonesia  
**Reference Research:** Shopee Buyer, Shopee Seller Center, Tokopedia Buyer, and TikTok Shop Seller Center  
**Related Documents:**
- `../AI_WORKFLOW_RULES.md`
- `../ARCHITECTURE_CONTEXT.md`
- `../CODE_STANDARDS.md`
- `../PROJECT_OVERVIEW.md`
- `../PROGRESS_TRACKER.md`
- `../UI_CONTEXT.md`
- `../PROJECT_GUIDANCE.md`
- `02_DOMAIN_DATA_MODEL.md`
- `03_DATABASE_BACKEND.md`
- `04_UI_UX_DESIGN_SYSTEM.md`
- `05_FEATURE_IMPLEMENTATION.md`
- `06_QUALITY_INTEGRATION_RELEASE.md`

---

# 1. DOCUMENT PURPOSE

## 1.1 Objective

This document defines the product foundation for Lokara.

It establishes:

- Product vision, objectives, and target market.
- Target users and role responsibilities.
- Product scope and feature priorities.
- Functional and non-functional requirements.
- Core marketplace business rules.
- Buyer, Seller, and Admin responsibilities.
- MVP boundaries and future expansion.
- Product constraints and unresolved owner decisions.
- Implementation guidance and acceptance criteria.

This document is the primary product-level reference for the remaining specifications.

It describes **what Lokara must provide, why it is needed, and which business rules must be respected**.

It does not replace detailed domain modeling, database design, backend security specifications, UI/UX specifications, or feature implementation plans.

## 1.2 Requirement Authority

Use this document together with the following hierarchy:

1. Explicit Product Owner decisions and approved changes.
2. This approved Foundation Requirements document.
3. The approved Domain Data Model.
4. The approved Database and Backend specification.
5. The approved UI/UX Design System.
6. The Feature Implementation specification.
7. The Quality, Integration, and Release specification.
8. Supporting research and technical recommendations.

When documents conflict, do not silently choose one. Record the conflict in `PROJECT_GUIDANCE.md`, identify the affected requirements, and request a decision when necessary.

## 1.3 Requirement Classification

Use these labels to distinguish product requirements from research evidence and implementation proposals.

| Label | Meaning |
|---|---|
| REQUIRED | Mandatory product behavior. |
| MVP | Required for the first usable release. |
| PROPOSED | Recommended design that still requires approval where applicable. |
| DEFERRED | Intentionally excluded from the current release but potentially useful later. |
| EXCLUDED | Not part of the intended product scope. |
| OPEN | Requires a Product Owner decision or additional investigation. |

Do not convert PROPOSED or OPEN decisions into confirmed requirements without authorization.

---

# 2. PRODUCT VISION AND POSITIONING

## 2.1 Product Vision

Lokara is a local-first, multi-vendor marketplace designed to connect buyers with independent local sellers.

Its initial market is Balikpapan and the surrounding East Kalimantan region, with a product foundation that can support broader Indonesian operations when the business is ready.

Lokara should make it easier for buyers to:

- Discover products from local stores.
- Compare available products and prices.
- Understand store information and availability.
- Purchase products through a clear checkout process.
- Track their orders.
- Contact the platform when problems occur.

Lokara should make it easier for sellers to:

- Establish and manage a store.
- Publish products and product variants.
- Manage prices, images, and inventory.
- Receive and process orders.
- Configure store operations and delivery options.
- Monitor basic store performance.

Lokara administrators must be able to operate the marketplace safely through controlled verification, moderation, dispute handling, and audit capabilities.

## 2.2 Product Positioning

Lokara is not intended to be a complete Shopee or Tokopedia clone.

It should prioritize:

1. A simple and understandable marketplace experience.
2. Reliable local product discovery.
3. Practical store and product management.
4. Accurate product, stock, price, and order information.
5. Secure transactions and clear order status.
6. Responsive and consistent mobile experiences.
7. Maintainable architecture that supports future growth.

Avoid implementing large-platform features merely because they exist in reference applications.

Every feature must have a clear user benefit, business justification, and reasonable implementation cost.

## 2.3 Target Market

### Initial market

- Balikpapan.
- Other relevant areas of East Kalimantan.
- Local independent sellers and small businesses.
- Buyers looking for products available from nearby stores.

### Expansion market

Lokara should not hardcode Balikpapan-specific assumptions into its domain model.

Location, service areas, addresses, store operating hours, and delivery configuration should be designed so that other Indonesian cities can be added without redesigning core marketplace entities.

### Localization

- Indonesian is the primary product language.
- English may be supported as a secondary language.
- Currency: Indonesian Rupiah (IDR).
- Prices must be stored and calculated using integer rupiah values, not floating-point monetary arithmetic.
- Dates, numbers, addresses, and user-facing messages must follow appropriate Indonesian localization conventions.

---

# 3. PRODUCT OBJECTIVES

## 3.1 Primary Objectives

| ID | Objective | Expected Outcome |
|---|---|---|
| OBJ-01 | Local product discovery | Buyers can find relevant products and stores. |
| OBJ-02 | Reliable purchasing | Buyers can complete a validated checkout process. |
| OBJ-03 | Seller independence | Sellers can manage their own stores and products. |
| OBJ-04 | Inventory accuracy | Stock and availability remain consistent during purchasing. |
| OBJ-05 | Order transparency | Buyers and sellers can understand order progress. |
| OBJ-06 | Marketplace trust | Seller verification, reviews, moderation, and audit controls are available. |
| OBJ-07 | Responsive experience | Core workflows work across supported mobile and web layouts. |
| OBJ-08 | Maintainable foundation | Product capabilities can be extended without coupling unrelated features. |

## 3.2 Success Criteria

The first release should demonstrate that:

- A buyer can discover an active product and view its details.
- A buyer can select a valid product variant and quantity.
- A buyer can add products to a cart and complete a supported checkout.
- The system prevents invalid stock and price conditions from producing an incorrect order.
- A seller can create and manage a store after the required onboarding process.
- An authorized seller can create, edit, publish, deactivate, and manage products.
- A seller can process orders using valid state transitions.
- Buyers can view their own orders and order status.
- Administrators can verify sellers and perform authorized moderation.
- Sensitive operations are protected by backend authorization.
- Critical user journeys have repeatable automated tests.

Do not measure success only by the number of implemented screens. Measure whether complete business workflows work correctly.

---

# 4. PRODUCT ROLES AND RESPONSIBILITIES

Lokara has three primary application roles: Buyer, Seller, and Admin.

An unauthenticated visitor may access permitted public marketplace content, but must authenticate before performing account-specific or transactional operations.

## 4.1 Guest / Unauthenticated Visitor

**Purpose:** Discover the marketplace before registering or logging in.

Permitted capabilities:

- View public marketplace content.
- Browse published products.
- View public store information.
- Search and filter publicly available products.
- Open product details.
- Access registration and login.

Restricted capabilities:

- Create an order.
- Manage a personal cart across authenticated sessions.
- Submit a review.
- Access private order information.
- Manage a store or product.
- Access administrative operations.

Authentication should be requested when the visitor attempts an operation that requires an account.

## 4.2 Buyer

**Purpose:** Discover products and purchase goods from Lokara stores.

Core responsibilities and capabilities:

- Register and authenticate.
- Manage personal profile information.
- Browse products and stores.
- Search, filter, and sort product results.
- View product details, prices, variants, and availability.
- Manage a wishlist or favorites list.
- Manage delivery addresses.
- Add products to a cart.
- Complete checkout.
- Select an available delivery or pickup option when supported.
- Complete payment through the configured payment provider.
- View order history and order details.
- Track order progress.
- Submit eligible product reviews.
- Receive relevant order notifications.
- Submit support requests or report transaction problems.

Buyer restrictions:

- A buyer can only access their own private cart, addresses, orders, payment information, and account data.
- A buyer cannot change seller-controlled product information.
- A buyer cannot directly change payment status.
- A buyer cannot change an order state through arbitrary client-side requests.
- A buyer cannot review a product without satisfying the verified-purchase requirements.

## 4.3 Seller

**Purpose:** Operate a store and fulfill customer orders.

A Seller is a user who has completed the required store onboarding and verification process.

Core capabilities:

### A. Seller onboarding

- Register or authenticate.
- Submit store information.
- Provide required business and contact information.
- Configure store location and operational details.
- Submit required verification information.
- Track verification status.
- Access seller management capabilities only when permitted by store status.

### B. Store management

- Manage store name, description, logo, and profile information.
- Configure store location and contact details.
- Configure business hours.
- Configure temporary closure or holiday mode.
- Manage supported delivery or pickup options.
- View store activation and verification status.

### C. Product management

- Create products.
- Edit product information.
- Upload product images.
- Manage product categories.
- Create product variants.
- Configure SKU or variant identifiers where applicable.
- Configure prices and available stock.
- Publish or deactivate products.
- View product moderation or suspension status.

### D. Order management

- View orders belonging to the seller's store.
- Inspect order details and purchased items.
- Prepare accepted orders.
- Mark orders ready for shipment.
- Record dispatch information.
- Enter courier and tracking information when required.
- View fulfillment progress.
- Respond to eligible return or refund requests when those capabilities are enabled.

### E. Seller dashboard

Provide practical operational summaries such as:

- Total products.
- Active products.
- Orders awaiting processing.
- Orders awaiting shipment.
- Completed orders.
- Basic sales summaries.

Advanced business intelligence is not required for the initial release.

### Seller restrictions

- A seller can only manage stores and products for which the seller has authorized ownership or membership.
- A seller cannot access another seller's private orders.
- A seller cannot arbitrarily change payment confirmation.
- A seller cannot modify a completed transaction's historical price.
- A seller cannot bypass store verification or moderation.
- A seller cannot grant themselves Admin privileges.

### Buyer and Seller coexistence

A single user account may act as both Buyer and Seller.

Being a Seller must not remove the ability to use normal Buyer functionality.

The application should support role-aware navigation without requiring duplicate user accounts.

The precise account, role, store ownership, and membership model belongs in `02_DOMAIN_DATA_MODEL.md`.

## 4.4 Admin

**Purpose:** Operate and protect the marketplace.

Admin functionality is a Lokara-specific product requirement. It must not be described as a reverse-engineered feature of Shopee or Tokopedia Buyer/Seller APKs.

Recommended initial capabilities:

### A. Marketplace overview

- View basic marketplace activity.
- View seller verification workload.
- Monitor relevant order and transaction issues.
- View moderation and dispute queues.

### B. Seller management

- Review seller onboarding submissions.
- Approve or reject seller verification.
- Suspend or reactivate stores according to authorized policies.
- Record moderation reasons.

### C. Product and store moderation

- Review reported products.
- Remove or suspend prohibited content.
- Review store violations.
- Record moderation actions.

### D. Transaction operations

- Inspect authorized transaction information.
- Review reported order problems.
- Handle eligible disputes and refund requests according to policy.
- Escalate unresolved payment issues.

### E. Audit and access control

- Record privileged actions.
- Preserve administrative action history.
- Restrict access to authorized administrative users.
- Prevent ordinary Buyer/Seller roles from accessing administrative data.

### Admin interface direction

A responsive web-first Admin interface is the recommended MVP direction.

It should support desktop and smaller browser widths. A separate native Admin mobile application is not required by the current product baseline.

This is a proposed product/engineering default, not an observed competitor feature.

---

# 5. PRODUCT SCOPE AND FEATURE PRIORITIES

## 5.1 MVP Scope

The following capabilities define the proposed first usable marketplace release.

### A. Authentication and account

- Registration and login.
- Session management.
- Basic profile management.
- Role-aware access.
- Buyer and Seller account coexistence.
- Seller onboarding and verification status.

### B. Buyer marketplace

- Marketplace homepage.
- Product discovery.
- Product search.
- Basic category browsing.
- Search filtering and sorting.
- Product detail page.
- Product images.
- Product variants.
- Price and stock information.
- Store information.
- Wishlist/favorites.
- Shopping cart.

### C. Checkout and orders

- Delivery address management.
- Checkout validation.
- Single-store checkout in the MVP.
- Available shipping or pickup selection, according to the approved operational model.
- Payment initiation through an approved provider.
- Payment result handling.
- Order history.
- Order detail.
- Order status timeline.
- Basic cancellation handling.
- Transaction issue reporting.

### D. Seller operations

- Seller onboarding.
- Store verification.
- Store profile management.
- Business hours and holiday mode.
- Product CRUD.
- Product image upload.
- Product variants.
- Price and stock management.
- Seller order list.
- Order detail.
- Order fulfillment.
- Courier and tracking information where applicable.

### E. Trust and marketplace operations

- Verified-purchase reviews.
- Basic product and store moderation.
- Seller verification.
- Admin audit trail.
- Order-related notifications.
- Basic dispute and return/refund request foundation (MVP focus on tracking/management workflow foundation; automated processing/policy enforcement deferred pending approved policy).

The exact refund, return, and dispute policy must be documented before implementing final transaction behavior. The foundation supports eligible requests and review workflows; automated financial processing is deferred until the policy is approved.

### F. Platform foundation

- Responsive mobile UI.
- Responsive Admin web interface.
- Server-side validation for critical operations.
- Role and ownership authorization.
- Consistent error handling.
- Automated testing for critical workflows.
- Basic observability and operational logging.

## 5.2 Deferred Features

These features may be considered after the MVP has stable core purchasing and fulfillment workflows.

| Feature | Decision | Reason |
|---|---|---|
| Full voucher and promotion engine | DEFER | Adds complex eligibility, stacking, limits, and pricing rules. |
| Advanced sales analytics | DEFER | Basic operational summaries are sufficient initially. |
| Buyer-Seller real-time chat | DEFER | Requires moderation, abuse prevention, message storage, and notification infrastructure. |
| Seller staff/sub-account management | DEFER | Adds membership and granular permission complexity. |
| Multi-store cart and combined checkout | DEFER | Requires more complex order grouping, payment allocation, and fulfillment. |
| Advanced product recommendations | DEFER | Requires sufficient product and behavioral data. |
| Automated courier aggregator | DEFER | Requires provider contracts, credentials, and integration work. |
| Automated shipping label generation | DEFER | Depends on courier integration. |
| Digital products and bill payments | DEFER | Separate product and fulfillment domain. |
| Advanced seller promotions | DEFER | Not required to validate core marketplace operations. |
| Advanced content creation and media editing | DEFER | High implementation cost with limited MVP value. |
| Offline transactional support | DEFER | Requires explicit conflict and synchronization policies. |

Deferred does not mean permanently rejected. Reconsider these features only when there is a documented business need.

## 5.3 Excluded Features

The following features are outside the intended Lokara product scope unless the Product Owner explicitly changes the direction.

| Feature | Decision | Reason |
|---|---|---|
| Live streaming / live commerce | EXCLUDE | Not part of Lokara's intended product direction. |
| TikTok-style content-driven selling | EXCLUDE | Different product positioning and operational requirements. |
| Missions and reward loops copied from reference apps | EXCLUDE | Not necessary for core marketplace operations. |
| Copying Shopee React Native or TikTok/ByteDance/Lynx architecture | EXCLUDE | Lokara uses its own Flutter architecture. |
| Reusing private competitor APIs or internal SDKs | EXCLUDE | Independent backend contracts and legal/security boundaries are required. |

Do not introduce live streaming as a fallback, optional module, or hidden feature.

## 5.4 Feature Priority Rules

Use this priority model when evaluating new requirements:

- **P0 — Critical:** Required for security, data integrity, or the core purchasing/selling journey.
- **P1 — MVP:** Required for a complete first usable release.
- **P2 — Post-MVP:** Useful after core workflows are stable.
- **P3 — Optional:** Low-priority enhancement.

A feature should not be classified as P0 merely because a competitor implements it.

---

# 6. CORE FUNCTIONAL REQUIREMENTS

## 6.1 Authentication and Identity

| ID | Requirement | Priority |
|---|---|---|
| FR-AUTH-01 | Users must be able to register and authenticate through supported authentication methods. | P0 |
| FR-AUTH-02 | The system must maintain authenticated sessions securely. | P0 |
| FR-AUTH-03 | A user may have Buyer and Seller capabilities simultaneously. | P1 |
| FR-AUTH-04 | Privileged role assignment must be controlled by trusted backend operations. | P0 |
| FR-AUTH-05 | Seller access must depend on the store's permitted onboarding and verification state. | P0 |
| FR-AUTH-06 | Unauthenticated users may access permitted public marketplace information. | P1 |

Implementation guidance:

- Use Supabase Auth as the intended identity provider.
- Do not trust role values supplied by the Flutter client.
- Separate authentication from authorization.
- Resolve the user's permitted capabilities from trusted backend data.
- Handle expired sessions, revoked access, and failed authentication explicitly.

### Approved authentication decisions (Product Owner)

The following are APPROVED product decisions recorded in `PROJECT_GUIDANCE.md` §2.3 and must be honored by this specification and downstream phases:

- Google OAuth is supported.
- Email and Password authentication is supported.
- Email confirmation is enabled.
- New users enter the application with Buyer as their default capability.
- Successful authentication proceeds through application initialization and the Splash Screen before reaching the role-appropriate Homepage.
- One account can have both Buyer and Seller capabilities.
- Seller capability requires onboarding and verification.
- Buyer and Seller modes can be switched without logging out; the application remembers the last valid mode.
- Admin privileges are assigned and enforced through trusted backend authorization; frontend mode selection is not authorization.
- Magic Link and Email OTP are DEFERRED for the current scope; manual account linking is DISABLED unless a future approved decision changes it.

These are approved decisions, not proposals. Provider-linking behavior for two accounts sharing an email must be designed and tested explicitly and must not be assumed safe.

## 6.2 Product Discovery and Catalog

| ID | Requirement | Priority |
|---|---|---|
| FR-CAT-01 | Buyers must be able to browse published products. | P0 |
| FR-CAT-02 | Buyers must be able to search products. | P1 |
| FR-CAT-03 | Buyers must be able to filter and sort product results. | P1 |
| FR-CAT-04 | Buyers must be able to view product details and available variants. | P0 |
| FR-CAT-05 | Product information must include price and availability. | P0 |
| FR-CAT-06 | Product information must identify its associated store. | P1 |
| FR-CAT-07 | Unpublished, suspended, or unavailable products must not be purchasable. | P0 |
| FR-CAT-08 | Product results should support pagination or incremental loading. | P1 |

Implementation guidance:

- Treat product discovery as a query-driven workflow.
- Apply filtering and pagination consistently.
- Avoid loading an entire catalog into client memory.
- Use stable identifiers for products and variants.
- Separate public catalog data from seller-only management data.
- Treat product images as media resources with defined ownership and lifecycle.

## 6.3 Product Details and Variants

A product may contain one or more purchasable variants.

Requirements:

- Display product name and description.
- Display relevant product images.
- Display store information.
- Display product category.
- Display variant options.
- Display the selected variant's price.
- Display available stock or an appropriate availability state.
- Prevent invalid variant and quantity combinations.
- Make unavailable variants clearly distinguishable.

Implementation guidance:

- Treat a variant as the purchasable unit when variants exist.
- Do not assume every product has variants.
- Keep product-level information separate from variant-specific price and inventory.
- Validate the selected variant again on the server during checkout.
- Preserve product and variant identifiers in cart and order records.

## 6.4 Wishlist and Favorites

Requirements:

- Authenticated Buyers may add and remove products from favorites.
- Favorite products must belong to the requesting user.
- Unavailable products must be displayed with an appropriate status.
- Removing a favorite must not modify the actual product.

Research basis:

Tokopedia Buyer contains wishlist-related structural evidence, including `WishListFragment` and wishlist namespaces. Shopee's equivalent naming was not confirmed by the keyword analysis.

Lokara should implement a simple favorites capability without assuming the internal behavior of either reference application.

## 6.5 Shopping Cart

Requirements:

- Buyers may add valid product variants to their cart.
- Buyers may update item quantities.
- Buyers may remove items.
- The cart must display product, variant, quantity, and price information.
- The system must identify unavailable or changed items.
- The cart must not authorize a purchase by itself.
- Cart data must be associated with its authenticated owner.

MVP constraint:

- A cart is limited to one seller/store for checkout.
- Multi-store cart checkout is deferred.

Implementation guidance:

- Revalidate price, stock, product status, and store availability at checkout.
- Do not treat a cart price as the final transaction price.
- Show price or availability changes before order confirmation.
- Prevent duplicate cart entries for the same variant where practical.

## 6.6 Checkout

Checkout is a critical transaction boundary.

Required workflow:

1. Load the current cart.
2. Validate product and variant availability.
3. Validate quantities.
4. Validate current prices.
5. Validate seller/store status.
6. Validate store operating conditions.
7. Validate the delivery address.
8. Calculate shipping or pickup charges according to the approved policy.
9. Calculate the final transaction amount on the server.
10. Establish the transaction and inventory reservation according to the approved payment policy.
11. Initiate payment using the configured provider.
12. Return a safe payment presentation result to the client.
13. Process payment confirmation through trusted backend handling.

Requirements:

- Checkout must not trust client-submitted totals.
- Checkout must not accept stale prices without revalidation.
- Invalid or unavailable stock must prevent order creation.
- Duplicate checkout requests must not create duplicate transactions.
- Failed payment attempts must be handled consistently.
- A payment result displayed by the client must not be treated as authoritative confirmation.

Research basis:

Shopee Buyer contains `ValidateCheckoutRequest`, `ValidateCheckoutResponse`, and related checkout validation models. Tokopedia Buyer contains order submission, address, and payment-related structural evidence.

Lokara should adopt the principle of server-side pre-checkout validation, not copy private competitor APIs or undocumented transaction behavior.

## 6.7 Payment

Requirements:

- Payment processing must use an approved Indonesian payment provider.
- Payment initiation must be performed through a trusted backend operation.
- Payment credentials and secret keys must never be embedded in Flutter code.
- Payment status must be stored separately from order status.
- Webhook notifications must be verified.
- Duplicate webhook events must be handled idempotently.
- Payment failure, expiration, cancellation, and successful payment must be handled explicitly.

Current decision:

- Midtrans Snap and Xendit Invoice are research-backed candidates.
- Neither provider is a confirmed final Product Owner selection.
- Provider selection and commercial terms remain OPEN until approved.

Implementation guidance:

- Define a provider-independent payment interface.
- Keep payment provider-specific payloads out of the core domain model.
- Verify provider signatures server-side.
- Use idempotency keys for payment initiation and webhook processing.
- Never accept a client-side success screen as proof of payment.

The detailed payment contract belongs in `03_DATABASE_BACKEND.md` and `05_FEATURE_IMPLEMENTATION.md`.

## 6.8 Orders and Fulfillment

Requirements:

- Buyers must be able to view their own orders.
- Sellers must be able to view orders belonging to their authorized stores.
- Order details must preserve purchased product and price information.
- Order status changes must follow valid transitions.
- Buyers must be able to see an understandable order timeline.
- Sellers must be able to process and dispatch eligible orders.
- Delivery information must be available to the buyer when applicable.

Proposed Lokara order lifecycle (canonical term: `pending_payment`):

`pending_payment → processing → ready_to_ship → shipped → delivered`

`cancelled` is a terminal alternative state when cancellation is permitted.

Note: research evidence uses the class-name fragment `unpaid` (e.g., `buyer.unpaid`) from reference applications. That is a competitor implementation artifact, not a domain state for Lokara. The canonical Lokara payment-pending state is `pending_payment`; `unpaid` is retained here only as an evidence-side alias and must not be used as a state value.

Keep payment status separate from fulfillment status.

The reference applications show multiple buyer order states, including unpaid, to-ship, to-receive, completed, and cancelled. Lokara uses more explicit internal fulfillment stages so seller operations can be represented clearly.

Do not assume that the exact reference-app state names or transitions must be copied.

## 6.9 Cancellation, Returns, and Refunds

Requirements:

- Cancellation must only be allowed under defined business conditions.
- A seller must not arbitrarily cancel a shipped or delivered order.
- Return/refund requests must be associated with an eligible order or order item.
- Requests must record a reason and relevant evidence where required.
- Authorized users must be able to review and decide eligible requests.
- Refund status must be tracked independently from the order's basic fulfillment state.
- Every administrative decision must be auditable.

Implementation guidance:

- Define separate order, return, and payment/refund state machines.
- Do not overload one `status` field with unrelated states.
- Preserve transaction history.
- Define stock restoration rules for cancelled and returned items.
- Do not assume that every cancellation automatically results in an immediate refund.
- Establish the final return/refund policy before implementing irreversible financial actions.

The reference Seller apps provide structural evidence of return eligibility, reverse workflows, quality checks, and refund-related models. Exact runtime policies were not fully verified.

## 6.10 Reviews and Ratings

Requirements:

- Only authenticated eligible Buyers may submit reviews.
- Reviews must be linked to a verified completed purchase.
- Review content must be associated with the relevant product and purchase.
- Rating values must follow a defined range.
- Review abuse must be reportable and moderatable.
- Buyers must not be able to review arbitrary products without purchase eligibility.

Recommended initial rule:

- Allow a review only after the relevant order item reaches the delivered/completed state.
- Enforce one eligible review per buyer and purchased product according to the final review policy.

The precise uniqueness rule belongs in `02_DOMAIN_DATA_MODEL.md`.

## 6.11 Store Management

Requirements:

- Each store must have an owner.
- Store status must be explicit.
- Store information must be editable only by authorized users.
- Store location must be recorded in a structured manner.
- Business hours must be configurable.
- Temporary closure or holiday mode must be supported.
- Store status and operating conditions must influence purchase availability.

Recommended MVP default:

- One primary store per seller account.
- Revisit multi-store ownership when a documented business requirement exists.

This is an engineering/product default, not a proven limitation of the reference platforms.

## 6.12 Product and Inventory Management

Requirements:

- Sellers may create and update their own products.
- Sellers may manage product variants.
- Sellers may configure prices and stock.
- Product publication must depend on permitted store status.
- Sellers may deactivate products.
- Moderated or suspended products must not be purchasable.
- Stock must never become negative.

Implementation guidance:

- Treat stock updates as concurrency-sensitive operations.
- Use atomic server-side operations for inventory changes.
- Define reservation, confirmation, and release behavior.
- Preserve transaction-time price snapshots.
- Avoid updating historical order prices when a seller changes a current product price.

## 6.13 Shipping, Delivery, and Pickup

Lokara is a local-first marketplace. Delivery configuration must be designed for local sellers and must not assume that every store has identical logistics capabilities.

Requirements:

- Store delivery availability must be identifiable.
- Buyer delivery addresses must be validated.
- Checkout must present only eligible delivery or pickup options.
- Delivery fees must be calculated using the approved policy.
- Sellers must be able to fulfill eligible orders.
- Tracking information must be visible when available.
- Delivery configuration must be extensible to additional Indonesian regions.

Research-backed MVP proposal:

- Seller-defined flat-rate shipping options.
- Manual courier and tracking-number entry after dispatch.
- Optional local pickup if the store supports it.

DEC-021 recommends this approach because it reduces initial integration complexity and provides an upgrade path to a shipping aggregator.

**Owner approval is still required before treating this proposal as the final operational policy.**

Do not implement a courier aggregator or assume real-time shipping rates are available until the Product Owner approves the scope.

## 6.14 Notifications

Initial notification scope:

- Order created.
- Payment status updated.
- Order accepted or processed.
- Order shipped.
- Order delivered.
- Cancellation or refund status updated.
- Seller verification result.
- Important store or product moderation events.

Recommended approach:

- In-app notification records.
- Push notification integration using an abstract notification sender.
- FCM is the proposed initial provider, subject to implementation validation.

Notifications must not be the sole source of truth for transaction status.

## 6.15 Admin and Moderation

Requirements:

- Admin can review seller verification submissions.
- Admin can moderate stores and products.
- Admin can inspect authorized order and dispute information.
- Admin can process permitted moderation and dispute actions.
- Admin actions must be auditable.
- Admin access must be enforced by backend authorization.

Do not rely on hidden frontend buttons as an authorization mechanism.

---

# 7. CORE BUSINESS RULES

These rules define product invariants. The database and backend specifications must translate them into enforceable constraints, policies, transactions, and server-side operations.

| ID | Business Rule | Enforcement Direction |
|---|---|---|
| BR-01 | A user may act as Buyer and Seller simultaneously. | Identity and role model. |
| BR-02 | Only authorized users may manage a store. | Backend ownership and membership checks. |
| BR-03 | A Seller may manage only products belonging to an authorized store. | Backend authorization. |
| BR-04 | Only eligible published products from permitted stores may be purchased. | Server-side catalog and checkout validation. |
| BR-05 | One active purchasable price must apply to each selected variant at checkout. | Server-side validation. |
| BR-06 | Historical order prices must not change when current product prices change. | Order item price snapshots. |
| BR-07 | Stock must never become negative. | Atomic inventory operation and database constraint. |
| BR-08 | Concurrent checkout attempts must not oversell inventory. | Transactional reservation or decrement policy. |
| BR-09 | Checkout totals must be calculated or verified by the backend. | Trusted checkout operation. |
| BR-10 | Duplicate checkout requests must not create duplicate orders or payments. | Idempotency. |
| BR-11 | Payment status must be confirmed through trusted provider/backend handling. | Verified webhook or provider status query. |
| BR-12 | Order transitions must follow a defined state machine. | Backend validation and database enforcement. |
| BR-13 | Sellers cannot modify orders belonging to unrelated stores. | Ownership authorization. |
| BR-14 | Sellers cannot arbitrarily modify payment confirmation. | Trusted payment boundary. |
| BR-15 | Reviews require an eligible completed purchase. | Server-side eligibility validation. |
| BR-16 | Unverified or suspended stores cannot publish or sell products unless explicitly permitted by policy. | Store status and publication rules. |
| BR-17 | Holiday mode and store operating conditions must influence new order availability. | Checkout validation. |
| BR-18 | Delivery fees must be derived from an approved shipping option or policy. | Backend calculation. |
| BR-19 | Return/refund decisions must preserve transaction history. | Separate state machines and audit records. |
| BR-20 | Privileged administrative actions must be auditable. | Append-only administrative audit records. |
| BR-21 | A client must never grant itself privileged roles. | Trusted backend role assignment. |
| BR-22 | Private user, order, and seller data must not be exposed to unrelated accounts. | Backend authorization and data access policies. |

## 7.1 Order State Transition Guidance

Use an explicit transition table.

| Current State | Allowed Next State | Actor / Condition |
|---|---|---|
| pending_payment | processing | Verified successful payment |
| pending_payment | cancelled | Permitted cancellation or payment expiration |
| processing | ready_to_ship | Authorized seller completes preparation |
| processing | cancelled | Only under the approved cancellation policy |
| ready_to_ship | shipped | Authorized seller records dispatch |
| shipped | delivered | Verified delivery or approved confirmation process |
| delivered | — | Terminal fulfillment state |
| cancelled | — | Terminal fulfillment state |

Important:

- Payment status and order status are separate.
- Return/refund processing is a separate workflow.
- Every transition must record its actor, time, and relevant reason.
- Invalid transitions must be rejected server-side.
- The final policy for payment expiration, inventory reservation, and cancellation must be defined in the backend specification.

## 7.2 Inventory Integrity Guidance

The implementation must prevent overselling.

Recommended approach:

1. Validate requested variant IDs and quantities.
2. Lock or atomically update relevant inventory rows.
3. Confirm that sufficient stock is available.
4. Reserve or decrement inventory according to the approved payment policy.
5. Create transaction records consistently.
6. Release reserved stock after an eligible failed or expired payment.
7. Confirm the final stock effect after successful payment.
8. Record stock adjustments for traceability.

Do not implement inventory changes as separate unprotected client requests.

The exact transaction and reservation strategy belongs in `03_DATABASE_BACKEND.md`.

## 7.3 Price Integrity Guidance

- Store monetary values in integer IDR units.
- Calculate line totals on the server.
- Revalidate prices at checkout.
- Preserve price snapshots in order items.
- Keep shipping and discount calculations separate from product prices.
- Reject inconsistent or tampered client totals.
- Define rounding rules before supporting percentage-based discounts.

---

# 8. LOCAL MARKETPLACE REQUIREMENTS

## 8.1 Location-Aware Discovery

The initial product experience should make local stores and products easy to discover.

Recommended capabilities:

- City or region selection.
- Store location information.
- Product availability by service area where supported.
- Store distance or location presentation when reliable location data exists.
- Clear delivery and pickup availability.

Do not require continuous GPS access for basic marketplace browsing.

Allow manual location selection when location permission is unavailable.

## 8.2 Store Operating Hours

Store information should distinguish:

- Permanently active stores.
- Temporarily closed stores.
- Stores outside normal operating hours.
- Stores in holiday mode.
- Stores suspended by Admin.

A product may remain publicly visible even when its store is temporarily unavailable, but checkout must respect the store's operational state.

## 8.3 Local Delivery and Pickup

The product must support local operational models without embedding a single courier or delivery provider into core product logic.

Possible models:

- Seller-defined courier shipping.
- Local delivery configured by the seller.
- Buyer pickup at the store.
- Future third-party delivery aggregation.

Only the approved MVP models should be exposed to users.

## 8.4 Regional Expansion

Do not use hardcoded city lists, delivery fees, or business hours inside Flutter widgets.

Regional rules should be represented as configurable product data or backend policy.

---

# 9. NON-FUNCTIONAL REQUIREMENTS

## 9.1 Usability

- Core workflows must be understandable without extensive instructions.
- Primary actions must be visually distinguishable.
- Important transaction information must be clear.
- Loading, empty, error, and success states must be designed.
- Error messages must explain what happened and what the user can do next.

## 9.2 Responsiveness

- Mobile-first layout for Buyer and Seller experiences.
- Responsive behavior across supported phone sizes.
- Admin interface must support desktop and smaller browser widths.
- Avoid fixed-width layouts that break on narrow screens.
- Lists and product grids must adapt to available space.

## 9.3 Performance

- Avoid unnecessary network requests.
- Paginate large product and order lists.
- Optimize product image dimensions and compression.
- Avoid decoding large images unnecessarily.
- Use appropriate caching for public catalog content.
- Keep expensive calculations and transaction validation on the backend.
- Prevent repeated rebuilds and excessive state subscriptions in Flutter.

## 9.4 Security

- Use Supabase Auth for identity.
- Use PostgreSQL RLS for data-level authorization.
- Use trusted Edge Functions or database operations for sensitive workflows.
- Never embed privileged service-role keys in Flutter.
- Never trust client-supplied roles, prices, payment results, or inventory values.
- Validate uploads and enforce ownership.
- Protect private user and transaction data.
- Record privileged actions.
- Apply least-privilege access.

## 9.5 Reliability and Data Integrity

- Critical transaction operations must be atomic.
- Payment and webhook operations must be idempotent.
- Order state transitions must be validated.
- Inventory must not become negative.
- Historical transaction records must remain consistent.
- Failed network operations must not silently produce partial transactions.
- Retry behavior must be safe.

## 9.6 Accessibility

Recommended baseline:

- WCAG 2.2 AA contrast targets for applicable web interfaces.
- Adequate touch targets.
- Meaningful labels for interactive icons.
- Readable text scaling.
- Clear focus and interaction states.
- Do not communicate important state using color alone.

## 9.7 Maintainability

- Keep Buyer, Seller, and Admin capabilities logically separated.
- Avoid oversized shared controllers or global state objects.
- Keep business rules outside presentation widgets.
- Use clear domain terminology.
- Keep external provider integrations behind abstractions.
- Write automated tests for critical business rules.
- Document important architectural decisions.

## 9.8 Localization and Currency

- Indonesian is the primary language.
- English support should be possible without rewriting UI components.
- Use locale-aware date and number formatting.
- Use integer monetary calculations in IDR.
- Do not concatenate translated text manually across multiple widgets.

## 9.9 Connectivity

The initial product baseline is network-dependent for transactional operations.

The application must:

- Show meaningful network errors.
- Preserve user input where safe.
- Prevent duplicate submission after uncertain network responses.
- Provide retry behavior for safe operations.
- Clearly communicate when an operation has not been confirmed.

Full offline transactional support is deferred. Do not claim that checkout, payment, or order mutation works offline.

---

# 10. IMPLEMENTATION STRATEGY AND ENGINEERING GUIDANCE

## 10.1 Product-to-Implementation Mapping

Use the following responsibility boundaries:

| Layer | Responsibility |
|---|---|
| Flutter Presentation | Screens, forms, user interaction, visual states. |
| Riverpod | Feature state, dependency access, async state handling. |
| Domain | Business entities, use cases, and rules. |
| Repository | Data access contracts and coordination. |
| Supabase | Authentication, relational data, authorization, and storage. |
| Edge Functions / Trusted SQL | Sensitive operations and server-side validation. |
| External Providers | Payment, notification, and future shipping integrations. |

The detailed architecture and package structure belong in `02_DOMAIN_DATA_MODEL.md`, `03_DATABASE_BACKEND.md`, and `05_FEATURE_IMPLEMENTATION.md`.

## 10.2 Feature-First Development

Organize implementation around business capabilities rather than technical file types alone.

Recommended feature boundaries:

- `auth`
- `home`
- `discovery`
- `search`
- `catalog`
- `product`
- `wishlist`
- `cart`
- `checkout`
- `payment`
- `orders`
- `reviews`
- `notifications`
- `buyer_profile`
- `addresses`
- `seller_onboarding`
- `seller_store`
- `seller_products`
- `seller_inventory`
- `seller_orders`
- `seller_fulfillment`
- `admin_sellers`
- `admin_moderation`
- `admin_orders`
- `admin_audit`

This is a logical feature map, not a requirement to create every folder before implementation.

Create modules when their responsibilities are sufficiently defined.

## 10.3 Vertical Slice Implementation

Prefer implementing complete business workflows over creating many disconnected screens.

Recommended implementation order:

1. Authentication and role bootstrap.
2. Public catalog and product detail.
3. Seller onboarding and store ownership.
4. Seller product and variant management.
5. Cart and server-side checkout validation.
6. Payment integration and webhook processing.
7. Order lifecycle and seller fulfillment.
8. Buyer order history and tracking.
9. Reviews and favorites.
10. Admin verification, moderation, and audit.
11. Notifications and operational improvements.

Each slice should include:

- Requirement mapping.
- Domain behavior.
- Backend contract.
- UI states.
- Authorization.
- Error handling.
- Automated tests.
- Verification evidence.

## 10.4 Transaction-Sensitive Development

Treat checkout, payment, inventory, cancellation, and refunds as high-risk workflows.

Before implementation:

1. Define the business state machine.
2. Define permitted actors.
3. Define validation rules.
4. Define transaction boundaries.
5. Define idempotency behavior.
6. Define failure and retry scenarios.
7. Define audit requirements.
8. Define automated tests.

Do not implement these workflows as a sequence of unrelated client-side database writes.

## 10.5 Reference Research Usage

Research targets:

- Shopee Buyer `com.shopee.id` version 3.87.12.
- Shopee Seller Center `com.shopee.shopeeseller` version 3.62.74.
- Tokopedia Buyer `com.tokopedia.tkpd` version 45.4.5.
- TikTok Shop Seller Center `com.tiktokshop.seller` version 11.3.1.

The Seller Center version above is an integrated TikTok Shop/Tokopedia seller application. Do not describe it as an independently verified legacy Tokopedia Seller application.

Use research to understand:

- Buyer and Seller capability boundaries.
- Product and variant management.
- Cart and checkout validation.
- Order lifecycle concepts.
- Fulfillment and return/refund domains.
- Address management.
- Search and product discovery.
- Seller operational settings.
- Application modularity.

### Evidence limitations

The REA archive contains useful structural evidence, class inventories, manifest components, API strings, model inspection, and selected runtime observations.

However:

- Static class names do not prove a feature is reachable.
- Static endpoint strings do not prove a successful API request.
- Model fields do not establish complete business semantics.
- Manifest components do not establish actual screen layouts.
- Emulator failures do not prove the same behavior on real devices.
- Runtime UI comparison remains incomplete for important reference workflows.
- Some Seller workflows are structurally mapped but not fully exercised through authenticated seller sessions.

Therefore, use the following evidence classifications:

| Classification | Meaning |
|---|---|
| VERIFIED | Supported by direct, sufficiently strong evidence. |
| OBSERVED | Directly observed under documented conditions. |
| INFERRED | Reasonable interpretation of structural or indirect evidence. |
| UNKNOWN | Evidence is insufficient. |
| NOT_TESTED | The behavior has not been exercised. |

Do not convert INFERRED, UNKNOWN, or NOT_TESTED into VERIFIED.

## 10.6 Product Decision Framework

Every feature inspired by reference applications must receive one of these decisions:

| Decision | Meaning |
|---|---|
| ADOPT | Use the pattern with minimal adaptation. |
| ADAPT | Keep the underlying idea but redesign it for Lokara. |
| EXCLUDE | Do not implement it. |
| DEFER | Reconsider after the MVP. |
| INVESTIGATE | Gather additional evidence or owner input. |

A decision must consider:

- User value.
- Local market relevance.
- Business necessity.
- Security impact.
- Performance impact.
- Implementation complexity.
- Operational cost.
- Maintenance cost.
- Dependencies.
- Product direction.

Document meaningful decisions and rationale. Do not duplicate the entire REA evidence archive inside this specification.

---

# 11. PRODUCT DECISIONS

The decisions below were delegated by the Project Owner to the AI reviewer and are recorded as the approved product direction in `context/PROJECT_GUIDANCE.md` §7. Full rationale and implementation direction for each decision live in that section.

| ID | Decision | Current Recommendation | Status |
|---|---|---|---|
| OQ-01 | Payment gateway | Midtrans Snap Sandbox via Supabase Edge Functions (approved first adapter); provider-neutral Payment domain; `MockPaymentProvider` fallback. | **APPROVED — Delegated (Guidance §7.1)** |
| OQ-02 | Shipping model | Seller-defined flat-rate options and manual tracking for MVP. | **APPROVED — Delegated (Guidance §7.2)** |
| OQ-03 | Admin delivery format | Responsive Flutter Web/PWA, web-first. | **APPROVED — Delegated (Guidance §7.3)** |
| OQ-04 | Push notification provider | FCM behind a provider abstraction; in-app notifications primary. | **APPROVED — Delegated (Guidance §7.4)** |
| OQ-05 | Category taxonomy | Initial two-level category hierarchy with controlled seed data. | **APPROVED — Delegated (Guidance §7.5)** |
| OQ-06 | Store ownership | One primary store per seller in MVP. | **APPROVED — Delegated (Guidance §7.6)** |
| OQ-07 | Localization | Indonesian primary, English secondary. | **APPROVED — Delegated (Guidance §7.7)** |
| OQ-08 | Local pickup | Local pickup adopted in MVP as a separate fulfillment method. | **APPROVED — Delegated (Guidance §7.8)** |
| OQ-09 | Cancellation and refund policy | Simplified simulated MVP policy: cancellation, 3-day return window, Admin review, simulated refund states; real financial execution excluded. | **APPROVED — Delegated (Guidance §7.9)** |
| OQ-10 | Seller verification requirements | Simple Admin-managed academic verification; draft Store allowed before verification. | **APPROVED — Delegated (Guidance §7.10)** |

### Decision management rules

- Do not silently close OPEN decisions.
- Do not block independent specification work when a decision can remain abstracted.
- Keep provider-specific details behind interfaces.
- Record the owner decision and its date.
- Update affected specifications when a decision changes.
- Do not implement commercial payment or shipping assumptions as final business policy before approval.

---

# 12. REQUIREMENT ACCEPTANCE CRITERIA

A requirement is ready for downstream specification when it is clear, testable, and assigned to the correct domain.

Each requirement should define:

1. Unique requirement ID.
2. User role or system actor.
3. User goal or business purpose.
4. Preconditions.
5. Expected behavior.
6. Validation rules.
7. Success outcome.
8. Failure and edge cases.
9. Authorization requirements.
10. Acceptance criteria.
11. Dependencies.
12. Open decisions, if any.

### Example requirement

**ID:** FR-CHECKOUT-01  
**Title:** Validate checkout before order submission.

**Actor:** Authenticated Buyer.

**Preconditions:**
- Buyer has an authenticated session.
- Cart contains at least one eligible item.
- Buyer has a valid delivery address.

**Expected behavior:**
- The system validates product availability, variant status, price, stock, store status, address, and applicable delivery charges.
- The backend calculates the final amount.
- Invalid checkout attempts are rejected with actionable error information.

**Acceptance criteria:**
- A valid checkout request proceeds to the approved order/payment flow.
- An unavailable variant cannot be purchased.
- Insufficient stock cannot produce a successful order.
- A stale price cannot silently become the final purchase price.
- A modified client total is ignored or rejected.
- Repeated identical requests cannot create duplicate transactions.
- No unauthorized user can create an order on behalf of another buyer.

---

# 13. PHASE 01 DELIVERABLES AND VALIDATION GATE

## 13.1 Required Deliverables

This phase must establish:

- Approved product vision.
- Initial target market.
- Target user roles.
- Product scope.
- MVP feature boundaries.
- Deferred and excluded features.
- Core business rules.
- Functional requirement inventory.
- Non-functional requirement baseline.
- Local marketplace requirements.
- Open product decisions.
- Acceptance criteria.
- Traceability to reference research where applicable.

## 13.2 Validation Checklist

Before approving this document, verify:

- [ ] Lokara's product identity and target market are clear.
- [ ] Buyer, Seller, and Admin responsibilities are separated.
- [ ] Buyer and Seller coexistence is addressed.
- [ ] Guest access boundaries are defined.
- [ ] MVP and post-MVP features are distinguished.
- [ ] Live streaming is explicitly excluded.
- [ ] Digital products are deferred.
- [ ] Chat and advanced voucher systems are not accidentally included in MVP.
- [ ] Checkout and payment integrity requirements are defined.
- [ ] Inventory integrity and overselling prevention are defined.
- [ ] Order lifecycle and cancellation boundaries are documented.
- [ ] Return/refund requirements are represented without inventing an unapproved policy.
- [ ] Local delivery and store operating requirements are addressed.
- [ ] Admin requirements are identified as Lokara-specific.
- [ ] Security and authorization requirements are explicit.
- [ ] Payment and shipping decisions remain correctly classified.
- [ ] Requirements are testable and traceable.
- [ ] Research limitations are not presented as confirmed runtime behavior.
- [ ] No unnecessary technical implementation detail duplicates later specifications.

## 13.3 Phase 01 Exit Criteria

Phase 01 may be marked **APPROVED** only when:

1. Product scope is sufficiently clear.
2. Primary roles and responsibilities are accepted.
3. MVP boundaries are understood.
4. Critical business rules are documented.
5. Major unresolved decisions are explicitly recorded.
6. No critical contradiction remains between product objectives and requirements.
7. The Product Owner has reviewed and approved the baseline.

An OPEN decision does not automatically prevent approval if its scope and downstream dependency are clearly isolated.

## 13.4 Next Specification Dependency

After Phase 01 approval, proceed to:

`02_DOMAIN_DATA_MODEL.md`

The next specification must translate the approved product requirements into:

- Domain entities.
- Entity ownership.
- Relationships.
- Lifecycle models.
- Domain constraints.
- Value objects.
- Business invariants.
- Data ownership boundaries.

Do not begin detailed database schema or UI implementation solely from this document.

---

# 14. CHANGE MANAGEMENT

Any material change to product scope, roles, business rules, or MVP boundaries must:

1. Identify the affected requirement IDs.
2. Explain the reason for the change.
3. Identify affected downstream specifications.
4. Identify security and data-integrity implications.
5. Update the relevant product decision record.
6. Record the change in project documentation.
7. Request Product Owner approval where required.

Do not silently remove requirements to shorten documents or simplify implementation.

Do not add features merely because they appear in competitor applications.

**Final principle:** Lokara should be built around validated user needs and explicit business rules, not around the assumption that a larger competitor's feature set is automatically the correct product scope.
# 01 — Domain Overview

**Phase 02 — Domain and Data Model**
**Source:** `context/specs-feature/02_DOMAIN_DATA_MODEL.md` §2.1, §2.2, §2.3
**Status:** Approved baseline (Owner delegation per Guidance §7/§8.1); technical review complete; formal Owner acceptance is an owner-side item
**Date:** 2026-12-17

---

## 1. Purpose

This document defines Lokara's conceptual domain overview: the business domains, their responsibilities, the conceptual entity landscape, aggregate boundaries, and the boundaries between domains.

It supports the deeper aggregate, entity, data, relationship, lifecycle, invariant, and traceability deliverables (02–11).

## 2. Product Context Summary

Lokara is a local marketplace for Balikpapan and East Kalimantan, Indonesia. Three roles exist: Buyer, Seller, and Admin. A single authenticated User may hold both Buyer and Seller capabilities. Stores are operated by sellers; products are catalog items owned by a Store; transactions flow through cart, checkout, order, payment, fulfillment, and returns.

Architecture constraints relevant to the domain:

- Supabase is the remote source of truth.
- Drift/SQLite provides local persistence, caching, and pending operations.
- Offline-first is supported, but sensitive transactions require server-side validation.
- Authorization is enforced by backend security and RLS, not by frontend visibility alone.
- Payment provider, shipping model, refund policy, and seller verification minimum requirements remain owner decisions.

## 3. Domain Map

### 3.1 Core Business Domains

| Domain | Responsibility | Main Conceptual Entities |
|---|---|---|
| Identity and Access | Account identity, profiles, roles, permissions | User, UserProfile, RoleAssignment |
| Store Management | Store ownership, verification, operating conditions | Store, StoreMember, StoreVerification, StoreOperatingSchedule |
| Catalog | Product taxonomy, listings, variants, media | Category, Product, ProductVariant, ProductOption, ProductOptionValue, ProductImage, ProductModeration |
| Inventory | Stock position, reservations, movement history | InventoryBalance, InventoryReservation, StockMovement |
| Location and Delivery | Addresses, service areas, shipping options | Address, AddressSnapshot, ServiceArea, ShippingOption |
| Favorites | Buyer product preferences | Wishlist, WishlistItem |
| Cart and Checkout | Temporary purchase selection and validated checkout | Cart, CartItem, CheckoutSession, CheckoutItem |
| Order Management | Commercial transactions and historical snapshots | Order, OrderItem, OrderStatusEvent |
| Payment | Payment lifecycle, provider events, refunds | Payment, PaymentAttempt, PaymentEvent, Refund |
| Fulfillment | Shipment packages, tracking, delivery | Shipment, ShipmentEvent |
| Returns and Refunds | Return claims and item-level disposition | ReturnRequest, ReturnItem |
| Reviews | Verified-purchase feedback | Review |
| Discounts | Simple store-level promotions | Discount |
| Notifications | User-facing event messages | Notification, DeviceRegistration |
| Administration | Moderation, privileged operations, audit | ModerationCase, AdminAuditLog |

Note: `AddressSnapshot` and `ShippingSnapshot` are value objects used by Order/Shipment rather than independent aggregates. See 02 and 03.

### 3.2 Subdomain Classification

| Subdomain | Classification | Rationale |
|---|---|---|
| Order / Payment / Inventory | Core | Transaction correctness and financial integrity define business value. |
| Catalog and Product Variant | Core | Determines what can be sold and at what price. |
| Store Management | Supporting | Enables trustworthy seller supply. |
| Cart and Checkout | Supporting | Conversion path into core transaction aggregates. |
| Fulfillment and Returns | Supporting | Post-purchase service, adjacent to payment and orders. |
| Reviews | Supporting | Social proof and moderation-dependent. |
| Notifications and Discounts | Generic / Peripheral | Generic outbound messaging; simple promotions only in MVP. |
| Identity and Access | Generic | Standard authentication plus domain roles. |

This classification is a planning heuristic, not an approved product policy.

## 4. Aggregate Overview

Aggregate roots proposed by master spec 02 §2.3:

1. User — account identity and profile lifecycle.
2. Store — ownership, status, verification, settings.
3. Product — description, variants, media, moderation.
4. Inventory — balance and reservation consistency, anchored by ProductVariant.
5. Cart — temporary buyer selection, one Store in MVP.
6. CheckoutSession — validated purchase preparation (may be logical only).
7. Order — immutable commercial transaction snapshot.
8. Payment — payment lifecycle and provider references.
9. Shipment — package and delivery lifecycle.
10. ReturnRequest — return eligibility and inspection.
11. Review — verified-purchase feedback.
12. ModerationCase — administrative review and decision.

Catalog entities (Category, ProductOption, ProductOptionValue, ProductImage) and administrative entities (AdminAuditLog, DeviceRegistration) are modeled as supporting entities with explicit boundaries in 02 and 07.

## 5. Relationship Landscape

Principal relationships (conceptual; full matrix in 05):

- User 1:0..1 UserProfile; User 1:many RoleAssignment.
- User 1:many Store (MVP one primary); Store 1:many StoreMember.
- Store 1:many Product; Product 1:many ProductVariant; ProductVariant 1:1 InventoryBalance; ProductVariant 1:many InventoryReservation and StockMovement.
- User 1:many Address; Order references an AddressSnapshot (copy, not live reference).
- User 1:0..many Wishlist; Wishlist 1:many WishlistItem.
- User 1:many Cart (MVP one active cart per Store); Cart 1:many CartItem; CartItem references ProductVariant.
- CheckoutSession 1:0..1 Cart; CheckoutSession -> Order creation.
- Order 1:many OrderItem; Order 1:0..many Payment; Payment 1:many PaymentEvent; Payment 1:0..many Refund.
- Order 1:0..many Shipment; Shipment 1:many ShipmentEvent.
- Order 1:0..many ReturnRequest; ReturnRequest 1:many ReturnItem.
- OrderItem 1:0..1 Review (subject to uniqueness policy).
- User 1:many Notification; User 1:many DeviceRegistration (via user ownership).
- Admin actor 1:many AdminAuditLog and ModerationCase assignment.

## 6. Domain Events Candidate Set

Candidate domain events (names are conceptual; actual integration events in Phase 03):

- StoreVerificationSubmitted, StoreVerificationApproved, StoreVerificationRejected.
- ProductPublished, ProductSuspended, ProductArchived.
- StockReserved, StockReleased, StockConsumed, StockAdjusted, StockReturned.
- CartItemAdded, CartItemRemoved, CartCleared.
- CheckoutValidated, CheckoutExpired, OrderCreated.
- PaymentInitiated, PaymentSucceeded, PaymentFailed, PaymentExpired.
- RefundRequested, RefundApproved, RefundCompleted, RefundFailed.
- ShipmentDispatched, ShipmentDelivered, ShipmentDeliveryFailed.
- ReturnRequested, ReturnApproved, ReturnRejected, ReturnReceived, ReturnInspected, ReturnCompleted.
- ReviewSubmitted, ReviewModerated.
- NotificationDispatched.

Event-to-aggregate mapping and integration consequences are deferred to Phase 03/05 analysis.

## 7. Domain Boundaries and Ownership Rules

1. Order must never rewrite Product, Variant, or Inventory current state; it owns immutable snapshots.
2. Payment events must not edit product price or order fulfillment directly; they transition Payment and may trigger Order transition through a trusted domain operation.
3. Review must not change order fulfillment status.
4. Shipment update must not independently mark a Payment as succeeded.
5. Cart price is informational and non-authoritative.
6. Inventory balance is authoritative; Flutter clients must not write authoritative inventory totals.
7. Admin privileges cannot be self-assigned and are not Store membership.
8. AdminAuditLog and StockMovement records are append-only for ordinary application operations.
9. Historical transaction records (Order, OrderItem, Refund, AddressSnapshot, ShippingSnapshot) are immutable after completion except through explicit correction workflows with audit.

## 8. Explicit Exclusions and Deferred Scope

Deferred or out of scope at this stage (see spec 02 §24 and Phase 01 OQ-08/OQ-09/OQ-10):

- Live commerce and live streaming (EXCLUDED per AGENTS.md §3).
- Chat (DEFERRED per spec 02 DM-DEC-16).
- Digital products (DEFERRED per DM-DEC-18).
- Full voucher/campaign engine, reward systems (DEFERRED).
- Multi-cart/multi-store combined checkout in MVP (DEFERRED per single-store cart).
- Split shipments (domain supports future; MVP one shipment per order recommended).
- Geospatial radius delivery (post-MVP unless approved).
- Split payments, wallets, buy-now-pay-later (not described in approved requirements).

Local pickup (OQ-08) is APPROVED: `store_pickup` is a separate fulfillment method in the MVP (Guidance §7.8).

## 9. Compatibility Constraints

- Domain must support Flutter, Riverpod, Supabase/PostgreSQL, RLS, Drift/SQLite, and offline-first sync.
- Domain identity must remain separate from local synchronization metadata (local_id, remote_id, sync_status, pending_operation) — see spec 02 §21.4.
- Domain must be provider-independent for payment (provider-neutral Payment/PaymentEvent); provider specifics belong in integration contracts.
- Money uses integer minor units; IDR only active currency but currency code preserved.

## 10. Validation and Open Issues

- Phase 01/02 baselines are approved at the delegation level (Guidance §7/§8.1); formal Owner acceptance of the baseline documents is an owner-side step.
- Product verification requirements (OQ-10) affect StoreVerification required fields; this document treats verification as a workflow with submissions and decisions, not a fixed document checklist.
- Refund policy (OQ-09) affects ReturnRequest/Refund state sequencing; the model keeps separation and defers exact sequencing.
- Open domain questions are recorded in 10.

## 11. References

- `context/specs-feature/02_DOMAIN_DATA_MODEL.md` §2, §18, §19, §20.7, §21.4, §24.
- `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md` §6.8, §11 (OQ items).
- `context/specification-analysis/phase-01-foundation/10_OPEN_QUESTIONS_AND_ASSUMPTIONS.md`.
- `context/PROGRESS_TRACKER.md` §4, §6.
- `context/PROJECT_GUIDANCE.md` §6, §17.
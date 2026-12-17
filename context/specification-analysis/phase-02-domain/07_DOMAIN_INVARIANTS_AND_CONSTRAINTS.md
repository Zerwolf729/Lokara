# 07 — Domain Invariants and Constraints

**Phase 02 — Domain and Data Model**
**Source:** `context/specs-feature/02_DOMAIN_DATA_MODEL.md` §19, §20.7–20.8, §22
**Status:** Approved baseline (Owner delegation per Guidance §7/§8.1); technical review complete; formal Owner acceptance is an owner-side item
**Date:** 2026-12-17

---

## 1. Purpose

Defines invariants that must hold regardless of UI or API, plus constraints derivable from Phase 01 business rules.

## 2. Master-Spec Invariants (DM-01..22)

| ID | Invariant | Enforcement | Testable | Owner |
|---|---|---|---|---|
| DM-01 | User may hold Buyer + Seller simultaneously | Role model | Yes | Access |
| DM-02 | Admin privilege cannot be self-assigned | Trusted role grant | Yes | Access |
| DM-03 | Store has authorized owner | Ownership constraint | Yes | Store |
| DM-04 | Store members access only permitted resources | Membership authorization | Yes | Store |
| DM-05 | Product belongs to one Store | FK + validation | Yes | Catalog |
| DM-06 | Purchasable Product resolves to valid Variant | Domain validation | Yes | Catalog |
| DM-07 | Variant has one authoritative inventory balance | Inventory model | Yes | Inventory |
| DM-08 | Available inventory ≥ 0 | Atomic update + DB constraint | Yes | Inventory |
| DM-09 | Reservations ≤ available inventory | Transactional validation | Yes | Inventory |
| DM-10 | Cart belongs to one User + one Store (MVP) | Ownership + Store constraint | Yes | Cart |
| DM-11 | Cart price not authoritative | Server-side revalidation | Yes | Checkout |
| DM-12 | Order belongs to one Buyer + one Store | Referential integrity | Yes | Order |
| DM-13 | OrderItem preserves historical product/price | Immutable snapshot | Yes | Order |
| DM-14 | Order transitions follow approved lifecycle | Trusted transition op | Yes | Order |
| DM-15 | Payment status independent of fulfillment | Separate state models | Yes | Payment |
| DM-16 | Provider events processed idempotently | Unique event ref | Yes | Payment |
| DM-17 | Historical address and shipping charges unchanged | Snapshots | Yes | Order |
| DM-18 | Refund ≤ eligible refundable amount | Financial validation | Yes | Refund |
| DM-19 | Return quantity ≤ eligible purchased quantity | Item validation | Yes | Return |
| DM-20 | Reviews require eligible purchase | Trusted validation | Yes | Review |
| DM-21 | Notifications belong to intended User | Ownership auth | Yes | Notification |
| DM-22 | Administrative decisions auditable | Append-only audit | Yes | Admin |

## 3. Derived Business-Rule Constraints

| Constraint | Basis | Enforcement |
|---|---|---|
| Purchasable variant requires price > 0 and valid currency | Phase 01 BR-11/§7.3 | Domain + DB check |
| SKU unique per Store | Spec §5.3 | Constraint |
| Product slug unique per Store | Spec §5.2 | Constraint |
| One primary image per product | Spec §5.5 | Constraint / partial unique index |
| One default address per purpose | Spec §7.1 | Constraint |
| One active cart per (user, store) | Spec §9.1 | Constraint |
| One variant per cart | Spec §9.2 | Constraint |
| Order total ≥ 0; discount does not make total negative | Spec §15.1 | Check |
| Refund total ≤ paid amount | Spec §13.3 | Domain validation |
| Review rating 1–5 | Spec §14.1 | Check |
| Order status/actor consistent with allowed transitions | Spec §10.5 | Trusted op |
| Payment event unique per (provider, provider_event_id) | Spec §11.3 | Unique constraint |
| Checkout idempotency key scoped and unique | Spec §9.3, §20.8 | Unique constraint |
| Stock movement never edited, only appended | Spec §6.3 | Append-only policy + RLS |

## 4. Cross-Aggregate Constraints (Trusted Operations Only)

1. `create_order` must atomically reserve inventory and create Order (+ payment intent only if policy allows).
2. `confirm_payment` must deduplicate provider event, consume reservation, transition Order.
3. `expire/fail_payment` must release reservation and update Order per policy.
4. `approve_refund` must validate refundable amount, create Refund, audit.
5. `publish_product` must validate Store status and valid variants.
6. `verify_store`/`suspend_store`/`moderate_*` must be Admin-authorized and audited.

These cannot be satisfied by independent Flutter writes (spec §20.7).

## 5. Authorization Invariants

- Buyer can only access own carts, wishlists, addresses, orders, reviews, notifications.
- Seller can only access Store-owned resources via Store membership.
- Admin operations require trusted role; Admin is not Store membership.
- Guest browsing is read-only; no persistent cross-session cart (ASM-08).
- Backend visibility and RLS, not UI hiding, enforce access.

## 6. Data Integrity and Historical Snapshot Invariants

- OrderItem snapshot fields are authoritative for historical display.
- AddressSnapshot and ShippingSnapshot are copies, not live references.
- Product/Variant edits never rewrite OrderItem.
- Store closure/suspension does not alter historical Orders.
- StockMovement and AdminAuditLog append-only for ordinary app ops.
- Soft delete/archiving preferred over physical delete for products/stores; transactions retained.

## 7. Idempotency Invariants

Required idempotency candidates: checkout submission, order creation, payment initiation, payment webhook processing, refund initiation, inventory reservation/release. A duplicate request returns the original result where appropriate (spec §20.8).

## 8. Testability Mapping (Spec §22)

- Identity/store: DM-01..04, store suspension blocking publication.
- Catalog/inventory: DM-05..09, variant validation, no negative stock, snapshot stability.
- Cart/checkout: DM-10..11, quantity/positivity, stale price rejection, idempotent duplicate checkout.
- Order/payment: DM-12..16, invalid transition rejection, trusted payment confirmation, duplicate event safety.
- Fulfillment/returns/reviews: DM-17..20, tracking chronology, refund cap, review eligibility.
- Authorization: Buyer/Seller/store member/Admin/unauthenticated matrix; hidden UI is not a security test.

## 9. Resolution Status

- OQ-09 resolved: the invariants hold and the boundaries are now defined per approved policy (Guidance §7.9) — 3-day return window, Admin-approved refunds, simulated states, idempotent stock restoration.
- OQ-10 resolved: store verification constraints defined per Guidance §7.10 (simple academic submission fields; Admin approval required).
- OQ-08 resolved: pickup is a distinct fulfillment method per Guidance §7.8; DM-18/DM-19 fulfillment conditions account for it.
- Review uniqueness resolved: per (buyer, product) per Guidance §7.11 (P2-DEC-07).
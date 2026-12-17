# 02 — Domain Boundaries and Aggregates

**Phase 02 — Domain and Data Model**
**Source:** `context/specs-feature/02_DOMAIN_DATA_MODEL.md` §2.3, §5.2–§5.6, §6, §9–§13, §17–§20.7
**Status:** Approved baseline (Owner delegation per Guidance §7/§8.1); technical review complete; formal Owner acceptance is an owner-side item
**Date:** 2026-12-17

---

## 1. Purpose

Defines aggregate roots, aggregate boundaries, consistency rules, and why each entity belongs to its aggregate. Separates aggregates from entities, value objects, and supporting/derived structures. Avoids oversized aggregates and unnecessary coupling.

## 2. Aggregate Catalog

| Aggregate Root | Included Entities/Records | Excluded (other aggregates) | Consistency Boundary |
|---|---|---|---|
| User | User, UserProfile | RoleAssignment? (see note) | Identity/profile integrity; roles handled via trusted operations. |
| Store | Store, StoreMember, StoreVerification, StoreOperatingSchedule | Products, Inventory, Orders | Store existence, ownership, membership, verification and schedule integrity. |
| Product | Product, ProductVariant, ProductOption, ProductOptionValue, ProductImage, ProductModeration | InventoryBalance, Orders, Reviews | Publishable variant configuration and media/moderation records. |
| Inventory (anchor: ProductVariant) | InventoryBalance, InventoryReservation, StockMovement | Orders, Payments | Atomic stock availability and reservation ledger consistency. |
| Cart | Cart, CartItem | Orders, Inventory reservations | Temporary selection integrity; price revalidation at checkout. |
| CheckoutSession | CheckoutSession, CheckoutItem | Cart (input), Order (output) | Validated totals and idempotency for order creation. |
| Order | Order, OrderItem, OrderStatusEvent | Payment, Shipment, ReturnRequest | Immutable commercial snapshot and status history. |
| Payment | Payment, PaymentAttempt, PaymentEvent, Refund | Order, ReturnRequest, Shipment | Payment lifecycle, provider event deduplication, refund limits. |
| Shipment | Shipment, ShipmentEvent | Order, ReturnRequest | Package and tracking lifecycle. |
| ReturnRequest | ReturnRequest, ReturnItem | Refund, Shipment | Claim and item disposition, subject to approved policy. |
| Review | Review | Order (eligibility source) | Review content and moderation; eligibility enforced from purchase data. |
| ModerationCase | ModerationCase, AdminAuditLog (cross-cutting) | Product/Store/Review states via operations | Case tracking and privileged decision audit. |

Notes:

- RoleAssignment is owned by the identity/access boundary but is updated only by trusted administrative or signup flows; it is not embedded inside User for consistency. This document treats User and UserProfile as one identity aggregate root with RoleAssignment as a separate authorization record governed by trusted operations.
- AdminAuditLog is an append-only cross-cutting audit record written by trusted operations across aggregates; it is not a full aggregate of all audited state.
- Inventory is anchored on ProductVariant because stock exists per purchasable unit. InventoryBalance and InventoryReservation are consistency companions to the variant's stock ledger.

## 3. Aggregate Boundary Rationale

### 3.1 Order vs Payment vs Shipment vs Return

- Order owns the commercial fact (items, prices, snapshots, status).
- Payment owns settlement facts and provider events; it may transition the Order via a trusted checkout/payment-confirmation operation, never by direct client write.
- Shipment owns physical dispatch and tracking facts.
- ReturnRequest owns the buyer claim and item disposition; Refund owns money movement.

Keeping these separate prevents one aggregate mutation from silently implying another (e.g., a payment webhook must not mark an order shipped; a shipment delivery must not mark a payment succeeded).

### 3.2 Cart vs Order

Cart is temporary, non-authoritative, and single-store in MVP. Checkout is the explicit transition boundary that creates Order and coordinate inventory reservation/payment initiation. A cart is not an order; a checkout session may be logical-only.

### 3.3 Product vs Inventory vs Catalog Media

Product holds description, variants, and moderation; InventoryBalance/StockMovement hold stock truth; ProductImage holds media references. Product aggregate publishes variant configuration, but stock is mutated only through inventory operations (reservation/consumption/release/adjustment) with atomicity and movement records.

### 3.4 Store vs Product vs Membership

Store owns ownership, status, verification, schedule. StoreMember governs operational access. Products reference Store ownership. A suspended store must block new sales/public purchasing; existing historical orders remain intact.

### 3.5 Return vs Refund vs Shipment

ReturnRequest/ReturnItem represent the claim and physical item disposition. Refund represents financial reimbursement. Shipment remains logistics. A refund may occur without a physical return if policy permits; physical receipt does not guarantee refund success.

## 4. Consistency Rules by Aggregate

1. Order: once created, financial fields and snapshots are immutable; status transitions follow the allowed table and append OrderStatusEvent.
2. Payment: provider events verified, deduplicated by provider event id, processed idempotently; Payment status independent of Order fulfillment.
3. Inventory: available = on_hand − reserved; no negative available; reservations cannot exceed available; movement history reconcilable with balance.
4. Cart: quantity > 0; one variant per cart; price non-authoritative; revalidate at checkout.
5. Product: at least one purchasable variant for public purchase; store must be permitted to sell; moderation status is separate from commercial lifecycle.
6. Review: eligibility tied to delivered/eligible purchase; duplicate per approved uniqueness policy; moderation does not rewrite purchase.
7. Return: requested quantity cannot exceed eligible purchased quantity; refunds cannot exceed refundable amount.
8. Store: membership revocation does not delete historical transaction ownership.

## 5. Boundary Violations to Prevent

- Flutter writing InventoryBalance directly.
- Flutter writing Order totals from client-supplied values.
- Payment success inferred from client callback.
- OrderItem derived by joining current Product at display time.
- Refund exceeding remaining refundable amount.
- Review eligibility inferred from UI state.
- Admin privilege granted by a user-editable profile field.
- Store membership granting platform admin rights.

## 6. Cross-Aggregate Interactions (Trusted Operations)

- Checkout creation: validate cart/stock/address/shipping/discount, reserve stock, create order + payment intent (if policy permits), record status events.
- Payment confirmation: verify provider event, update payment, consume reservation, transition order to processing (or approved policy state), emit notification.
- Payment failure/expiry: release reservation, transition order to cancelled/expired per policy, record events.
- Refund approval: validate amount/eligibility, create refund, mark return item disposition, audit.
- Shipment dispatch/delivery: update shipment events and order status via authorized seller/admin operations; delivery confirmation may enable review eligibility per policy.
- Moderation actions: update product/store/review status via authorized admin operations and audit.

Exact workflows, idempotency scope, and transaction boundaries are Phase 03/05 topics; here only aggregate ownership is defined.

## 7. Anti-Corruption and Provider Boundaries

- Payment provider payloads are quarantined in provider-specific integration code; core Payment/PaymentEvent use provider-neutral fields.
- Courier/provider tracking data maps into ShipmentEvent via an integration adapter.
- Supabase Auth maps to User via auth subject; credentials are not duplicated.
- Competitor structures are research inputs, not schemas.

## 8. Decisions

| Topic | Current Direction | Status |
|---|---|---|
| RoleAssignment ownership | Separate authorization record, trusted updates | APPROVED — Guidance §7.11 (P2-DEC-01) |
| Inventory anchor | ProductVariant | REQUIRED (spec 02 DM-DEC-06, P2-DEC-02 approved) |
| CheckoutSession persistence | Optional logical boundary; no dedicated table required | APPROVED — Guidance §7.11 (P2-DEC-03) |
| Split shipment support | Domain extensible; MVP one shipment/order | APPROVED — Guidance §7.11 (one Shipment per Order in MVP) |
| Pickup method | Separate fulfillment method (store_pickup) | APPROVED — Guidance §7.8 (OQ-08) |
| Refund sequencing | Defined per approved OQ-09 policy (Guidance §7.9) | APPROVED — Guidance §7.9 |

## 9. Validation Checklist

- [x] Every aggregate has a root and responsibility.
- [x] Boundary violations are listed.
- [x] Cross-aggregate trusted operations identified.
- [x] No aggregate contains another aggregate's protected state without a defined operation.
- [ ] Product Owner confirmation of RoleAssignment boundary and Inventory anchor (now APPROVED — Guidance §7.11 (P2-DEC-01, P2-DEC-02)).

## 10. References

- Spec 02 §2.3, §9.3, §10.4–10.7, §11.1–11.5, §12, §13, §17, §19, §20.7–20.8.
- Phase 01 OQ-08/OQ-09 and DEC-020/DEC-021 tracking.
# 05 — Entity Relationship Matrix

**Phase 02 — Domain and Data Model**
**Source:** `context/specs-feature/02_DOMAIN_DATA_MODEL.md` §18
**Status:** Approved baseline (Owner delegation per Guidance §7/§8.1); technical review complete; formal Owner acceptance is an owner-side item
**Date:** 2026-12-17

---

## 1. Purpose

Documents every conceptual relationship with source, target, cardinality, ownership, optionality, lifecycle dependency, deletion implications, and affected business rules.

## 2. Relationship Matrix

| # | Source | Target | Cardinality | Ownership | Optional | Lifecycle Dependency | Deletion Rule |
|---|---|---|---|---|---|---|---|
| R-01 | User | UserProfile | 1 : 0..1 | User | Yes | Profile follows User | Profile archived/deleted with User per retention policy |
| R-02 | User | RoleAssignment | 1 : 0..many | User (record) | Yes | Roles revoked, history kept | Revoke, not physical delete |
| R-03 | User | Store | 1 : 0..many | User (owner_id) | Yes | One primary Store in MVP | Store closed, not deleted, if orders exist |
| R-04 | Store | StoreMember | 1 : 0..many | Store | No (owner exists) | Membership follows Store | Revoke membership; preserve order ownership |
| R-05 | Store | StoreVerification | 1 : 0..many | Store | Yes | Verification history retained | Retain; audit |
| R-06 | Store | StoreOperatingSchedule | 1 : 0..many | Store | Yes | Schedule edit does not alter history | Replace schedule rows; no order impact |
| R-07 | Store | Product | 1 : 0..many | Store | Yes | Product follows Store status | Archive Product; block sale if Store suspended |
| R-08 | Category | Product | 1 : 0..many | Category (reference) | No (active publish) | Category rename/deactivate keeps products understandable | Deactivate Category; no cascade delete of Product |
| R-09 | Product | ProductVariant | 1 : 1..many | Product | No | At least one purchasable variant | Variant archived; OrderItem snapshots preserved |
| R-10 | Product | ProductOption | 1 : 0..many | Product | Yes | Options define variant dims | Option removal validated against variants |
| R-11 | ProductOption | ProductOptionValue | 1 : 1..many | ProductOption | No | Values belong to option | Restrict delete if referenced |
| R-12 | Product | ProductImage | 1 : 0..many | Product | Yes | Ordered media | Delete image allowed; keep at least none required |
| R-13 | ProductVariant | InventoryBalance | 1 : 1 | Inventory | No | Balance exists with variant | No delete; archive path |
| R-14 | ProductVariant | InventoryReservation | 1 : 0..many | Inventory | Yes | Reservation history retained | Consumed/released/expired only |
| R-15 | ProductVariant | StockMovement | 1 : 0..many | Inventory | No (on change) | Movement ledger immutable | Append-only; corrections = new movement |
| R-16 | User | Address | 1 : 0..many | User | Yes | User-owned | Delete allowed if not snapshotted by Order |
| R-17 | Store | ServiceArea | 1 : 0..many | Store | Yes | Coverage | Safe to remove if no contract binding |
| R-18 | User | Wishlist | 1 : 0..many | User | Yes | One default in MVP | Delete wishlist removes items |
| R-19 | Wishlist | WishlistItem | 1 : 0..many | Wishlist | No | Items follow wishlist | Cascade wishlist items |
| R-20 | WishlistItem | Product | many : 1 | Product (reference) | No | Product can become unavailable | Removing favorite never deletes Product |
| R-21 | User | Cart | 1 : 0..many | Cart | Yes | One active cart per Store | Abandon converts status; not an order |
| R-22 | Cart | CartItem | 1 : 0..many | Cart | No | Items follow cart | Cascade cart items on cart discard |
| R-23 | CartItem | ProductVariant | many : 1 | Product (reference) | No | Price revalidated at checkout | Removing item never deletes variant |
| R-24 | Cart | CheckoutSession | 1 : 0..1 | Checkout | Yes | Checkout consumes cart | Session expires independent of cart |
| R-25 | CheckoutSession | CheckoutItem | 1 : 1..many | Checkout | No | Validated items | Session/order relation recorded |
| R-26 | CheckoutSession | Order | 1 : 0..1 | Order (created) | Yes | Order creation idempotent | Failed checkout does not delete order |
| R-27 | User | Order | 1 : 0..many | Order (buyer_id) | Yes | Buyer ownership | Orders never hard-deleted while retained |
| R-28 | Store | Order | 1 : 0..many | Order (store_id) | Yes | Seller transaction ownership | Store closure does not delete orders |
| R-29 | Order | OrderItem | 1 : 1..many | Order | No | Historical snapshot | Cascade within order archive only |
| R-30 | Order | OrderStatusEvent | 1 : 0..many | Order | Yes (starts at creation) | Transition history | Append-only |
| R-31 | Order | Payment | 1 : 0..many | Payment | Yes | Payment per order | Payments retained |
| R-32 | Payment | PaymentAttempt | 1 : 0..many | Payment | Yes | Attempt history | Attempts retained |
| R-33 | Payment | PaymentEvent | 1 : 0..many | Payment | Yes | Provider events deduplicated | Append-only |
| R-34 | Payment | Refund | 1 : 0..many | Payment | Yes | Refunds capped by refundable | Refund records retained |
| R-35 | Order | Shipment | 1 : 0..many | Shipment | Yes | One shipment MVP | Shipment retained |
| R-36 | Shipment | ShipmentEvent | 1 : 0..many | Shipment | Yes | Tracking history | Chronological, append-only |
| R-37 | Order | ReturnRequest | 1 : 0..many | Return | Yes | Eligible claims | Retained |
| R-38 | ReturnRequest | ReturnItem | 1 : 1..many | Return | No | Item-level claim | Follows return request |
| R-39 | OrderItem | Review | 1 : 0..1 | Review | Yes | Delivered eligibility | Retain with moderation |
| R-40 | User | Notification | 1 : 0..many | User | Yes | Private ownership | Delete/expire allowed |
| R-41 | User | DeviceRegistration | 1 : 0..many | User | Yes | Tokens rotate | Revoke invalid tokens |
| R-42 | Admin (User) | ModerationCase | 1 : 0..many | Moderation | Yes | Case assignment | Retained for audit |
| R-43 | Admin (User) | AdminAuditLog | 1 : 0..many | Moderation | Yes | Append-only | Never physically modified |
| R-44 | ModerationCase | Product/Store/Review/User | many : 1 (polymorphic) | Moderation | Yes | Case references target | Target deletion does not erase case record |

## 3. Cardinality Summary Notes

- Order : Payment is 1:0..many (an order may have several payment records/attempts over its lifecycle; a single Payment with multiple attempts is the normal shape).
- Product : ProductVariant is 1:1..many; a product without meaningful options still has a default variant (ASM-02).
- Cart : Order is not direct; CheckoutSession mediates the transition.
- Store : Product and Store : Order are independent ownership edges; both anchor seller-side visibility.
- ReturnRequest : Refund is not direct; Refund references Payment and optionally ReturnRequest.

## 4. Deletion and History Rules

1. Historical transaction records (Order, OrderItem, Payment, PaymentEvent, Refund, Shipment, ReturnRequest, AdminAuditLog, StockMovement) must not be hard-deleted while retained.
2. Product/Variant deletion must not break OrderItem traceability; snapshot fields are authoritative.
3. Store closure/suspension must not delete or alter historical Orders.
4. Address deletion is allowed only when no Order snapshot depends on it; snapshots are copies, not FKs.
5. Membership revocation must not delete former members' historical actor references.

## 5. Resolved Relationship Questions

- Review uniqueness is per (buyer, product) — APPROVED (Guidance §7.11 P2-DEC-07).
- Refund does not always require a ReturnRequest — APPROVED (Guidance §7.11 P2-DEC-05, consistent with OQ-09 policy in §7.9).
- Whether pickup uses ServiceArea or ShippingOption only — OQ-08.
- Whether ClientCheckout persists — spec allows logical-only; affects R-24/R-26.
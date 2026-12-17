# 06 — Domain Lifecycles and State Transitions

**Phase 02 — Domain and Data Model**
**Source:** `context/specs-feature/02_DOMAIN_DATA_MODEL.md` §10.4–10.5, §11.4, §12.2–12.3, §13, §17.1, §20.6
**Status:** Approved baseline (Owner delegation per Guidance §7/§8.1); technical review complete; formal Owner acceptance is an owner-side item
**Date:** 2026-12-17

---

## 1. Purpose

Documents state machines, allowed/prohibited transitions, required conditions, and event recording. Policy-dependent sequencing is defined per approved OQ-09/OQ-10 (Guidance §7.9/§7.10).

## 2. Order Lifecycle (Canonical)

States: `pending_payment`, `processing`, `ready_to_ship`, `shipped`, `delivered`, `cancelled`.

| From | To | Condition | Actor | Event |
|---|---|---|---|---|
| pending_payment | processing | Payment confirmed by trusted backend | Backend | OrderStatusEvent |
| pending_payment | cancelled | Payment expired or permitted cancellation | Backend/Buyer per policy | OrderStatusEvent |
| processing | ready_to_ship | Authorized Seller completes preparation | Seller (authorized member) | OrderStatusEvent |
| processing | cancelled | Approved cancellation condition | Seller/Admin/Buyer per OQ-09 | OrderStatusEvent |
| ready_to_ship | shipped | Seller records dispatch | Seller | OrderStatusEvent |
| shipped | delivered | Verified delivery or approved confirmation | Seller/Admin/proof | OrderStatusEvent |
| delivered | — | Terminal fulfillment state | — | — |
| cancelled | — | Terminal state | — | — |

Return/refund are separate lifecycles, not backward order transitions. Payment confirmed must never be inferred from client callback. Each meaningful transition appends OrderStatusEvent (previous, new, actor, reason, metadata, occurred_at).

## 3. Payment Lifecycle (Separate from Order)

States: `pending`, `processing`, `paid`, `failed`, `expired`, `cancelled`, `partially_refunded`, `refunded`.

| From | To | Condition | Actor |
|---|---|---|---|
| pending | processing | Provider indicates in-flight/unknown | Backend integration |
| pending | paid | Verified provider event | Backend integration |
| pending | failed | Verified provider failure | Backend integration |
| pending | expired | Expiry reached without success | Backend job |
| processing | paid | Verified provider event | Backend integration |
| processing | failed | Verified provider failure | Backend integration |
| processing | cancelled | Cancellation before completion | Backend integration |
| paid | partially_refunded | Partial refund succeeded | Backend integration |
| partially_refunded | refunded | Refund of remainder succeeded | Backend integration |
| paid | refunded | Full refund succeeded | Backend integration |
| partially_refunded/refunded | — | Terminal financially | — |
| failed | cancelled | Provider/order cancellation | Backend integration |

Rules: provider authenticity verified server-side; events deduplicated by provider event id; processing idempotent; client success screen is not confirmation. Payment status and Order status are separate state machines (DM-15). Provider is APPROVED (Guidance §7.1 — Midtrans Snap Sandbox first adapter, MockPaymentProvider fallback).

## 4. Inventory and Reservation Lifecycle

InventoryBalance: no discrete lifecycle; invariants (on_hand ≥ 0, reserved ≥ 0, reserved ≤ on_hand) hold continuously.

InventoryReservation states: `active`, `consumed`, `released`, `expired`.

| From | To | Condition | Actor |
|---|---|---|---|
| (created) | active | Reservation valid | Trusted backend |
| active | consumed | Payment/order confirmed per policy | Backend |
| active | released | Cart/order cancelled before consumption | Backend |
| active | expired | expires_at reached | Backend job |
| consumed | — | Terminal | — |
| released | — | Terminal | — |
| expired | — | Terminal | — |

One-time transitions only; duplicate provider events must not consume twice (DM-16). Stock movements appended: reservation_created, reservation_released, sale_confirmed, etc.

## 5. Product and Store Lifecycle

Product states: `draft`, `active`, `inactive`, `out_of_stock`, `suspended`, `archived`; moderation states: `pending`, `approved`, `rejected`, `suspended` (separate record).

- Draft → Active: seller publishes with valid purchasable variant and active store (per ASM-05 verification gate).
- Active → Inactive/Archived: seller/admin action; catalog stays understandable.
- Active → Suspended: moderation/admin action; existing OrderItems remain.
- Moderation states can block public purchase while commercial lifecycle says active.
- Store states: `draft`, `pending_verification`, `active`, `suspended`, `closed`.
  - Draft → Pending Verification: submission.
  - Pending Verification → Active (approved) or → draft/rejection resubmission.
  - Active → Suspended (admin) or → Closed (closed business).
  - Suspended → Active or Closed.
  - Closed → terminal; reopened only per policy (defined per approved OQ-09, Guidance §7.9).
- A suspended store cannot publish or sell new products; existing Orders intact.

## 6. Cart and Checkout Lifecycle

Cart: active → abandoned (timeout) or converted (checkout creates order). Cart is not an order; price non-authoritative.

CheckoutSession: `initiated → validating → validated → order_created → (failed | expired)`.
- validated → order_created only with successful reservation + payment initiation per policy (OQ-01).
- failed/expired release reservations, keep idempotency record for retry.
- Duplicate checkout returns original result via idempotency.

## 7. Shipment Fulfillment Lifecycle

Shipment states (progression example): `prepared` → `ready_for_pickup` → `picked_up` → `in_transit` → `out_for_delivery` → `delivered`; failure branch: `delivery_failed` → `returned_to_sender` or retry.

- Manual tracking acceptable for MVP.
- One shipment per order recommended; domain supports split later.
- Dispatch/delivery transitions update Order fulfillment status via authorized trusted operations, never independently flip Payment.

## 8. Return and Refund Lifecycle (Policy-Dependent)

ReturnRequest states (proposed order): `requested → under_review → (approved | rejected)`; approved: `item_in_transit → item_received → inspection_required → completed`; cancelled allowed.

- Exact sequence depends on OQ-09 (policy). Partial returns supported at item level.
- ReturnItem: requested_quantity ≤ eligible purchased; accepted_quantity ≤ requested; inspection_result and restock_decision recorded.
- Refund states: `requested → approved → processing → succeeded | failed | cancelled`.
- Refund capped by refundable amount; partial allowed; duplicate processing prevented; provider/backend confirms; refund is not order cancellation; administrative decisions audited.
- A refund may occur without physical return per policy; physical receipt does not imply refund success.

## 9. Review Lifecycle

Proposed: `pending_moderation → approved | rejected` (editing/resubmission DEFERRED unless approved). Eligibility: eligible delivered purchase, buyer owns order, product matches order item; rating 1–5; duplicate per approved uniqueness (per buyer/product, Guidance §7.11 P2-DEC-07). Moderation must not rewrite the purchase.

## 10. Store Verification Lifecycle

`draft → submitted → under_review → approved | rejected → (resubmission_required → submitted)`. Required documents are defined per approved OQ-10 (Guidance §7.10). Approved store may later be suspended. Verification status is a workflow record, not inferred from Store existence.

## 11. Notification and Device Lifecycle

Notification: created → read → (deleted/expired). DeviceRegistration: active → revoked; tokens rotate. Notification is a side effect, never the source of transaction truth.

## 12. Cross-Lifecycle Consistency Rules

1. Order transitions only via trusted operations with status events.
2. Payment confirmation consumes reservation; failure/expiry releases.
3. Shipment status does not change Payment; Payment success does not create Shipment.
4. Return receipt does not auto-complete refund; refund success does not erase ReturnRequest.
5. Every significant transition creates an auditable event.
6. Prohibited transitions rejected by backend, not UI.

## 13. Resolution Status

- OQ-09 resolved: return/refund sequencing and eligibility defined per Guidance §7.9 (buyer cancel of unpaid order; Admin-reviewed paid cancellation; 3-day return window; simulated refund states; idempotent stock restoration).
- OQ-10 resolved: verification document and approval criteria defined per Guidance §7.10 (simple academic submission fields; Admin approval; unverified Store cannot publish products or receive orders).
- OQ-01 resolved: provider is Midtrans Snap Sandbox behind `PaymentProvider` (Guidance §7.1); provider-specific timing and failure codes stay outside the core domain model.
- Review uniqueness resolved: per (buyer, product) per Guidance §7.11 (P2-DEC-07).

## 14. Validation

Each lifecycle maps to spec 02 sections and DM-07…22 invariants. State names are canonical internal; localized display labels live in UI/Phase 04.
# Business Rules Catalog — Phase 01

**Source:** `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md` §7  
**Status:** Analyzed and structured for Product Owner review

---

## 1. Scope and Guardrails

These are **product invariants** — mandatory business rules. The backend/database specification must translate each into enforceable constraints, policies, transactions, and server-side operations. No rule here is an implementation detail.

**Enforcement direction:** "Backend" means server-side validation in Edge Functions, database constraints/policies, or trusted SQL. Frontend validation is secondary only.

---

## 2. Rule Catalog

| ID | Business Rule | Enforcement Direction | Ref (§6) | Notes |
|---|---|---|---|---|
| BR-01 | A user may act as Buyer and Seller simultaneously. | Identity and role model. | FR-AUTH-03 | No duplicate accounts required |
| BR-02 | Only authorized users may manage a store. | Backend ownership and membership checks. | FR-AUTH-05 | Multi-store deferred (OQ-06: one store default) |
| BR-03 | A Seller may manage only products belonging to an authorized store. | Backend authorization. | §6.12 | Ownership/RLS + server validation |
| BR-04 | Only eligible published products from permitted stores may be purchased. | Server-side catalog and checkout validation. | FR-CAT-07, BR-16 | Revalidate at checkout |
| BR-05 | One active purchasable price must apply to each selected variant at checkout. | Server-side validation. | §6.3, §7.3 | Client totals ignored |
| BR-06 | Historical order prices must not change when current product prices change. | Order item price snapshots. | §6.8, §7.3 | Price history preserved |
| BR-07 | Stock must never become negative. | Atomic inventory operation and database constraint. | §6.12 | CHECK constraint + atomic UPDATE |
| BR-08 | Concurrent checkout attempts must not oversell inventory. | Transactional reservation or decrement policy. | §7.2 | Idempotency + locking |
| BR-09 | Checkout totals must be calculated or verified by the backend. | Trusted checkout operation. | §7.3 | Client totals ignored |
| BR-10 | Duplicate checkout requests must not create duplicate orders or payments. | Idempotency. | §6.6, §6.7 | Idempotency keys |
| BR-11 | Payment status must be confirmed through trusted provider/backend handling. | Verified webhook or provider status query. | §6.7 | Never client success screen |
| BR-12 | Order transitions must follow a defined state machine. | Backend validation and database enforcement. | §7.1 | Transition table below |
| BR-13 | Sellers cannot modify orders belonging to unrelated stores. | Ownership authorization. | §6.8 | Store-scoped access |
| BR-14 | Sellers cannot arbitrarily modify payment confirmation. | Trusted payment boundary. | §6.7 | Admin/Edge Function only |
| BR-15 | Reviews require an eligible completed purchase. | Server-side eligibility validation. | §6.10 | Delivered state required; uniqueness rule per OQ/Phase 02 |
| BR-16 | Unverified or suspended stores cannot publish or sell products unless explicitly permitted by policy. | Store status and publication rules. | §6.12, §8.2 | Draft-only for unverified |
| BR-17 | Holiday mode and store operating conditions must influence new order availability. | Checkout validation. | §8.2, §6.13 | Visible vs purchasable distinction |
| BR-18 | Delivery fees must be derived from an approved shipping option or policy. | Backend calculation. | §6.13, DEC-021 | Flat-rate MVP proposal |
| BR-19 | Return/refund decisions must preserve transaction history. | Separate state machines and audit records. | §6.9 | Refund independent of order state |
| BR-20 | Privileged administrative actions must be auditable. | Append-only administrative audit records. | §6.15 | Admin moderation, verification, refunds |
| BR-21 | A client must never grant itself privileged roles. | Trusted backend role assignment. | FR-AUTH-04 | Role writes server-only |
| BR-22 | Private user, order, and seller data must not be exposed to unrelated accounts. | Backend authorization and data access policies. | §4.2 | RLS on all private tables |

Rule text and enforcement direction are verbatim from master spec §7 (table above mirrors the spec's two columns); only the Ref/Notes columns are analysis additions.

---

## 3. Order State Transition Guidance (Spec §7.1)

| Current State | Allowed Next State | Actor / Condition |
|---|---|---|
| pending_payment | processing | Verified successful payment |
| pending_payment | cancelled | Permitted cancellation or payment expiration |
| processing | ready_to_ship | Authorized seller completes preparation |
| processing | cancelled | Only under approved cancellation policy |
| ready_to_ship | shipped | Authorized seller records dispatch |
| shipped | delivered | Verified delivery or approved confirmation |
| delivered | — | Terminal fulfillment state |
| cancelled | — | Terminal fulfillment state |

**Additional rules:**
- Payment status and order status are separate.
- Return/refund processing is a separate workflow.
- Every transition records actor, time, and relevant reason.
- Invalid transitions rejected server-side.

**Open:** Payment expiration, inventory reservation, and final cancellation policy belong to backend spec (OQ-09).

---

## 4. Inventory Integrity Guidance (Spec §7.2)

1. Validate requested variant IDs and quantities.
2. Lock or atomically update inventory rows.
3. Confirm sufficient stock available.
4. Reserve/decrement per approved payment policy.
5. Create transaction records consistently.
6. Release reserved stock after eligible failed/expired payment.
7. Confirm final stock effect after successful payment.
8. Record stock adjustments for traceability.

**Rule:** No separate unprotected client requests for inventory changes. The exact transaction/reservation strategy is deferred to Phase 03 (`03_DATABASE_BACKEND.md`), which is currently an empty specification file (GAP-01).

---

## 5. Price Integrity Guidance (Spec §7.3)

- Monetary values stored in integer IDR units.
- Line totals calculated on server.
- Prices revalidated at checkout.
- Price snapshots preserved in order items.
- Shipping/discount calculations separate from product prices.
- Inconsistent or tampered client totals rejected.
- Rounding rules defined before percentage-based discounts.

---

## 6. Non-Transaction Operational Rules

These are product requirements implied by the spec and must also be tracked as rules:

### 6.1 Moderation and Trust
- Products/orders from unverified or suspended stores are ineligible for purchase (BR-04/BR-16).
- Review abuse must be reportable and moderatable (§6.10).
- Admin actions record reason (§4.4.B/C, §6.15).

### 6.2 Localization and Money
- Indonesian primary; English optional (§2.3, §9.8).
- All monetary math in integer IDR (§2.3, §7.3, §9.8).
- Locale-aware date/number/address formatting (§2.3, §9.8).

### 6.3 Data Privacy
- Private data access scoped to owner or authorized store/admin (BR-22).
- Privileged credentials never in Flutter (§9.4).

---

## 7. Rules with Open Dependencies

| Rule Block | Open Dependency | Impact |
|---|---|---|
| BR-10, BR-11, BR-12, BR-19 + §7.1–7.2 | OQ-09 (cancellation/refund policy) | Expiry timing, refund rules, stock restoration |
| BR-18 + §6.13 | OQ-02 (shipping model), OQ-08 (pickup) | Fee model, pickup eligibility |
| BR-11 + §6.7 | OQ-01 (payment provider) | Webhook format, statuses, idempotency scheme |
| BR-02, BR-16 + §6.11 | OQ-06 (store ownership), OQ-10 (verification) | Owner/membership model, verification fields |
| BR-12 + §7.1 | OQ-09 (delivery confirmation policy) | Who/what proves `delivered` |
| BR-15 | Unique review policy (spec defers to Phase 02) | One review per buyer-product vs variants |

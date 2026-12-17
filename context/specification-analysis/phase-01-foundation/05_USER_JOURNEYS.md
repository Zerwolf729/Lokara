# User Journeys — Phase 01

**Source:** `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md` §2.1, §3.2, §4, §6  
**Status:** Analyzed and structured for Product Owner review

---

## 1. Journey Quality Model

Each journey documents: happy path, alternative paths, error/failure paths, authorization boundaries, and state-dependent behavior. Evidence labels explain what is a Lokara product decision versus a reference-app observation.

---

## 2. J-01 — Guest Browsing

**Goal:** Evaluate marketplace relevance before registering.

1. Open application.
2. Public catalog home loads active published products from active/suspended-respecting stores.
3. Search/filter or browse category.
4. Open product detail: variants, price, stock, store info, availability.
5. Attempt to add to cart or checkout.
6. Application requests authentication (role boundary).

**Alternatives & failures:**
- No active products → empty state with retry.
- Network failure → error state, safe cached public data (no txn offline claim).
- Product unavailable/unpublished → not shown.

**Boundary:** No order creation, no persistent cart mutation, no private data access (FR-AUTH-06, §4.1).

---

## 3. J-02 — Buyer Discovery to Order (Core Purchase Journey)

1. Sign in (or register).
2. Browse Home/Discover or search.
3. Filter/sort results.
4. Open product detail; select valid variant and quantity.
5. Add to cart (single-store constraint enforced).
6. Open cart: review items, quantity, price, availability.
7. Start checkout.
8. Select/verify delivery address.
9. Select eligible shipping or pickup option (per store policy).
10. Server revalidates: variant, stock, price, store status, address, delivery option.
11. Server computes final total (client totals ignored).
12. Server creates order + inventory reservation (atomic).
13. Payment initiation via approved provider (OQ-01 pending).
14. Return payment presentation result (VA/QR/redirect).
15. Buyer completes payment.
16. Webhook verified server-side; payment status recorded; order advances.

**Alternatives & failures:**
- Variant unavailable at revalidation → reject with reason; item flagged in cart.
- Insufficient stock → reject; suggest lower quantity.
- Store closed/holiday → reject or restrict.
- Duplicate request (idempotency key) → no second order.
- Payment expired/failed → order cancelled per policy; reserved stock released.
- Client displays success screen without backend confirmation → UI warns "awaiting confirmation".

**Boundary:** Order, address, cart, payment data restricted to owning buyer (BR-22).

---

## 4. J-03 — Buyer Order Tracking

1. Buyer opens Orders.
2. Sees own orders with 5-state timeline.
3. Opens detail: items, purchased price snapshot, fulfillment state, courier/tracking when shipped.
4. On delivery, eligible to submit a verified-purchase review.

**Alternatives & failures:**
- Order in `pending_payment` beyond policy window → auto-cancel policy (OQ-09 pending).
- Notifications reflect state changes but are never authoritative (§6.14).

---

## 5. J-04 — Buyer Review Submission

1. Buyer has delivered order containing product.
2. Opens review form from order detail or product detail.
3. Selects rating, writes content.
4. Server validates eligibility (delivered purchase by same buyer, one per buyer-product).
5. Review stored and linked to product + purchase record.

**Failures:** Non-eligible product → blocked server-side; duplicate review → rejected; abuse report → moderation queue.

---

## 6. J-05 — Seller Onboarding & Verification

1. Authenticated user opens seller registration.
2. Submits store info, location, contacts, required verification documents.
3. Store state: `draft_store → pending_verification`.
4. Seller can create draft products while pending.
5. Admin reviews (J-09) and approves/rejects.
6. Approved → `active`: publish and sell unlocked.
7. Rejected → reason recorded; seller can amend.

**Failures:**
- Unverified store attempts to publish → rejected (BR-16).
- Suspended store → publication blocked; existing listed items hidden.

**Open dependency:** Minimum verification fields and approval criteria = OQ-10 (OPEN).

---

## 7. J-06 — Seller Product & Inventory Lifecycle

1. Verified seller opens Products.
2. Creates product: name, description, category, images (Storage), variants, prices, stock.
3. Saves as draft or publishes (if store active).
4. Edits price/stock; system preserves order-item historical prices (BR-06).
5. Deactivates product → not purchasable.

**Failures:**
- Image upload exceeds size/MIME rules → rejected.
- Price set to zero or invalid → validation error.
- Concurrent seller edits → last-write-wins per backend decision (Phase 03 detail; no requirement invented here).

---

## 8. J-07 — Seller Order Fulfillment

1. Seller opens store orders.
2. Filters: awaiting processing / awaiting shipment / completed.
3. Opens order detail; reviews items and address.
4. Moves `processing → ready_to_ship`.
5. Enters courier + tracking number; moves `ready_to_ship → shipped`.
6. Order delivered → `delivered` (verified delivery/confirmation).

**Failures:** Invalid transition rejected server-side (BR-12); seller cannot touch other stores' orders (BR-13).

---

## 9. J-08 — Buyer Cancellation / Return Request

1. Buyer opens order detail.
2. If permitted by policy and state, requests cancellation or return/refund.
3. Reason + evidence recorded.
4. Seller reviews eligible request (J-08b) or Admin handles disputes (J-10).
5. Refund tracked separately from order fulfillment state.
6. Stock restoration applied per approved policy.

**Failures:** Request on ineligible state → rejected; policy undefined → blocked until OQ-09 resolved.

---

## 10. J-09 — Admin Seller Verification

1. Admin opens verification queue.
2. Reviews submissions (business info, verification docs).
3. Approves → store active; or rejects with recorded reason.
4. Action written to audit trail (BR-20).

**Boundary:** Only authenticated admin role; enforced backend, not UI hiding (§6.15).

---

## 11. J-10 — Admin Moderation & Dispute Resolution

1. Admin reviews reported products/stores or dispute queue.
2. Inspects evidence.
3. Actions: suspend/reactivate store, remove/suspend product, resolve dispute/refund.
4. Records moderation reason and audit row.

**Failures:** Unauthorized role → denied backend.

---

## 12. Cross-Journey Invariants

- All totals and authorization decisions occur backend-side.
- Payment confirmation requires verified webhook/provider status, never a client screen.
- Notifications reflect state; they never set state.
- Inventory never negative; concurrent purchases do not oversell.
- Every privileged action append-only audited.
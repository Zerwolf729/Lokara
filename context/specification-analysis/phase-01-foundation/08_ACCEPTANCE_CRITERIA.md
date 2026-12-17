# Acceptance Criteria — Phase 01

**Source:** `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md` §3.2, §12  
**Status:** Analyzed and structured for Product Owner review

---

## 1. Criteria Format Standards

Per spec §12, each requirement must have: unique ID, actor, goal, preconditions, expected behavior, validation, success/failure outcomes, authorization, acceptance criteria, dependencies, and open decisions.

This document provides the **testable acceptance criteria** (AC) at the Phase 01 product level. Detail-level technical contracts belong to Phase 05.

---

## 2. Release Success Criteria (Spec §3.2)

The first usable release must demonstrate:

| AC-ID | Acceptance Criterion | Verifiable By |
|---|---|---|
| AC-01 | A buyer can discover an active product and view its details. | E2E/integration test: product visible in active store renders detail page with name, price, variants. |
| AC-02 | A buyer can select a valid variant and quantity. | UI/integration test: valid variant selection produces a usable add-to-cart action. |
| AC-03 | A buyer can add products to a cart and complete a supported checkout. | Integration test: add → cart → checkout flow returns a valid payment presentation. |
| AC-04 | System prevents invalid stock and price conditions from producing an incorrect order. | Server test: oversell request rejected; stale price rejected/updated. |
| AC-05 | A seller can create and manage a store after onboarding. | Integration test: verified seller creates store, manages profile. |
| AC-06 | Authorized seller can create, edit, publish, deactivate, and manage products. | Integration test: full CRUD with publication state enforcement. |
| AC-07 | A seller can process orders using valid state transitions. | Server test: valid transitions accepted; invalid rejected. |
| AC-08 | Buyers can view their own orders and order status. | Test: buyer sees only own orders; timeline accurate. |
| AC-09 | Administrators can verify sellers and perform authorized moderation. | Test: admin approves/rejects store; non-admin denied. |
| AC-10 | Sensitive operations are protected by backend authorization. | Security test: direct API attempts for unauthorized actions fail. |
| AC-11 | Critical user journeys have repeatable automated tests. | Test suite exists and passes. |

---

## 3. Detailed Requirement Acceptance Criteria

### 3.1 Authentication & Identity

| AC-ID | Requirement | Criterion |
|---|---|---|
| AC-AUTH-01 | Valid credentials produce an authenticated session. | Session tokens issued; authenticated state accessible. |
| AC-AUTH-02 | Invalid credentials produce an actionable error. | Error message indicates failed login without exposing sensitive info. |
| AC-AUTH-03 | Expired/rejected access is handled explicitly. | Client receives session-invalid signal and routes to login. |
| AC-AUTH-04 | Role assignment is backend-only. | Client attempts to set own role fail or are ignored. |
| AC-AUTH-05 | Guest can browse public catalog. | Unauthenticated session lists active products. |
| AC-AUTH-06 | Guest is blocked from transactional actions. | Checkout/cart-add from guest triggers auth prompt; server denies. |

### 3.2 Catalog & Search

| AC-ID | Criterion |
|---|---|
| AC-CAT-01 | Paginated results load incrementally without loading entire catalog. |
| AC-CAT-02 | Published products render with price/availability/variant data. |
| AC-CAT-03 | Unpublished/suspended products never appear in buyer results. |
| AC-CAT-04 | Search/filter/sort returns stable, deterministic ordering. |

### 3.3 Cart & Checkout

| AC-ID | Criterion |
|---|---|
| AC-CART-01 | Add/update/remove operations update cart and persist per authenticated buyer. |
| AC-CART-02 | Unavailable or changed items are flagged before checkout. |
| AC-CART-03 | Cart only supports one seller/store per checkout (MVP). |
| AC-CHK-01 | Valid checkout request proceeds to the approved order/payment flow. |
| AC-CHK-02 | Unavailable variant cannot be purchased. |
| AC-CHK-03 | Insufficient stock cannot produce a successful order. |
| AC-CHK-04 | A stale price cannot silently become the final purchase price. |
| AC-CHK-05 | A modified client total is ignored or rejected. |
| AC-CHK-06 | Repeated identical requests do not create duplicate transactions. |
| AC-CHK-07 | No unauthorized user can create an order on behalf of another buyer. |

### 3.4 Payment

| AC-ID | Criterion |
|---|---|
| AC-PAY-01 | Payment credentials/secret keys are not present in Flutter code. |
| AC-PAY-02 | Payment status is stored separately from order status. |
| AC-PAY-03 | Webhook notifications are verified before state advancement. |
| AC-PAY-04 | Duplicate webhook events are handled idempotently. |
| AC-PAY-05 | Client success screen is not treated as authoritative payment confirmation. |

### 3.5 Orders & Fulfillment

| AC-ID | Criterion |
|---|---|
| AC-ORD-01 | Buyer sees only own orders; seller sees only authorized store orders. |
| AC-ORD-02 | Invalid state transitions are rejected server-side. |
| AC-ORD-03 | Order detail preserves purchase-time price snapshot. |
| AC-ORD-04 | Seller cannot modify others' orders or override payment status. |

### 3.6 Reviews

| AC-ID | Criterion |
|---|---|
| AC-REV-01 | Only a buyer with a delivered order can submit a review. |
| AC-REV-02 | Duplicate reviews per buyer-product are rejected (final rule Phase 02). |

### 3.7 Seller & Admin Boundaries

| AC-ID | Criterion |
|---|---|
| AC-SEL-01 | Unauthorized user cannot access a store they do not own. |
| AC-SEL-02 | Unverified/suspended store cannot publish or sell. |
| AC-ADM-01 | Only an assigned admin role can access admin actions. |
| AC-ADM-02 | Every moderation action creates an immutable audit record. |

---

## 4. Unresolved Criteria (Dependent on Open Decisions)

The following acceptance criteria cannot be finalized until the owning decisions are resolved:

| Criteria Area | Dependent On | Impact |
|---|---|---|
| Payment confirmation / provider granularity (AC-PAY-*) | OQ-01 | Webhook format, expiration semantics |
| Shipping fees/pickup (AC-CHK-*, AC-SEL-02) | OQ-02, OQ-08 | Fee calculation, pickup eligibility |
| Cancellation and refund (AC-ORD-*, AC-ADM-*) | OQ-09 | Timing, eligibility, stock restoration |
| Seller verification details (AC-ADM-01) | OQ-10 | Minimum info required to approve |

# Feature Catalog — Phase 01

**Source:** `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md` §5, §6  
**Status:** Analyzed and structured for Product Owner review

---

## 1. Catalog Format

Each feature entry documents: ID, name, primary actor, user goal, preconditions, main workflow, failure scenarios, business rules, dependencies, priority (P0–P3), acceptance criteria, open questions.

Priority scale: **P0** Critical (security/data integrity/core journey) · **P1** MVP · **P2** Post-MVP · **P3** Optional.

Decision vocabulary for reference-app features: ADOPT / ADAPT / EXCLUDE / DEFER / INVESTIGATE.

---

## 2. Authentication & Account

### F-AUTH-01 — Registration and Login
- **Actor:** Guest → Buyer/Seller
- **Goal:** Create account or sign in to access personalized capabilities.
- **Preconditions:** Valid email/phone; network.
- **Main flow:** Enter credentials → Supabase Auth validates → session established → role context resolved → routed to role home.
- **Failures:** Invalid credentials; duplicate email; session expiry; network failure.
- **Rules:** FR-AUTH-01, FR-AUTH-02.
- **Depends on:** Supabase Auth.
- **Priority:** P0.
- **AC:** Valid credentials produce an authenticated session; invalid input produces an actionable error; sessions expire safely.

### F-AUTH-02 — Role-Aware Access & Navigation
- **Actor:** Buyer, Seller, Admin
- **Goal:** See only screens and actions their role permits.
- **Preconditions:** Authenticated with resolved role.
- **Main flow:** Backend resolves roles → client renders role shell → unknown routes redirect to role home.
- **Failures:** Role claim stale; multi-role user.
- **Rules:** FR-AUTH-03, FR-AUTH-04, BR-21.
- **Priority:** P0 (authorization), P1 (navigation UX).
- **AC:** A user with only Buyer role cannot reach Seller screens or Seller API; role assignment is backend-only.

### F-AUTH-03 — Guest Public Browsing
- **Actor:** Guest
- **Goal:** Explore catalog before registering.
- **Rules:** FR-AUTH-06.
- **Priority:** P1.
- **AC:** Guest can list and view active products; attempting checkout prompts authentication.

### F-AUTH-04 — Seller Onboarding & Verification Status
- **Actor:** Seller
- **Goal:** Submit store info, get verified, unlock seller capabilities.
- **Rule:** FR-AUTH-05, BR-02, BR-16.
- **Depends on:** OQ-10 (verification requirements — APPROVED (Guidance §7 delegated)).
- **Priority:** P0.
- **AC:** Unverified store can create drafts but cannot publish or sell; verification state transitions are backend-enforced.

---

## 3. Buyer Marketplace

### F-CAT-01 — Home & Product Discovery
- **Actor:** Buyer, Guest
- **Goal:** Find local products and stores.
- **Rules:** FR-CAT-01.
- **Priority:** P0.
- **Evidence:** Shopee `home.ui.home.HomeActivity` (OBSERVED); Tokopedia SplashActivity + ByteDance shell (OBSERVED runtime E-RUN-004 shows 4-tab Home/Feed/Transaction/Account).
- **Decision:** ADAPT — Lokara buyer shell 4 tabs (Home, Discover, Orders, Account).

### F-CAT-02 — Search, Filter, Sort
- **Actor:** Buyer, Guest
- **Goal:** Narrow results by keyword and filters.
- **Rules:** FR-CAT-02, FR-CAT-03.
- **Priority:** P1.
- **Evidence:** Shopee `/api/v4/search/search_page_common`; Tokopedia 434 `ecommerce.arch` search classes (VERIFIED static). Pagination style per-endpoint NOT_TESTED.
- **Decision:** ADAPT.

### F-CAT-03 — Category Browsing
- **Actor:** Buyer, Guest
- **Rules:** FR-CAT-01.
- **Depends on:** OQ-05 (two-level taxonomy — APPROVED (Guidance §7 delegated)).
- **Priority:** P1.

### F-CAT-04 — Product Detail & Variants
- **Actor:** Buyer, Guest
- **Goal:** Inspect product, choose a valid variant and quantity.
- **Rules:** FR-CAT-04, FR-CAT-05, FR-CAT-06, FR-CAT-07.
- **Priority:** P0.
- **Evidence:** Shopee 75 `pdp` classes; Tokopedia 870 PDP classes (VERIFIED static).
- **AC:** Variant selection displays its price/stock; unavailable variant not selectable/purchasable.

---

## 4. Cart & Checkout

### F-CART-01 — Shopping Cart
- **Actor:** Buyer
- **Rules:** FR §6.5, BR-06 (single-store cart MVP).
- **Priority:** P0.
- **Evidence:** Shopee `/api/v4/cart/add_to_cart`, `get_item_count`.
- **AC:** Add/update/remove items; unavailable or changed items flagged; cart is per-user.

### F-WISH-01 — Wishlist / Favorites
- **Actor:** Buyer
- **Rules:** §6.4.
- **Priority:** P2 (MVP scope lists wishlist; treat as P1 within listed MVP, see feature priority matrix §4).
- **Evidence:** Tokopedia `WishListFragment` + 31 hits (VERIFIED static); Shopee wishlist UNKNOWN.
- **Decision:** ADAPT.

### F-CHK-01 — Checkout & Server Validation
- **Actor:** Buyer
- **Goal:** Convert cart into a validated order and payment intent.
- **Rules:** FR-CHECKOUT-01 example, BR-04, BR-05, BR-08, BR-09, BR-10, BR-17, BR-18.
- **Priority:** P0.
- **Evidence:** Shopee `ValidateCheckout*` (OBSERVED static).
- **AC:** Client totals ignored; unavailable variant/insufficient stock rejected; duplicate requests do not duplicate orders.

### F-PAY-01 — Payment Initiation & Confirmation
- **Actor:** Buyer (initiation), System (confirmation)
- **Rules:** §6.7, BR-11, BR-14.
- **Depends on:** OQ-01 (provider — APPROVED (Guidance §7 delegated)). Design must be provider-agnostic behind an interface.
- **Priority:** P0 (architecture), provider-specific work blocked.
- **AC:** Secrets never in client; webhooks verified and idempotent; client success screen is not authoritative.

---

## 5. Orders & Fulfillment

### F-ORD-01 — Buyer Order History & Detail
- **Actor:** Buyer
- **Rules:** §6.8, BR-06 (price snapshot).
- **Priority:** P0.
- **Evidence:** Shopee 5-state buyer classes (`buyer.unpaid/toship/toreceive/cancelled`); Tokopedia `buyerorder.detail.revamp.*` (VERIFIED static).
- **Decision:** ADAPT (Lokara uses explicit 5-state fulfillment machine).

### F-ORD-02 — Seller Order Fulfillment
- **Actor:** Seller
- **Goal:** Process accepted orders through `processing → ready_to_ship → shipped → delivered`.
- **Rules:** §6.8, §7.1, BR-12, BR-13.
- **Priority:** P0.
- **Evidence:** Shopee `customer.order.CustomerOrdersActivity_`; TikTok Seller `fulfillment.data.Package`/`LogisticDetail` (VERIFIED static).
- **AC:** Invalid transitions rejected server-side; seller cannot modify unrelated store orders.

### F-ORD-03 — Cancellation
- **Actor:** Buyer / Seller / System
- **Rules:** §6.9, §7.1, BR-19 (stock restoration).
- **Depends on:** OQ-09 (policy — APPROVED (Guidance §7 delegated)).
- **Priority:** P1 (foundation), policy blocked.

### F-ORD-04 — Returns & Refunds
- **Actor:** Buyer / Seller / Admin
- **Rules:** §6.9, BR-19.
- **Depends on:** OQ-09 (policy — APPROVED (Guidance §7 delegated)).
- **Priority:** P2 (foundation is MVP "basic"; final policy APPROVED (Guidance §7 delegated)).
- **Evidence:** TikTok Seller `reverse.*` 155 classes (VERIFIED static); runtime policy NOT_TESTED.

---

## 6. Reviews

### F-REV-01 — Verified-Purchase Reviews
- **Actor:** Buyer (eligible), Admin (moderation)
- **Rules:** §6.10, BR-15.
- **Priority:** P1.
- **Evidence:** Shopee 726 / Tokopedia 1,056 review classes.
- **Decision:** ADAPT.
- **AC:** Only delivered-order buyers can review; one review per buyer-product (final rule in Phase 02).

---

## 7. Seller Center

### F-SEL-01 — Store Profile Management
- **Actor:** Seller
- **Rules:** §6.11, BR-02.
- **Priority:** P0.
- **AC:** Only authorized owner edits store; status explicit and enforceable.

### F-SEL-02 — Business Hours & Holiday Mode
- **Actor:** Seller
- **Rules:** §6.11, §8.2, BR-17.
- **Priority:** P1.
- **Evidence:** TikTok Seller `setting.*` incl. `holidaymode.HolidayModeActivity` (OBSERVED static).
- **Decision:** ADAPT.

### F-SEL-03 — Product & Variant CRUD
- **Actor:** Seller
- **Rules:** §6.12, BR-03, BR-04.
- **Priority:** P0.
- **Evidence:** Shopee `ui.product.add.*`; TikTok Seller `product.data.Product/SKU/Price` (VERIFIED static class structure; field names remain R8-obfuscated per E-CLS-001).
- **Decision:** ADAPT.

### F-SEL-04 — Product Images via Storage
- **Actor:** Seller
- **Rules:** §6.12, §9.4 (upload validation), §6.2 (media ownership/lifecycle).
- **Priority:** P0 (listed MVP).
- **Evidence:** Product images via Supabase Storage (PD-S02 ADAPT).
- **AC:** Uploads validated (MIME/size); ownership enforced.

### F-SEL-05 — Inventory & Stock Management
- **Actor:** Seller
- **Rules:** §6.12, §7.2, BR-07, BR-08.
- **Priority:** P0.
- **Evidence:** Shopee Seller `inventory|stock` 38 classes; TikTok `PriceStocksData` (VERIFIED static).
- **Decision:** ADOPT (atomic decrement on order).
- **AC:** Negative stock impossible; concurrent checkout does not oversell.

### F-SEL-06 — Seller Dashboard Summary
- **Actor:** Seller
- **Rules:** §4.3E.
- **Priority:** P1.
- **Evidence:** `analytics` classes present but advanced analytics DEFER (PD-S09).
- **AC:** Basic counts only (products, orders by stage, basic sales summary).

---

## 8. Admin

### F-ADM-01 — Seller Verification Review
- **Actor:** Admin
- **Rules:** §6.15, BR-20.
- **Depends on:** OQ-10.
- **Priority:** P0.
- **Decision:** ADAPT — independently built (no admin reference exists).

### F-ADM-02 — Product & Store Moderation
- **Actor:** Admin
- **Rules:** §6.15, BR-20.
- **Priority:** P1.

### F-ADM-03 — Dispute & Refund Handling
- **Actor:** Admin
- **Rules:** §6.9, BR-19, BR-20.
- **Depends on:** OQ-09.
- **Priority:** P2 (foundation MVP, full policy pending).

### F-ADM-04 — Audit Trail
- **Actor:** Admin (writes via system)
- **Rules:** BR-20.
- **Priority:** P0.
- **AC:** Privileged actions append immutable audit rows.

---

## 9. Platform Foundation

### F-PLT-01 — Notifications
- **Actor:** Buyer, Seller
- **Rules:** §6.14, OQ-04.
- **Priority:** P1.
- **AC:** In-app records + push; notifications never authoritative for transaction status.

### F-PLT-02 — Location-Aware Discovery
- **Actor:** Buyer, Guest
- **Rules:** §8.1, §8.4.
- **Priority:** P1.
- **AC:** Manual city selection; no hardcoded city lists in widgets.

### F-PLT-03 — Shipping/Delivery/Pickup Configuration
- **Actor:** Seller (configures), Buyer (selects)
- **Rules:** §6.13, §8.3, BR-18, OQ-02, OQ-08.
- **Priority:** P0 (foundation), policy APPROVED (Guidance §7).
- **Evidence (DEC-021):** Seller-defined flat-rate + manual tracking, upgrade path to aggregator.

---

## 10. Spec §10.2 Feature Boundary Map

Master spec §10.2 names 25 logical feature boundaries. Mapped to this catalog (a boundary is a module, not necessarily a separately catalogued feature — spec: "This is a logical feature map, not a requirement to create every folder before implementation"):

| §10.2 Boundary | Catalog Feature(s) | Notes |
|---|---|---|
| `auth` | F-AUTH-01, F-AUTH-02, F-AUTH-03 | Registration, session, guest browsing |
| `home` | F-CAT-01 | Discovery entry |
| `discovery` | F-CAT-01 | Overlaps `home`; single catalog entry |
| `search` | F-CAT-02 | Search/filter/sort |
| `catalog` | F-CAT-01, F-CAT-03 | Browse + category |
| `product` | F-CAT-04 | Detail and variants |
| `wishlist` | F-WISH-01 | Favorites |
| `cart` | F-CART-01 | Shopping cart |
| `checkout` | F-CHK-01 | Checkout validation |
| `payment` | F-PAY-01 | Payment initiation/confirmation |
| `orders` | F-ORD-01, F-ORD-03, F-ORD-04 | Buyer order views, cancellation, returns |
| `reviews` | F-REV-01 | Verified-purchase reviews |
| `notifications` | F-PLT-01 | In-app + push |
| `buyer_profile` | F-AUTH-01 (profile management) | No separate catalog entry; profile capability listed under Buyer role (§4.2) and MVP §5.1.A |
| `addresses` | F-CHK-01 (delivery address management) | MVP §5.1.C lists delivery address management |
| `seller_onboarding` | F-AUTH-04 | Onboarding + verification status |
| `seller_store` | F-SEL-01, F-SEL-02 | Store profile, hours/holiday |
| `seller_products` | F-SEL-03, F-SEL-04 | Product/variant CRUD, images |
| `seller_inventory` | F-SEL-05 | Stock management |
| `seller_orders` | F-ORD-02 | Seller order list/detail |
| `seller_fulfillment` | F-ORD-02 | Fulfillment states |
| `admin_sellers` | F-ADM-01 | Verification review |
| `admin_moderation` | F-ADM-02 | Product/store moderation |
| `admin_orders` | F-ADM-03 | Dispute/refund handling |
| `admin_audit` | F-ADM-04 | Audit trail |

Two boundaries (`buyer_profile`, `addresses`) are capabilities rather than separately catalogued features; both are traced to MVP bullets in §5.1.A/§5.1.C and to F-AUTH-01/F-CHK-01. This is recorded as a deliberate grouping, not an omission.

---

## 11. Spec §10.3 Recommended Implementation Order

Master spec §10.3 defines an 11-step vertical-slice order. Recorded verbatim with the catalog features each slice covers:

| Step | Slice | Catalog Features |
|---|---|---|
| 1 | Authentication and role bootstrap | F-AUTH-01, F-AUTH-02, F-AUTH-03, F-AUTH-04 |
| 2 | Public catalog and product detail | F-CAT-01, F-CAT-02, F-CAT-03, F-CAT-04 |
| 3 | Seller onboarding and store ownership | F-AUTH-04, F-SEL-01 |
| 4 | Seller product and variant management | F-SEL-03, F-SEL-04, F-SEL-05 |
| 5 | Cart and server-side checkout validation | F-CART-01, F-WISH-01, F-CHK-01 |
| 6 | Payment integration and webhook processing | F-PAY-01 |
| 7 | Order lifecycle and seller fulfillment | F-ORD-02 |
| 8 | Buyer order history and tracking | F-ORD-01, F-ORD-03 |
| 9 | Reviews and favorites | F-REV-01, F-WISH-01 |
| 10 | Admin verification, moderation, and audit | F-ADM-01, F-ADM-02, F-ADM-04 |
| 11 | Notifications and operational improvements | F-PLT-01, F-PLT-02, F-PLT-03, F-ADM-03 |

Each slice must include requirement mapping, domain behavior, backend contract, UI states, authorization, error handling, automated tests, and verification evidence (spec §10.3). The order is a recommendation; it is not a Phase 01 authorization to begin implementation.

---

## 12. Feature Count Summary

| Group | Count |
|---|---|
| Auth & Account | 4 |
| Buyer Marketplace | 4 |
| Cart/Checkout/Payment | 4 |
| Orders & Fulfillment | 4 |
| Reviews | 1 |
| Seller Center | 6 |
| Admin | 4 |
| Platform Foundation | 3 |
| **Total catalogued** | **30** |

Every catalogued feature traces to a requirement block in `01_FOUNDATION_REQUIREMENTS.md`. Nothing catalogued originates from competitor features alone; competitor findings set evidence and ADOPT/ADAPT decisions only.

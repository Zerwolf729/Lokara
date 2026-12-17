# Phase 01 — Requirements Analysis

**Source:** `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md`  
**Analysis Date:** 2026-12-17  
**Status:** Analyzed and structured for Product Owner review

---

## 1. Product Identity

Lokara is a local-first, multi-vendor marketplace application targeting Balikpapan and East Kalimantan, Indonesia, with a product foundation extensible to broader Indonesian operations.

- **Primary value proposition:** Connect local independent sellers with local buyers without requiring a full Shopee/Tokopedia clone.
- **Platform:** Flutter (cross-platform mobile + web). Admin is a responsive web-first (PWA) surface.
- **Primary language:** Indonesian. Secondary: English. Currency: IDR (integer rupiah arithmetic only).
- **Target user segments:** Buyers, Sellers (store owners), Administrators, and Unauthenticated Visitors (Guest).

---

## 2. Functional Requirement Inventory

All functional requirements are identified from `01_FOUNDATION_REQUIREMENTS.md` §6. The complete set with IDs:

### 2.1 Authentication and Identity (§6.1)

| ID | Requirement | Priority | Evidence Basis |
|---|---|---|---|
| FR-AUTH-01 | Users can register and authenticate through supported methods. | P0 | APPROVED — Guidance §7 (delegated) (Supabase Auth) |
| FR-AUTH-02 | Authenticated sessions maintained securely. | P0 | APPROVED — Guidance §7 (delegated) |
| FR-AUTH-03 | A user may hold Buyer and Seller capabilities simultaneously. | P1 | APPROVED — Guidance §7 (delegated) (single-account multi-role) |
| FR-AUTH-04 | Privileged role assignment is controlled by trusted backend operations. | P0 | APPROVED — Guidance §7 (delegated) |
| FR-AUTH-05 | Seller access depends on store onboarding and verification state. | P0 | APPROVED — Guidance §7 (delegated) |
| FR-AUTH-06 | Unauthenticated users may access permitted public marketplace content. | P1 | APPROVED — Guidance §7 (delegated) |

**Guest boundary:** Guests can browse products, stores, and search/filter public content. They cannot create orders, manage personal carts, submit reviews, or access private data.

### 2.2 Product Discovery and Catalog (§6.2)

| ID | Requirement | Priority |
|---|---|---|
| FR-CAT-01 | Buyers can browse published products. | P0 |
| FR-CAT-02 | Buyers can search products. | P1 |
| FR-CAT-03 | Buyers can filter and sort product results. | P1 |
| FR-CAT-04 | Buyers can view product details and available variants. | P0 |
| FR-CAT-05 | Product information includes price and availability. | P0 |
| FR-CAT-06 | Product information identifies its associated store. | P1 |
| FR-CAT-07 | Unpublished, suspended, or unavailable products are not purchasable. | P0 |
| FR-CAT-08 | Product results support pagination or incremental loading. | P1 |

**Research evidence:** Shopee Buyer PDP (75 `pdp` classes, VERIFIED static); Tokopedia Buyer PDP (870 classes, VERIFIED static). Locara does not copy these implementations; the requirement is the business capability.

### 2.3 Product Details and Variants (§6.3)

Unnumbered requirement block. The variant model is a core design: a product may have zero or more purchasable variants. Each variant holds a distinct price and stock quantity. The selected variant is revalidated server-side at checkout.

### 2.4 Wishlist and Favorites (§6.4)

- Authenticated buyers can add/remove products to/from favorites.
- Favorite products belong to the requesting user.
- Removing a favorite does not modify the actual product.
- **Research basis:** Tokopedia Buyer `WishListFragment` + 31 wishlist keyword hits (VERIFIED static). Shopee Buyer wishlist naming: UNKNOWN (0 keyword matches in DEX scan — not proof of absence, likely different naming).

### 2.5 Shopping Cart (§6.5)

- Buyers add valid variants to cart; update quantity; remove items.
- Cart displays product, variant, quantity, and price.
- Unavailable/changed items identified before checkout.
- **MVP constraint:** Single-store cart only. Multi-store checkout deferred.
- **Research basis:** Shopee `/api/v4/cart/add_to_cart` (OBSERVED static endpoint string).

### 2.6 Checkout (§6.6)

Critical transaction boundary. 13-step server-side validation workflow:

1. Load current cart.
2. Validate product and variant availability.
3. Validate quantities.
4. Validate current prices.
5. Validate seller/store status.
6. Validate store operating conditions.
7. Validate delivery address.
8. Calculate shipping/pickup charges.
9. Calculate final transaction amount on server.
10. Establish transaction and inventory reservation.
11. Initiate payment via configured provider.
12. Return safe payment presentation result.
13. Process payment confirmation via trusted backend.

- Checkout must not trust client-submitted totals.
- Duplicate checkout requests must not create duplicate transactions.
- **Research basis:** Shopee `ValidateCheckoutRequest/Response` (OBSERVED static model names).

### 2.7 Payment (§6.7)

- Payment uses an approved Indonesian payment provider (APPROVED — Guidance §7 (delegated) — see OQ-01).
- Payment credentials and secret keys never embedded in Flutter.
- Payment status stored separately from order status.
- Webhook notifications verified; duplicate webhooks handled idempotently.
- **Current recommendation (APPROVED — Guidance §7 (delegated), pending owner approval):** Midtrans Snap or Xendit Invoice via Supabase Edge Functions.

### 2.8 Orders and Fulfillment (§6.8)

- Buyers view their own orders; sellers view orders for their authorized stores.
- Order details preserve purchased product and price information (price snapshot).
- **Lokara order lifecycle:** `pending_payment → processing → ready_to_ship → shipped → delivered` (terminal); `cancelled` is a terminal alternative from `pending_payment` or `processing`.
- Payment status and fulfillment status are separate state machines.
- **Research basis:** Shopee buyer 5-state order classes (`buyer.unpaid/toship/toreceive/cancelled`, VERIFIED static).

### 2.9 Cancellation, Returns, Refunds (§6.9)

- Cancellation permitted only under defined business conditions (APPROVED — Guidance §7 (delegated) — see OQ-09).
- Return/refund requests associated with an eligible order or order item.
- Refund status tracked independently from order fulfillment state.
- All administrative decisions auditable.
- **Research basis:** Tokopedia Seller `reverse.*` namespace (155 classes, VERIFIED static). Exact runtime policies NOT_TESTED.

### 2.10 Reviews and Ratings (§6.10)

- Only authenticated eligible buyers may submit reviews.
- Reviews linked to a verified completed purchase (delivered state required).
- One review per buyer per purchased product (final policy in Phase 02).
- Review abuse reportable and moderatable.
- **Research basis:** Shopee 726 / Tokopedia 1,056 review-related classes (OBSERVED keyword counts).

### 2.11 Store Management (§6.11)

- Each store has an owner; store status is explicit.
- Store information editable only by authorized users.
- Store location recorded in structured manner; business hours configurable; holiday mode supported.
- Store status and operating conditions influence purchase availability.
- **MVP default (APPROVED — Guidance §7 (delegated), OQ-06):** One primary store per seller account.

### 2.12 Product and Inventory Management (§6.12)

- Sellers create/update products and variants for their own stores.
- Product publication depends on permitted store status.
- Moderated/suspended products not purchasable.
- **Invariant:** Stock must never become negative (BR-07).
- Stock updates are concurrency-sensitive; use atomic server-side operations.
- **Research basis:** Shopee Seller `inventory|stock` (38 classes), Tokopedia Seller `product.data.*` / `PriceStocksData` (VERIFIED static).

### 2.13 Shipping, Delivery, Pickup (§6.13)

- Store delivery availability identifiable; buyer addresses validated.
- Checkout presents only eligible delivery/pickup options.
- **MVP proposal (APPROVED — Guidance §7 (delegated), OQ-02, pending approval):** Seller-defined flat-rate shipping options + manual tracking entry. No courier aggregator in MVP.

### 2.14 Notifications (§6.14)

- Initial scope: order created, payment status, order accepted/shipped/delivered, cancellation/refund status, seller verification result, moderation events.
- **Approach (APPROVED — Guidance §7 (delegated), OQ-04):** In-app notification records + FCM push via provider abstraction.
- **Invariant:** Notifications are not the source of truth for transaction status.

### 2.15 Admin and Moderation (§6.15)

- Admin reviews seller verification, moderates stores/products, inspects orders/disputes, processes permitted actions, maintains audit trail.
- **All admin authorization enforced by backend, not UI hiding.**
- **Lokara-specific requirement** — not a reverse-engineered competitor feature.

---

## 3. Product Objectives (§3.1)

Master spec §3.1 lists eight objectives with IDs. Recorded verbatim; every objective maps to at least one acceptance criterion in `08_ACCEPTANCE_CRITERIA.md` §2:

| ID | Objective | Expected Outcome | Mapped AC |
|---|---|---|---|
| OBJ-01 | Local product discovery | Buyers can find relevant products and stores. | AC-01, AC-CAT-01…04 |
| OBJ-02 | Reliable purchasing | Buyers can complete a validated checkout process. | AC-03, AC-04, AC-CHK-01…07 |
| OBJ-03 | Seller independence | Sellers can manage their own stores and products. | AC-05, AC-06, AC-SEL-01 |
| OBJ-04 | Inventory accuracy | Stock and availability remain consistent during purchasing. | AC-04, AC-CHK-03 |
| OBJ-05 | Order transparency | Buyers and sellers can understand order progress. | AC-07, AC-08, AC-ORD-01…04 |
| OBJ-06 | Marketplace trust | Seller verification, reviews, moderation, and audit controls are available. | AC-09, AC-10, AC-ADM-01/02, AC-REV-01 |
| OBJ-07 | Responsive experience | Core workflows work across supported mobile and web layouts. | NFR-02 |
| OBJ-08 | Maintainable foundation | Product capabilities can be extended without coupling unrelated features. | NFR-07 |

§3.2 success criteria are carried as AC-01…AC-11 in `08_ACCEPTANCE_CRITERIA.md` §2. No objective was dropped.

---

## 4. Non-Functional Requirements

Full inventory in `07_NON_FUNCTIONAL_REQUIREMENTS.md`. Summary by category:

| Category | Key Requirements |
|---|---|
| Usability | Clear error states, actionable messages, primary actions visually distinguishable |
| Responsiveness | Mobile-first buyer/seller; responsive admin web; no fixed-width layouts |
| Performance | Pagination, image optimization, no unnecessary rebuilds, backend-heavy calculations |
| Security | Supabase Auth + RLS + trusted Edge Functions; no privileged keys in Flutter; least privilege |
| Reliability | Atomic transactions; idempotent payment/webhook; no negative inventory; consistent history |
| Accessibility | WCAG 2.2 AA contrast, touch targets, text scaling, no color-only state |
| Maintainability | Feature separation, no global mutable state, automated tests for critical rules |
| Localization | Indonesian primary; locale-aware formatting; integer IDR monetary math |
| Connectivity | Meaningful network errors; no duplicate submission; retry for safe operations; offline txn NOT supported in MVP |

---

## 5. Local Marketplace Requirements

- **Location-aware discovery** (§8.1): city/region selection; store location data; product availability by service area; manual location selection when GPS unavailable. No continuous GPS required.
- **Store operating hours** (§8.2): distinguish active, temporarily closed, outside hours, holiday mode, and suspended stores. Products may remain visible when store is temporarily unavailable, but checkout must reject orders.
- **Local delivery/pickup** (§8.3): seller-defined courier; local delivery; buyer pickup; future third-party aggregation. Only approved MVP models exposed.
- **Regional expansion** (§8.4): no hardcoded city lists, delivery fees, or business hours in Flutter widgets.

---

## 6. Requirements Not Invented

The following are explicitly NOT requirements of Lokara per §5.3 (Excluded):

- Live streaming / live commerce (EXCLUDED)
- TikTok-style content-driven selling (EXCLUDED)
- Missions and reward loops (EXCLUDED)
- Copying Shopee React Native or TikTok/ByteDance/Lynx architecture (EXCLUDED)
- Reusing private competitor APIs or internal SDKs (EXCLUDED)

The following are deferred (§5.2) and must NOT be treated as MVP requirements:

- Full voucher/promotion engine
- Advanced sales analytics
- Buyer-seller real-time chat
- Seller staff/sub-account management
- Multi-store cart and combined checkout
- Advanced product recommendations
- Automated courier aggregator
- Automated shipping label generation
- Digital products and bill payments
- Advanced seller promotions
- Advanced content creation and media editing
- Offline transactional support

---

## 7. Open Decisions Carried into This Analysis

| ID | Decision | Status | Impact |
|---|---|---|---|
| OQ-01 | Payment gateway selection (Midtrans vs Xendit) | APPROVED — Guidance §7 (delegated) | No blocking impact; approved per Guidance §7.
| OQ-02 | Shipping model (seller-defined flat-rate) | APPROVED — Guidance §7 (delegated) | No blocking impact; approved per Guidance §7.
| OQ-03 | Admin delivery format (responsive PWA) | APPROVED — Guidance §7 (delegated) | No blocking impact |
| OQ-04 | Push notification provider (FCM) | APPROVED — Guidance §7 (delegated) | No blocking impact |
| OQ-05 | Category taxonomy (two-level hierarchy) | APPROVED — Guidance §7 (delegated) | No blocking impact |
| OQ-06 | Store ownership (one primary store per seller) | APPROVED — Guidance §7 (delegated) | No blocking impact |
| OQ-07 | Localization (Indonesian primary, English secondary) | APPROVED — Guidance §7 (delegated) | No blocking impact |
| OQ-08 | Local pickup support | APPROVED — Guidance §7 (delegated) | Can be abstracted behind store settings |
| OQ-09 | Cancellation and refund policy | APPROVED — Guidance §7 (delegated) | No blocking impact; simulated policy approved per Guidance §7.9 |
| OQ-10 | Seller verification requirements | APPROVED — Guidance §7 (delegated) | No blocking impact; Admin-managed verification approved per Guidance §7.10. |

---

## 8. Evidence Classification Summary

All REA research findings used in this analysis are classified per the project's evidence rules:

| Classification | What it means here |
|---|---|
| VERIFIED | Confirmed through direct static inspection (class names, endpoint strings, manifest components) or runtime log observation |
| OBSERVED | Directly observed in a documented capture window, not independently verified |
| INFERRED | Reasoned from structural evidence; not a confirmed user-visible feature |
| UNKNOWN | Evidence insufficient to reach a conclusion |
| NOT_TESTED | Behavior not exercised under any captured condition |

**Key REA evidence limitations applied throughout:**
- Static class names do not prove feature reachability.
- Static endpoint strings do not prove live API behavior.
- R8-obfuscated field names do not establish complete business semantics.
- Emulator failures do not prove behavior on real devices.
- Runtime UI comparison remains incomplete for important reference workflows.

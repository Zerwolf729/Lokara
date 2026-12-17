# Feature Priority Matrix — Phase 01

**Source:** `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md` §5 (MVP scope, deferred, excluded) and §6 (priority columns)  
**Status:** Analyzed and structured for Product Owner review

---

## 1. Priority Model

From the specification §5.4:

- **P0 — Critical:** Required for security, data integrity, or the core purchasing/selling journey.
- **P1 — MVP:** Required for a complete first usable release.
- **P2 — Post-MVP:** Useful after core workflows are stable.
- **P3 — Optional:** Low-priority enhancement.

A feature is P0 only when a security/data-integrity/core-journey requirement is met, not merely because a competitor implements it.

---

## 2. MVP Feature Matrix (Classified per Spec §5.1)

Canonical feature IDs follow `03_FEATURE_CATALOG.md`. This table maps each catalogued feature to the specification's MVP group (§5.1 A–F).

| Feature ID (catalog) | Feature | Spec §5.1 Group | MVP (per §5.1)? | Classification Basis |
|---|---|---|---|---|
| F-AUTH-01 | Registration and login | A | Yes | Listed under Auth & Account MVP |
| F-AUTH-02 | Role-aware access and navigation | A | Yes | Role-aware access listed |
| F-AUTH-03 | Guest public browsing | A (guest per §4) | Yes (implied) | §4.1 guest capabilities |
| F-AUTH-04 | Seller onboarding and verification | A/D | Yes | Listed in auth and seller operations |
| F-CAT-01 | Home and product discovery | B | Yes | Listed under Buyer marketplace |
| F-CAT-02 | Search, filter, sort | B | Yes | Listed |
| F-CAT-03 | Basic category browsing | B | Yes | Listed ("Basic category browsing") |
| F-CAT-04 | Product detail and variants | B | Yes | Listed |
| F-CART-01 | Shopping cart | B | Yes | Listed |
| F-WISH-01 | Wishlist/favorites | B | Yes | Listed under Buyer marketplace MVP (§5.1.B) |
| F-CHK-01 | Checkout validation and single-store checkout | C | Yes | Listed ("Single-store checkout in the MVP") |
| F-PAY-01 | Payment initiation and result handling | C | Yes (architecture) | Listed; provider selection APPROVED (Guidance §7.1) |
| F-ORD-01 | Buyer order history and detail | C | Yes | Listed |
| F-ORD-02 | Seller order fulfillment | D | Yes | Listed ("Order fulfillment") |
| F-ORD-03 | Basic cancellation handling | C | Yes | Listed |
| F-ORD-04 | Returns/refunds foundation | E | Foundation only | §6.9 basic foundation; final policy APPROVED (Guidance §7.9) |
| F-REV-01 | Verified-purchase reviews | E | Yes | Listed |
| F-SEL-01 | Store profile management | D | Yes | Listed |
| F-SEL-02 | Business hours and holiday mode | D | Yes | Listed |
| F-SEL-03 | Product and variant CRUD | D | Yes | Listed |
| F-SEL-04 | Product image upload | D | Yes | Listed |
| F-SEL-05 | Inventory and stock management | D | Yes | Listed |
| F-SEL-06 | Seller dashboard summary | D | P1 | Listed ("Basic sales summaries") |
| F-ADM-01 | Seller verification review | E | Yes | Listed |
| F-ADM-02 | Product and store moderation | E | Yes | Listed |
| F-ADM-03 | Dispute and refund handling | E | Foundation only | §5.1.E foundation; policy APPROVED (Guidance §7.9) |
| F-ADM-04 | Audit trail | E | Yes | Listed |
| F-PLT-01 | Notifications (in-app + push) | E | Yes (in-app); P2 push | §6.14; FCM APPROVED (Guidance §7.4) |
| F-PLT-02 | Location-aware discovery | §8.1 | P1 (foundation) | Recommended capabilities |
| F-PLT-03 | Shipping/delivery/pickup configuration | §8.3 | Yes (policy APPROVED, Guidance §7.2/§7.8) | Checkout must present eligible options (OQ-02, OQ-08) |

Note: catalog also lists F-CAT-04 variant handling within product detail; the §5.1 mapping above groups it under the product-detail line. Transaction issue reporting is covered under F-ORD-01/F-PLT-01 (support) and is listed in §5.1.C — see `06_BUSINESS_RULES_CATALOG.md` and `09_REQUIREMENT_TRACEABILITY_MATRIX.md` for full mapping.

---

## 3. Deferred Features (Explicit — Spec §5.2)

| Feature | Deferred Reason (per spec) | Reassessment Condition |
|---|---|---|
| Full voucher and promotion engine | Complex eligibility, stacking, limits, pricing rules | Documented business need + settled pricing model |
| Advanced sales analytics | Basic operational summaries suffice | Demand for deeper analytics |
| Buyer-seller real-time chat | Moderation, abuse prevention, storage, notification infra | Security/operational requirement emerges |
| Seller staff/sub-account management | Membership and granular permission complexity | Multi-staff need confirmed |
| Multi-store cart and combined checkout | Complex order grouping, payment allocation, fulfillment | Multi-store seller demand confirmed |
| Advanced product recommendations | Needs sufficient product/behavioral data | Data threshold met |
| Automated courier aggregator | Provider contracts, credentials, integration work | DEC-021 approval for aggregator path |
| Automated shipping label generation | Depends on courier integration | Courier integration approved |
| Digital products and bill payments | Separate product/fulfillment domain | Separate product strategy approved |
| Advanced seller promotions | Not required for core validation | Business need |
| Advanced content creation and media editing | High cost, limited MVP value | Media editing need confirmed |
| Offline transactional support | Requires explicit conflict and synchronization policies | Offline policy documented and tested |

---

## 4. Excluded Features (Spec §5.3)

| Feature | Decision |
|---|---|
| Live streaming / live commerce | EXCLUDE |
| TikTok-style content-driven selling | EXCLUDE |
| Missions and reward loops copied from reference apps | EXCLUDE |
| Copying Shopee React Native or TikTok/ByteDance/Lynx architecture | EXCLUDE |
| Reusing private competitor APIs or internal SDKs | EXCLUDE |

---

## 5. Marketplace Feature Classification (REA-ADOPT/ADAPT/EXCLUDE/DEFER)

Mapped from the evidence in `feature-decision-register.md` and §10.5 of the spec:

| Decision | Features |
|---|---|
| ADOPT (12) | Pre-checkout validation, cart, inventory, order processing, order state machine, Flutter+Supabase stack, RLS authorization, modular namespaces, role-based navigation, role assignment integrity, admin audit trail, product images via Storage |
| ADAPT (11) | Order lifecycle labels, address model simplification, reviews, wishlist, search/filtering UI, notifications, seller onboarding, product creation, delivery settings, store settings, admin dashboard |
| EXCLUDE (3) | Live commerce, media-clip/theme editors, TikTok-style missions/rewards |
| DEFER (7) | Digital recharge vertical, vouchers/promotions, chat, deep-link shortener, analytics dashboard, shipping provider integration, chat-driven order selection |
| INVESTIGATE (0) | None remaining at research level |

**Note:** PD-A06 (payment gateway) now has an evidence-based recommendation (Midtrans/Xendit via Edge Functions) in DEC-020; PD-S05 (shipping) resolved to a flat-rate model in DEC-021. Both are **APPROVED** via Owner delegation (Guidance §7.1/§7.2).

---

## 6. Priority Conflicts and Ambiguities

1. **Wishlist priority:** Listed under MVP in §5.1.B but a "nice-to-have" breadth feature. Resolution: P1 within MVP per explicit listing.
2. **Dispute/refund policy:** §5.1.E lists "basic dispute and return/refund request foundation" in MVP, but §6.9 and OQ-09 hold the final policy APPROVED (Guidance §7.9). Resolution: Foundation (data model + request tracking) is MVP; automatic/irrefutable refund processing is deferred until policy is approved.
3. **Notifications:** §5.1.E lists order-related notifications as MVP; §6.14 recommends FCM plus abstraction. FCM provider selection (OQ-04) is APPROVED (Guidance §7.4).
4. **Admin interface:** Spec §4.4 says responsive web-first is "recommended MVP direction" (APPROVED, Guidance §7.3). Listed under platform foundation MVP as a proposed default, not an observed requirement.
5. **Local pickup:** §8.3 lists it as a possible model; OQ-08 is APPROVED (Guidance §7.8). MVP may support pickup if the initial seller model requires it — must not be hardcoded.

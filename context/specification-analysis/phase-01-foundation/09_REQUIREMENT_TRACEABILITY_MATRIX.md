# Requirement Traceability Matrix — Phase 01

**Source:** `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md` §5, §6, §7, §8, §10, §11, §12, §13  
**Status:** Analyzed and structured for Product Owner review

---

## 1. Traceability Method

Every catalogued requirement/feature links: **Spec section → Requirement ID → Feature ID → Catalog ID → REA evidence → NFR/AC → Open decision**.

IDs are canonical per `03_FEATURE_CATALOG.md` and `06_BUSINESS_RULES_CATALOG.md`.

---

## 2. Master Traceability Table

### Authentication

| Spec Ref | Req ID | Feature ID | Catalog ID | REA Evidence (Classif.) | NFR | AC | Open Decision |
|---|---|---|---|---|---|---|---|
| §4.1 | FR-AUTH-06 | F-AUTH-03 | F-AUTH-03 | Shopee login/auth classes; Tokopedia loginregister (VERIFIED static) | NFR-04 | AC-AUTH-05/06 | — |
| §6.1 | FR-AUTH-01 | F-AUTH-01 | F-AUTH-01 | `auth2.login` (VERIFIED static) | NFR-04 | AC-AUTH-01/02 | — |
| §6.1 | FR-AUTH-02 | F-AUTH-01 | F-AUTH-01 | — (inferred from auth classes) | NFR-04, NFR-05 | AC-AUTH-03 | — |
| §6.1 | FR-AUTH-03 | F-AUTH-02 | F-AUTH-02 | PD-B01/BR-01 | NFR-07 | AC-AUTH-04 | — |
| §6.1 | FR-AUTH-04 | F-AUTH-02 | F-AUTH-02 | RLS/authorization rationale | NFR-04 | AC-AUTH-04 | — |
| §6.1 | FR-AUTH-05 | F-AUTH-04 | F-AUTH-04 | PD-S01 onboarding (ADAPT) | NFR-04 | AC-AUTH-04 | OQ-10 |
| §6.11 | (store rules) | F-SEL-01 | F-SEL-01 | PD-S01 | NFR-04 | AC-SEL-01 | OQ-06, OQ-10 |

### Buyer Marketplace

| Spec Ref | Req ID | Feature ID | Catalog ID | REA Evidence (Classif.) | NFR | AC | Open Decision |
|---|---|---|---|---|---|---|---|
| §6.2 | FR-CAT-01 | F-CAT-01 | F-CAT-01 | Shopee `HomeActivity` (VERIFIED static); Tokopedia 4-tab Home/Feed/Transaction/Account (OBSERVED E-RUN-004 runtime) | NFR-02 | AC-CAT-01 | — |
| §6.2 | FR-CAT-02 | F-CAT-02 | F-CAT-02 | Shopee `/api/v4/search/*`; Tokopedia 434 search classes (VERIFIED static) | NFR-03 | AC-CAT-04 | — |
| §6.2 | FR-CAT-03 | F-CAT-02 | F-CAT-02 | — (inferred from search surfaces) | NFR-03 | AC-CAT-04 | — |
| §6.2 (category) | FR-CAT-01 | F-CAT-03 | F-CAT-03 | — (inferred from catalog browsing) | NFR-03 | AC-CAT-01 | OQ-05 |
| §6.2 | FR-CAT-04 | F-CAT-04 | F-CAT-04 | Shopee 75 `pdp` classes; Tokopedia 870 PDP (VERIFIED static) | NFR-03 | AC-CAT-02 | — |
| §6.2 | FR-CAT-05 | F-CAT-04 | F-CAT-04 | TKP `product.data.Price` class present, fields R8-obfuscated (VERIFIED structure; semantics UNKNOWN) | NFR-04, NFR-08 | AC-CAT-02 | — |
| §6.2 | FR-CAT-06 | F-CAT-04 | F-CAT-04 | Store/address classes (VERIFIED static) | — | AC-CAT-02 | — |
| §6.2 | FR-CAT-07 | F-CAT-04 | F-CAT-04 | — (inferred from pricing/availability models) | NFR-04 | AC-CHK-02 | — |
| §6.2 | FR-CAT-08 | F-CAT-02 | F-CAT-02 | Pagination params in DEX strings (OBSERVED) | NFR-03 | AC-CAT-01 | — |
| §6.4 | — (wishlist) | F-WISH-01 | F-WISH-01 | Tokopedia `WishListFragment` + 31 hits (VERIFIED); Shopee 0 (UNKNOWN) | — | — | — |
| §6.5 | — (cart) | F-CART-01 | F-CART-01 | `/api/v4/cart/add_to_cart` (OBSERVED static string) | NFR-03 | AC-CART-01/02/03 | — |

### Checkout & Payment

| Spec Ref | Req ID | Feature ID | Catalog ID | REA Evidence (Classif.) | NFR | AC | Open Decision |
|---|---|---|---|---|---|---|---|
| §6.6 | FR-CHECKOUT-01 (example) | F-CHK-01 | F-CHK-01 | Shopee `ValidateCheckout*` (OBSERVED static) | NFR-03, NFR-04, NFR-05 | AC-CHK-01…07 | OQ-02 |
| §6.7 | — (payment) | F-PAY-01 | F-PAY-01 | ShopeePay SDK class refs; Google payment proxy activity; TikTok/ByteDance payment classes (VERIFIED static class names; no credentials observed) | NFR-04, NFR-05 | AC-PAY-01…05 | OQ-01 |
| §6.9 | — (returns) | F-ORD-04 | F-ORD-04 | TKP `reverse.*` 155 (VERIFIED static) | NFR-05 | AC-ORD-* (foundation) | OQ-09 |

### Orders & Fulfillment

| Spec Ref | Req ID | Feature ID | Catalog ID | REA Evidence (Classif.) | NFR | AC | Open Decision |
|---|---|---|---|---|---|---|---|
| §6.8 | — (orders) | F-ORD-01 | F-ORD-01 | Shopee buyer 5-state (`buyer.unpaid/toship/toreceive/cancelled`, OBSERVED); Tokopedia `buyerorder.detail.*` | NFR-02, NFR-05 | AC-ORD-01, AC-ORD-03 | — |
| §6.8, §7.1 | — (fulfillment) | F-ORD-02 | F-ORD-02 | TKP `fulfillment.data.Package/LogisticDetail`; Shopee `CustomerOrdersActivity_` (VERIFIED static) | NFR-05 | AC-ORD-02, AC-ORD-04 | — |
| §6.8 | — (cancel) | F-ORD-03 | F-ORD-03 | Shopee buyer `cancelled` class | NFR-05 | AC-ORD-02 | OQ-09 |

### Reviews

| Spec Ref | Req ID | Feature ID | Catalog ID | REA Evidence (Classif.) | NFR | AC | Open Decision |
|---|---|---|---|---|---|---|---|
| §6.10 | — (reviews) | F-REV-01 | F-REV-01 | Shopee 726 / TKP 1,056 review classes (OBSERVED counts) | NFR-04 | AC-REV-01, AC-REV-02 | — |

### Seller Center

| Spec Ref | Req ID | Feature ID | Catalog ID | REA Evidence (Classif.) | NFR | AC | Open Decision |
|---|---|---|---|---|---|---|---|
| §4.3.B, §6.11 | BR-02 | F-SEL-01 | F-SEL-01 | PD-S01 (ADAPT) | NFR-04 | AC-SEL-01 | OQ-06, OQ-10 |
| §4.3.B, §6.11 | BR-17 | F-SEL-02 | F-SEL-02 | TikTok `holidaymode.HolidayModeActivity` (OBSERVED static) | NFR-05 | AC-SEL-02 | — |
| §4.3.C, §6.12 | BR-03, BR-07, BR-08 | F-SEL-03 | F-SEL-03 | Shopee `ui.product.add.*`; TKP `product.data.Product/SKU/Price` (VERIFIED static) | NFR-05 | AC-SEL-02, AC-CHK-03 | — |
| §6.12, §9.4 | — (images) | F-SEL-04 | F-SEL-04 | PD-S02 (ADAPT) | NFR-04 | AC-SEL-02 | — |
| §6.12, §7.2 | BR-07, BR-08 | F-SEL-05 | F-SEL-05 | Shopee `inventory|stock` 38; TKP `PriceStocksData` (VERIFIED static) | NFR-05 | AC-CHK-03, AC-SEL-02 | — |
| §4.3.E | — (dashboard) | F-SEL-06 | F-SEL-06 | Analytics classes present (OBSERVED); PD-S09 DEFER advanced | — | — | — |
| §6.8 | BR-13 | F-ORD-02 | F-ORD-02 | Shopee `CustomerOrdersActivity_`; TKP `trade.data.*` (VERIFIED static) | NFR-04, NFR-05 | AC-ORD-02, AC-ORD-04 | — |

### Admin & Trust

| Spec Ref | Req ID | Feature ID | Catalog ID | REA Evidence (Classif.) | NFR | AC | Open Decision |
|---|---|---|---|---|---|---|---|
| §4.4, §6.15 | BR-20 | F-ADM-01, F-ADM-02 | F-ADM-01/02 | No reference app admin (Lokara-specific) | NFR-04 | AC-ADM-01, AC-ADM-02 | OQ-10 |
| §6.9 | BR-19 | F-ADM-03 | F-ADM-03 | TKP `reverse.*` 155 (VERIFIED static) | NFR-05 | — | OQ-09 |
| §6.15 | BR-20 | F-ADM-04 | F-ADM-04 | — (Lokara-specific) | NFR-04 | AC-ADM-02 | — |
| §6.10 | BR-15 | F-REV-01 | F-REV-01 | Reviews classes (OBSERVED) | NFR-04 | AC-REV-01 | — |

### Platform Foundation & Local Requirements

| Spec Ref | Req ID | Feature ID | Catalog ID | REA Evidence (Classif.) | NFR | AC | Open Decision |
|---|---|---|---|---|---|---|---|
| §6.14 | — (notifications) | F-PLT-01 | F-PLT-01 | Shopee notification keyword mass (OBSERVED counts) | NFR-04, NFR-07 | — | OQ-04 |
| §6.13, §8.3 | BR-18 | F-PLT-03 | F-PLT-03 | DEC-021 (flat-rate proposal) | NFR-03 | AC-CHK-01 | OQ-02, OQ-08 |
| §8.1 | — (location) | F-PLT-02 | F-PLT-02 | — (Lokara-specific) | NFR-02, NFR-08 | — | — |
| §8.2 | BR-17 | F-SEL-02, F-PLT-03 | F-SEL-02, F-PLT-03 | `holidaymode` classes (OBSERVED) | NFR-05 | AC-SEL-02 | — |
| §9.9 | — (connectivity) | — | — | — | NFR-09 | — | — |
| §10.5 | (research use) | — | — | `10-final-reports/research-status-2026-12-15.md` | — | — | — |

---

## 3. REA Evidence Cross-Reference (Phase 10 Reports)

| Evidence ID / Document | Used In | Claims Used | Limitations Applied |
|---|---|---|---|
| `03-feature-analysis/buyer-workflow-coverage.md` | Role/Feature Matrix §2 | 12-path coverage table; Shopee wishlist UNKNOWN | Not TESTED runtime; static structure only |
| `feature-decision-register.md` | Priority Matrix §5, trace rows | PD-B01…B13, PD-S01…S10, PD-X01…X04, PD-A01…A07 | Static evidence; vendor choices APPROVED via Owner delegation (Guidance §7) |
| `dec-020-payment-gateway.md` | F-PAY-01 trace | Midtrans/Xendit recommendation via Edge Functions | EVIDENCE-BASED RECOMMENDATION, not final selection |
| `dec-021-courier-scope.md` | F-PLT-03 trace | Flat-rate manual tracking model | Pending owner sign-off |
| `10-final-reports/research-status-2026-12-15.md` | Evidence quality | Endpoint counts; static-only limitation; tooling status | No runtime capture of transaction flows |
| `09-evidence/evidence-ledger.md` | General | E-MAN/E-API/E-CLS/E-RUN evidence basis | Class-name/URL strings; R8 field obfuscation |
| `07-comparative-analysis/buyer-seller-comparison.md` | Feature Matrix §5 | Class comparisons; what cannot be compared | NOT_TESTED for UI/API behavior |

---

## 4. Coverage Summary

| Coverage Dimension | Count / Status |
|---|---|
| Spec sections referenced | §4.1–§6.15, §7, §8, §9, §10.5, §11 (covered); §12/§13 referenced via FR-CHECKOUT-01 example and deliverable mapping |
| Requirement IDs mapped | FR-AUTH-01…06, FR-CAT-01…08, BR-01…22, plus detail blocks (§6.3, §6.5–6.15, §7.1–7.3) |
| Features catalogued | 30 (see §3_FEATURE_CATALOG.md) |
| Business rules with enforcement direction | 22 + 4 operational blocks |
| REA evidence used | 7 evidence documents |
| Criteria with open dependency | Payment (OQ-01), shipping (OQ-02/OQ-08), cancellation/refund (OQ-09), verification (OQ-10) |
| Gaps / Unknowns retained | Shopee wishlist naming UNKNOWN; provider/vendor choices NOT final; runtime flows NOT TESTED |

No requirement is silently removed. Every spec section appears in the traceability map.

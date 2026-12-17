# Comparative Analysis — Shopee vs Tokopedia (Buyer & Seller)

**Research Phase:** PHASE-08 (starting) — Comparative Analysis  
**Date:** 2026-12-15  
**Evidence:** `09-evidence/class-index/*.txt`, `feature-matches.json`, `namespace-stats.json`, manifest files, signing findings

This comparison is based on structural/static evidence only. No runtime observation, no device, no dynamic feature testing.

---

## 1. Reference Comparison Table

| Aspect | SHP-BUYER | SHP-SELLER | TKP-BUYER | TKP-SELLER |
|---|---|---|---|---|
| Package | com.shopee.id | com.shopee.shopeeseller | com.tokopedia.tkpd | com.tiktokshop.seller |
| Version | 3.87.12 | 3.62.74 | 45.4.5 | 11.3.1 |
| Min SDK / Target SDK | 23 / 36 | 21 / 36 | 23 / 36 | 23 / 35 |
| DEX classes (manifest) | 64,079 | 55,805 | 255,903 | 31,201 |
| DEX classes (extracted index) | 108,188 | 109,158 | 288,006 | 69,032 |
| Components (complete?) | 512 (partial cap) | 395 (complete) | 512 (partial cap) | 192 (complete) |
| Permissions | 66 | 64 | 48 | 22 |
| Exported components | 39 | 28 | 45 | 15 |
| Launcher | HomeActivity | HomeActivity_ | SplashActivity | AppLauncher |
| Signer cert | Garena Online (SG) | Garena Online (SG) | Tokopedia (ID) | ByteDance (CN) |
| Dominant code base | native + React Native | native + React Native | TikTok/ByteDance | TikTok/ByteDance |
| Marketplace vertical | broad commerce | seller ops | broad commerce + digital recharge | seller/live tools |

---

## 2. Buyer Comparison (Shopee vs Tokopedia)

| Dimension | Shopee Buyer | Tokopedia Buyer |
|---|---|---|
| Code base | Native Android + React Native modules | ByteDance/TikTok Shop shell (com.ss.android / com.bytedance) |
| Digital products | Not prominent in class index | Extensive (pulsa, data, voucher, e-money, postpaid) — dedicated digital cart and recharge classes |
| Orders | `order` 633 classes; 5-state buyer states | 109 order classes; strong `payment` (715) and `wallet` (840) |
| Checkout validation | ValidateCheckout* classes present | CombineSku/OrderSubmit + address + Toko address variants |
| Payment | ShopeePay SDK (com.shopee.shopeepaysdk), Google payment proxy | TikTok/ByteDance payment, BNPL middle, polling/finish screens |
| Chat | Large chat SDK (12,882 chat-class matches) | Smaller chat class count (2,687) |
| Live / streaming | Live modules (2,314) | Very large "live" keyword matches (16,927) — likely content/audio/video naming, verify |
| Reviews | 726 review classes | 1,056 review classes |
| Address | 71 classes | 440 classes (incl. Toko address variants) |
| Voucher/promotion | 116/119 classes | 406/617 classes |
| Auth | 4,489 auth classes | 1,855 auth classes |

**Notable structural difference:** Tokopedia Buyer concentrates class volume in digital/product/address/order verticals (high per-feature counts), while Shopee Buyer concentrates in chat, auth, search, and live/streaming. Tokopedia Seller concentrates in `seller` (8,889) and `live` (524). These counts are class-name matches, not user-facing feature counts.

---

## 3. Seller Comparison

| Dimension | Shopee Seller | TikTok Shop Seller |
|---|---|---|
| Code base | Native + React Native | TikTok/ByteDance (com.tiktokshop.seller dominant, 7,233) |
| Seller class count | 842 `seller` matches | 8,889 `seller` matches |
| Product search | 11,354 `search` matches (likely internal/merchant tool) | 286 `search` matches |
| Payment | 30 `payment` classes | 109 `payment` classes |
| Address | 66 | 174 |
| Inventory | 38 | 35 |
| Reviews | 592 | 205 |
| Voucher | 114 | 48 |
| Analytics | 196 | 24 |
| Chat | 13,352 | 2,409 |
| Live | 1,671 | 524 |
| Permissions | 64 | 22 |
| Exported components | 28 | 15 |
| Signer | Garena (SG) | ByteDance (CN) |
| Product domain | Not found as explicit `product.*`/`fulfillment.*` in class index (0 explicit product/fulfillment/reverse namespaces) | Explicit `product.*` (141), `product.data.*`, `trade.data.*` (32), `fulfillment.*` (47), `reverse.*` (155), `order.*` (12) |
| Order domain | `domain.data.order` (158), `domain.data.viewmodel.order` (6) | `order.*` (12), `trade.data.*` |
| Inventory/domain models | Not explicit in top-level namespaces | `product.data.Product`, `SKU`, `Price`, `SalePriceRange`, `ProductQualification`, `PriceStocksData`, `Package`, `LogisticsServiceOptions` |
| Return/refund | Not explicit | `reverse.*` submit → QC → refund retry → accept/reject |

**Interpretation:** Shopee Seller Center delegates many domain models to obfuscated namespaces (interactor/viewmodel) or bundles product/order logic inside broad `com.shopee.app.*`. TikTok Shop Seller Center has explicit default-package domain namespaces (`product.*`, `trade.data.*`, `fulfillment.*`, `reverse.*`). Shopee seller surfaces more UI Activities (181 vs 146) and chat SDK classes; TikTok Shop seller surfaces more explicit product/fulfillment domain classes.

**Interpretation:** Shopee Seller Center has broad chat/notification/analytics and search surfaces with more permissions/exports. TikTok Shop Seller Center is narrower (fewer exports/permissions) but heavily concentrated in its own `com.tiktokshop.seller` namespace and payment/address modules. Structural differences do not by themselves prove operational differences.

---

## 4. What Cannot Be Compared

- User-visible navigation and UI: NOT_TESTED (no runtime).
- Actual API endpoints and payloads: static strings only (pending DEX string extraction).
- Seller order/fulfillment flows: class presence not behavioral proof.
- Regional/marketplace differences (e.g., Tokopedia digital vertical vs Shopee broad commerce): INFERRED from class names; needs runtime or targeted evidence.

---

## 5. Items for Lokara

- **ADAPT:** Two-state/5-state order lifecycle and address/checkout validation patterns.
- **ADAPT:** Structured separation of order, payment, cart, address, notification namespaces (modular feature approach).
- **EXCLUDE:** React Native / Lynx / ByteDance hybrid stacks — Lokara uses Flutter.
- **DEFER:** Digital recharge vertical and live-seller workflows for later phases.

---

## 6. Next Steps for This Comparison

1. Run DEX string extraction for URL/endpoint strings and classify static vs runtime.
2. Inspect specific seller classes for product/order/inventory namespaces.
3. Re-run this comparison after runtime or targeted method-level evidence is available.

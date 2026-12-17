# PHASE-08 — Shopee vs Tokopedia Comparison Matrix (Completed)

**Date:** 2026-12-16
**Status:** COMPLETED for structural comparison. Runtime UI comparison PARTIAL (see per-row Runtime column).
**Primary Folder:** `07-comparative-analysis`
**Companion:** `buyer-seller-comparison.md` (structural tables), `06-native-runtime-analysis/`, `05-data-api-analysis/`

---

## 1. How to Read This Matrix

Each row is a comparison **domain**, not a claim that a feature is fully
equivalent. Three columns carry evidence:

- **Shopee** / **Tokopedia** — the strongest evidence available for that domain.
- **Basis** — evidence class (`STATIC_ENDPOINT`, `STATIC_CLASS`, `RUNTIME_LOG`, `NONE`).
- **Runtime** — whether the domain was actually observed on `emulator-5554`.

`NOT TESTED` is used freely. A structural difference is not an operational
difference.

---

## 2. Comparison Matrix

| # | Domain | Shopee (Buyer/Seller) | Tokopedia (Buyer/Seller) | Basis | Runtime |
|---|---|---|---|---|---|
| 1 | Buyer home | `HomeActivity` launcher; black frame then SIGABRT due to missing `libhermes-executor-debug.so` | `SplashActivity` → `com.ss.android.ugc.aweme.main.MainActivity`; four-tab bottom nav observed (Home, Feed, Transaction, Account) | `E-RUN-012`, `E-RUN-004` | Shopee BLOCKED, Tokopedia PARTIAL (four-tab labels OBSERVED) |
| 2 | Navigation | Manifest declares 315 activities + 165 aliases (fused split count 568); navigation structure not observed | 466 activities + 1 alias (fused 593); four-tab bottom bar observed then translator abort | `E-MAN-005`, `E-MAN-007`, `E-RUN-004` | Shopee NOT TESTED, Tokopedia PARTIAL |
| 3 | Search | `/api/v4/search/search_page_common`, `/api/v4/unisearch/search`; 3,575 static hosts | `/api/shop/v1/product/list`, `/api/shop/v1/product/tab/list`; Lynx hybrid templates (6,671 `lynx` hits) | `E-API-002`, `E-API-001` | NOT TESTED |
| 4 | Search filters | Not separately evidenced in endpoint inventory | Not separately evidenced; product list/tab endpoints suggest tabbed filtering | `E-API-002` | NOT TESTED |
| 5 | Product discovery | `/api/v4/homepage/get_daily_discover`, `/api/v4/pdp/cart_panel/get` | `/api/shop/v1/mega_sale/product/list`, `/api/showcase/v1/product/list` | `E-API-002` | NOT TESTED |
| 6 | Product details | `pdp` cart panel endpoint; UI classes present | `/api/v1/shop/item/product_info/get` | `E-API-002` | NOT TESTED |
| 7 | Product variants | Variant classes present (210 keyword hits); no variant endpoint isolated | `product.data.SKU` model with 7 recovered fields (`id`, `sellerSku`, `basePrice`, `regionPrices`, `quantities`, `properties`, `createTime`) from decoded smali | `E-CLS-003`, `E-FT-001` | NOT TESTED (model is VERIFIED statically) |
| 8 | Shopping cart | `/api/v4/cart/add_to_cart`, `/api/v4/cart/get_item_count`, `/api/v4/cart/checkout`; `/rn/CART` RN bridge route | `/api/v1/shop/cart/add_item_to_cart`, `/api/v1/shop/cart/madd_items_to_cart`, `/api/v1/shop/cart/preload_cart_info`, `/api/shop/v1/same_shop/cart_price/get` | `E-API-002` | NOT TESTED |
| 9 | Checkout | `/api/v4/cart/checkout`; `ValidateCheckout*` classes | `/api/v1/shop/cart/recommend_after_add`; order submit classes | `E-API-002`, `E-FT-001` | NOT TESTED |
| 10 | Payment selection | ShopeePay SDK + Google payment proxy activities (manifest) | `/api/v1/pay/method/list_payment_method`, `.../pre_bind_verify`, `.../save_primary_payment_method`, `.../unbind_payment_method`, `.../upload_pay_info`; risk decision `/api/v1/pay/get_risk_decision` | `E-MAN-005`, `E-API-002` | NOT TESTED |
| 11 | Order tracking | `/api/v4/order/app/buyer/list_type_order_list`, `.../get_order_list_by_id_list` — 5-state buyer lifecycle classes | Backed by `trade.data.OrderDetailResponse` (4 fields, 3 recovered) | `E-API-002`, `E-CLS-001`, `E-CLS-003` | NOT TESTED |
| 12 | Reviews | 726 review-keyword classes (keyword hint only) | 1,056 review-keyword classes | `E-FT-001` | NOT TESTED |
| 13 | Seller dashboard | `HomeActivity_` launcher; 395 components (complete) | `AppLauncher`; 192 components (complete) | `E-MAN-006`, `E-MAN-008` | Shopee login screen OBSERVED (`E-RUN-011`), Tokopedia login observed (`E-RUN-015`) |
| 14 | Product management | Product/search keyword mass in `com.shopee.app.*` (no explicit `product.*` namespace) | Explicit `product.*` namespace: `Product` (35 fields, 34 recovered), `SKU` (8), `Price` (9, 8 recovered) | `E-CLS-001`, `E-CLS-003` | NOT TESTED |
| 15 | Inventory | `inventory\|stock` keyword classes | `product.data.SKU.quantities` recovered from smali; `Package` model (18 fields, 17 recovered) | `E-FT-001`, `E-CLS-003` | NOT TESTED |
| 16 | Order management | `/api/v4/order/app/seller/list_type_order_list`, `domain.data.order` classes (158) | `trade.data.OrderDetailResponse`; `fulfillment.data.Package`, `LogisticDetail`; `reverse.*` return/refund namespace (155) | `E-API-002`, `E-CLS-003` | NOT TESTED |
| 17 | Shipping | Delivery-provider settings classes; no shipping endpoint isolated | `fulfillment.data.Package` (18 fields), `LogisticDetail` (2 fields); `/api/app/fulfillment/*` (68 commerce paths in seller) | `E-CLS-003`, `E-API-003` | NOT TESTED |
| 18 | Sales analytics | 196 `analytics`-keyword classes | 24 `analytics`-keyword classes | `E-FT-001` | NOT TESTED |
| 19 | Performance observations | React Native + Hermes; `libhermes.so` loads OK then executor debug-name miss → SIGABRT; 29 RELRO non-compliant of 169 libs | ByteDance native shell; ARM-to-x86 translator abort in `libndk_translation.so` (`reg_alloc.cc`) on `VMSDK_JS_THREAD`; 31 RELRO non-compliant of 187 real ELF libs | `E-RUN-012`, `E-RUN-013`, `E-RUN-014`, `E-NAT-011`, `E-NAT-013` | Both VERIFIED as environment-blocked |
| 20 | Error handling | Not observed | Payment risk endpoint (`get_risk_decision`) + pre-bind verify indicate pre-flight validation | `E-API-002` | NOT TESTED (design indicator only) |
| 21 | Live commerce | RTMP muxer (`libsszrtmp.so`, 74 JNI exports), RTC voice engine | NLE video-editor family (`libNLEEditorJni.so` 3,319 JNI exports), `libvolcenginertc.so` (1,426) | `native-symbol-jni-survey-2026-12-16.md` | NOT TESTED |
| 22 | Native JNI surface | 880 JNI exports / 106 libs (buyer), 834 / 95 (seller) | 8,564 JNI exports / 141 libs (buyer), 5,836 / 79 (seller) | Same | Structural only |
| 23 | 16 KB native compliance | 29 RELRO failures of 169 (buyer), 72 of 159 (seller) | 31 of 187 real ELF (buyer), 28 of 116 (seller) | `E-NAT-010`…`E-NAT-013` | Seller apps run in page-size compatible mode (`E-RUN-011`, `E-RUN-015`) |
| 24 | Dynamic feature delivery | 3 decoded splits (base + arm64 + mdpi) — no dynamic feature modules found | 7 feature splits + 5 base-fused modules = 12 named modules (`df_location` carries Uber H3; `df_kakao` install-time with country exclusion) | `E-MAN-009`, `04-architecture-analysis/dynamic-features-tokopedia-buyer.md` | NOT TESTED (delivery not exercised) |

---

## 3. Comparison Conclusions

| Conclusion | Confidence | Basis |
|---|---|---|
| Both Buyer apps use a bottom-navigation model with a home/discovery entry. Tokopedia's four-tab layout (Home, Feed, Transaction, Account) was directly observed; Shopee's was not, because its home screen cannot render on this emulator. | OBSERVED (Tokopedia) / NOT TESTED (Shopee) | `E-RUN-004`, `E-RUN-012` |
| Tokopedia's domain model is far more explicitly named in bytecode than Shopee's, which mostly keeps business logic in `com.shopee.app.*` and RN modules. | VERIFIED | `E-CLS-001`, `E-CLS-003`, `E-MAN-005`…`E-MAN-008` |
| Both apps separate buyer and seller order-list APIs. | VERIFIED (static) | `E-API-002` |
| Tokopedia exposes a substantially richer payment API surface (bind/unbind/risk/upload) than Shopee in static strings. | VERIFIED (static) | `E-API-002` |
| Tokopedia modularizes capabilities into dynamic feature splits; Shopee ships a single large base plus ABI/density configs. | VERIFIED | `E-MAN-009`, decoded split inventories |
| Neither app's runtime behavior could be fully compared because both are blocked on this emulator, for different reasons. | VERIFIED | `E-RUN-012`…`E-RUN-014` |
| Native non-compliance with 16 KB pages is pervasive in both vendors; the Seller apps survive only in page-size compatible mode. | VERIFIED | `E-NAT-010`…`E-NAT-013`, `E-RUN-011`, `E-RUN-015` |

---

## 4. Recommendations for Lokara (from this comparison)

| Recommendation | Decision | Why |
|---|---|---|
| Adopt a bottom-navigation buyer shell with a discover/home tab, a transaction tab, and an account tab | ADAPT | Matches observed Tokopedia layout; the exact tab set is a Lokara design choice, not a copy |
| Keep explicit domain namespaces (`product`, `trade`, `fulfillment`, `reverse`) in the Supabase schema and Flutter feature folders | ADOPT | Tokopedia's explicit naming is the clearest reference for maintainability |
| Model order state as an enforced state machine, not free-text status | ADOPT | Both apps show multi-state order handling |
| Do not copy dynamic feature delivery in the first release | DEFER | Adds Play-specific complexity; Lokara is Flutter and can defer |
| Do not copy either app's 16 KB non-compliance | NOT APPLICABLE | Lokara must build with NDK r28+ and 16 KB-aligned libraries from the start |
| Do not reuse any observed private endpoint | EXCLUDE | Lokara defines its own contracts |

---

## 5. Remaining Gaps

| Gap | Status |
|---|---|
| Runtime UI comparison of buyer home and search | BLOCKED — Shopee aborts on missing Hermes debug library; Tokopedia aborts in the x86 translator |
| HTTP request/response comparison | BLOCKED — no authorized proxy capture |
| Per-endpoint pagination style | NOT TESTED — only parameter-name inventory |
| Seller deep workflows (product create, order processing) | NOT TESTED — login screen reached only |

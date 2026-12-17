# Research Status Report — 2026-12-15

**Phase:** Consolidated report for work completed through PHASE-09 (partial)  
**Date:** 2026-12-15  
**Repository:** `reverse-engineering-anything/`

This report summarizes research work actually completed to date, with evidence locations, confidence, and gaps. It does not claim research completion.

---

## 1. Verified Baseline

| Ref | App | Package | Version | Original SHA-256 (first 16) | Status |
|---|---|---|---|---|---|
| SHP-BUYER | Shopee | com.shopee.id | 3.87.12 | 3011f1bc2e95e029 | VALIDATED |
| SHP-SELLER | Shopee Seller Center | com.shopee.shopeeseller | 3.62.74 | 69b56541bc04478f | VALIDATED |
| TKP-BUYER | Tokopedia | com.tokopedia.tkpd | 45.4.5 | 8e00b4d66a8b50c5 | VALIDATED |
| TKP-SELLER | TikTok Shop Seller Center | com.tiktokshop.seller | 11.3.1 | 0dc0bdd8c810c625 | VALIDATED |

All four original XAPK files remain unchanged in `00-reference-apks/**/original/`. Extracted members are under `extracted/<version>/apk-splits/`, DEX under `extracted/<version>/dex/`.

---

## 2. Structural Findings (VERIFIED)

- Class inventory from all DEX files: SHP-BUYER 108,188; SHP-SELLER 109,158; TKP-BUYER 288,006; TKP-SELLER 69,032.
- Signing: v1/v2/v3 present on all four; signers are Garena (Shopee ×2), Tokopedia (buyer), ByteDance (seller). Trusted-publisher authenticity remains UNKNOWN.
- Frameworks: Shopee = native + React Native/Hermes; Tokopedia/TikTok Shop = ByteDance `aweme`/`com.ss.android` stack with Lynx; no Flutter or Unity in any target.

---

## 3. Workflow Findings (STATIC / INFERRED)

- Shopee buyer order states: unpaid → to-ship → to-receive → completed/cancelled (class-based).
- Shopee buyer checkout validation models: `ValidateCheckout*`; cart API `/api/v4/cart/{add_to_cart,get_item_count,checkout}`; address CRUD `/user/v1/address/*`.
- Tokopedia buyer: digital recharge vertical (pulsa/data/voucher/e-money/bills), BNPL payment entry, two address systems (generic + `Toko*`), cart API `/api/v1/shop/cart/{add_item_to_cart,madd_items_to_cart,preload_cart_info,recommend_after_add}`, payment binding/risk endpoints, wishlist fragments (`WishListFragment`).
- Shopee seller: product creation (`ui.product.add.*`), order management (`CustomerOrdersActivity_`), return eligibility (`RREligibleOrdersActivity_`), chat with auto-reply; order API `/api/v4/order/app/seller/*`; wallet `/wallet/setup`, `/wallet/changepin`.
- TikTok Shop seller: **CORRECTED** — full domain namespaces are present in-package: `product.*` (141 classes incl. `PriceStocksData`, `GetAuditProductData`, `MActivate/MDeactivate/MRecoverProductsData`), `trade.data.*` (32), `fulfillment.*` (47 incl. `Package`, `ShippingOptions`, `ShipmentDoc`), `reverse.*` (155 incl. return QC and refund retry), `order.*` (12). Tokopedia-specific seller flows confirmed (`seller_plus.TokoBindingActivity`, `TokoFastOnboardingActivity`, `tokopedia.data.MergingProduct*`).

### Endpoint Evidence (static strings)

| App | Paths | Key areas |
|---|---|---|
| Shopee Buyer | 818 | cart, order buyer list, address, search, wallet |
| Shopee Seller | 705 | cart, order seller list, address, wallet |
| Tokopedia Buyer | 1,263 | shop cart, product/showcase, payment (method binding/risk), voucher, logistics, address |
| Tokopedia Seller | 707 | `/api/app/product/*`, `/api/app/trade/orders/*`, `/api/app/reverse/orders/*`, `/api/app/fulfillment/*`, chat order-scoped |

**Limitation:** endpoint strings are static; no request was made and no payload was observed.

### Model Inspection (TKP-SELLER)

`inspect-android-class` confirmed domain models exist with structure but R8-obfuscated field names:
- `product.data.SKU` 8 fields / 9 methods; `product.data.Product` 35 / 7; `product.data.Price` 9 / 9
- `trade.data.OrderDetailResponse` 4 / 9; `fulfillment.data.Package` 18 / 14; `fulfillment.data.LogisticDetail` 2 / 10
- `reverse.data.ReverseSubmitDetail` 16 / 9

No field semantics available (BLK-012).

---

## 4. Artifacts Produced

| Folder | Documents |
|---|---|
| 01-reconnaissance | application-identity.md, buyer-component-inventory.md, seller-component-inventory.md |
| 02-ui-ux-analysis | shopee/buyer-navigation.md, shopee/seller-navigation.md, tokopedia/buyer-navigation.md, tokopedia/seller-navigation.md |
| 03-feature-analysis | buyer-workflows.md, seller-workflows.md |
| 04-architecture-analysis | architecture-structural.md |
| 05-data-api-analysis | api-static-strings.md, api-static-strings-tiktok-seller.md |
| 06-native-runtime-analysis | native-environment-baseline.md |
| 07-comparative-analysis | buyer-seller-comparison.md |
| 08-lokara-product-decisions | feature-decision-register.md |
| 09-evidence | evidence-ledger.md, signing-certificate-findings.md, sha256-original-xapk.txt, recon-*.txt, raw/*, class-index/*, tools/* |
| 10-final-reports | research-status-2026-12-15.md |

---

## 5. Confirmed Tooling

| Tool | Status | Notes |
|---|---|---|
| REA CLI 7.1.0 | WORKING | inspect-android-package, inspect-apk-signature, search-android-classes |
| JADX headless 0.8.0 | WORKING | via REA; requires JAVA_HOME override to JDK 26 and larger heap/timeout for large APKs |
| REA MCP | WORKING | connected; jadx.operation_timeout_ms raised to 600000 |
| apktool | NOT INSTALLED | resource/layout decoding blocked |
| Ghidra | NOT CONFIRMED | no native binary opened |
| ADB / device | NOT AVAILABLE | no runtime capture, no UI screenshots |
| Node.js v26.15.0 | WORKING | DEX string/class parsing, feature matrix, URL scan |

---

## 6. Open Blockers

| ID | Blocker | Impact |
|---|---|---|
| BLK-006 | Publisher authenticity comparison not performed | Signing identity recorded but trust unverified |
| BLK-007 | apktool, Ghidra, ADB unavailable | No resource/layout decode, no native decompilation, no runtime UI |
| BLK-008 | Component inventory cap (512) on both buyers | Component lists and exported counts are lower bounds |
| BLK-009 | Keyword-based feature inference | Class-name matches not proof of user-visible features |

---

## 7. Next Priorities

1. Decode resources/layouts if apktool becomes available (screen titles, navigation labels).
2. Targeted method inspection of order/cart/checkout classes (beyond class structure) if JADX MCP budget allows.
3. Runtime capture (ADB/device) for real navigation, states, and network traffic — with authorization.
4. Obtain R8/ProGuard mapping for TKP-SELLER to resolve obfuscated field names (BLK-012).
5. Finalise comparative analysis and Lokara technical specification once runtime evidence exists.

---

## 8. Corrections Applied (2026-12-15 review)

- **Corrected:** earlier statements that TikTok Shop Seller Center lacks product/order classes. The classes exist in default-package namespaces: `product.*` (141), `trade.data.*` (32), `fulfillment.*` (47), `reverse.*` (155), `order.*` (12). Source: `09-evidence/class-index/tokopedia-seller.txt`.
- **Corrected:** `reverse.data.ReverseSubmitDetail` was reported "unparseable"; re-parse confirmed valid JSON (16 fields, 9 methods). The cause was a summarizer BOM-handling issue, not a failed inspection.
- **Updated:** wishlist decision INVESTIGATE → ADAPT after confirming `WishListFragment` (×2) and Lynx wishlist classes in Tokopedia Buyer.
- **Security note:** credential-like identifiers (`access_key`, `client_key`, `secret_key`) appear as string names in TKP-SELLER DEX. No values were read or stored (E-SEC-001).

---

## 9. Original Artifact Integrity

Re-hashed all four originals at end of session; SHA-256 values match `09-evidence/sha256-original-xapk.txt` exactly. No original file was modified, renamed, or replaced. Verification script: `09-evidence/tools/verify-originals.ps1`.

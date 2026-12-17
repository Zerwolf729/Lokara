# Application Architecture — Recon Structural Analysis

**Research Phase:** PHASE-05 (starting) — Application Architecture  
**Date:** 2026-12-15  
**Evidence:** `09-evidence/class-index/*.txt`, `09-evidence/class-index/namespace-stats.json`, `09-evidence/class-index/feature-matches.json`, package manifests in `09-evidence/raw/<ref>/android-package.json`  
**Scope:** Structural analysis of class namespaces, third-party modules, and framework indicators. This is not full architecture recovery (no call graph or runtime).

---

## 1. Verified Data Sources

Class indexes were built directly from the DEX string tables of each base APK. Counts include all declared classes (including generated and synthetic classes), so they are structural inventory counts, not behavioral facts.

| Ref | Package | Version | Classes in DEX | Manifest-reported class_count |
|---|---|---|---|---|
| SHP-BUYER | com.shopee.id | 3.87.12 | 108,188 | 64,079 |
| SHP-SELLER | com.shopee.shopeeseller | 3.62.74 | 109,158 | 55,805 |
| TKP-BUYER | com.tokopedia.tkpd | 45.4.5 | 288,006 | 255,903 |
| TKP-SELLER | com.tiktokshop.seller | 11.3.1 | 69,032 | 31,201 |

The difference reflects extraction over all `classes*.dex` versus the manifest-reported limit of REA's JADX output. Both counts are structural; neither is a claim about runtime code paths.

**Key module indicators (Shopee Buyer):**
- `com.shopee.app` (26,086 classes) — first-party UI/business code.
- `com.shopee.sz` (15,082) — shared commercial/SDK modules.
- `com.shopee.leego` (3,495) — conditional/feature modules.
- `com.shopee.luban` (3,354) — image compression.
- `com.shopee.bke` (3,204) — background/service modules.
- `com.shopee.chat` (1,794), `com.shopee.react` (1,037), `com.shopee.protocol` (1,611) — chat, React Native bridge, protocol/actions.
- `com.shopee.shopeepaysdk` / `com.shopeepay` — in-app payment SDK.
- `com.shopee.live` (601) — live commerce/livestream.
- Third-party: `com.google.firebase`, `org.chromium`, `io.reactivex`, `com.facebook.react`, `com.facebook.shopee`.

**Key module indicators (Tokopedia Buyer):**
- `com.ss.android` (43,956) — ByteDance/TikTok application core.
- `com.bytedance.android` (14,837) — ByteDance platform modules.
- `com.bytedance.lynx`, `com.lynx` — ByteDance's Lynx hybrid rendering.
- `com.tokopedia` (2,583) — Tokopedia-specific feature code.
- `com.tokopedia.settings` — security/account settings.
- `tikcast.api` (1,678) / `webcast.api` (2,394) — TikTok API client layers.
- `kotlin.jvm` (1,748) — Kotlin runtime.
- Third-party: `com.appsflyer`, `com.bytedance.ies`, `com.ss.bytertc`, `com.bumptech.glide`.

**Key module indicators (Tokopedia Seller):**
- `com.tiktokshop.seller` (7,233) — seller application code.
- `seller.data`, `im.cs` — data/chat internal namespaces.
- `com.bytedance`, `com.ss`, `com.google`, `com.lynx`, `androidx.camera`.

---

## 2. Technology Indicators per Reference

| Indicator | SHP-BUYER | SHP-SELLER | TKP-BUYER | TKP-SELLER |
|---|---|---|---|---|
| Native Android (Java/Kotlin + C++) | YES (DEX + native libs) | YES | YES | YES |
| React Native (Hermes) | YES (`com.facebook.react`, `com.shopee.react`) | YES | no | no |
| ByteDance/TikTok code base (`com.ss.android`, `com.bytedance`) | partial (Google APIs) | partial | yes (dominant) | yes |
| Lynx hybrid (`com.lynx`) | no | no | yes (`com.bytedance.lynx`) | yes |
| Kotlin (`kotlin.jvm`) | indirect via Gradle artifacts | indirect | yes | yes |
| Flutter | no | no | no | no |
| Unity | no | no | no | no |

**Inference:** Shopee Buyer/Seller are native Android apps with embedded React Native surfaces. Tokopedia Buyer/Seller are built on the ByteDance/TikTok stack (Kotlin + native + Lynx/React-Native-style modules). This matches the manifest and library findings, but is an INFERENCE from class names — runtime behavior is NOT_TESTED.

---

## 3. Feature-Distribution Matrix (DEX class counts by keyword)

From `feature-matches.json` (group match counts; a class may match multiple groups).

| Group | SHP-BUYER | SHP-SELLER | TKP-BUYER | TKP-SELLER |
|---|---|---|---|---|
| cart | 139 | 113 | 144 | 0 |
| checkout | 49 | 49 | 304 | 0 |
| order | 633 | 647 | 109 | 104 |
| payment | 38 | 30 | 715 | 109 |
| wallet | 205 | 215 | 840 | 12 |
| shipping | 389 | 184 | 227 | 149 |
| address | 71 | 66 | 440 | 174 |
| wishlist | 0 | 0 | 325 | 4 |
| review | 726 | 592 | 1,056 | 205 |
| voucher | 116 | 114 | 406 | 48 |
| promotion | 119 | 106 | 617 | 51 |
| search | 299 | 11,354 | 3,554 | 286 |
| category | 61 | 63 | 201 | 144 |
| product | 556 | 555 | 694 | 268 |
| variant | 210 | 148 | 378 | 27 |
| inventory | 42 | 38 | 25 | 35 |
| seller | 762 | 842 | 33 | 8,889 |
| store | 1,667 | 1,526 | 71 | 422 |
| refund | 111 | 101 | 43 | 18 |
| notification | 2,110 | 1,656 | 262 | 218 |
| chat | 12,882 | 13,352 | 2,687 | 2,409 |
| auth | 4,489 | 3,734 | 1,855 | 789 |
| live | 2,314 | 1,671 | 16,927 | 524 |
| analytics | 165 | 196 | 662 | 24 |

**Interpretations:**
- **Seller vs Buyer:** Tokopedia Seller has by far the largest `seller` class set (8,889) and a strong `live` presence (524) — consistent with a seller/live-seller tool.
- **Tokopedia Buyer `live` (16,927):** This likely matches broad keyword `live` in class names (live/audio/video content, not necessarily "live commerce"). Verify before using for commerce conclusions.
- **Shopee `chat` / `search` huge counts:** Shopee embeds heavy chat SDKs and search surfaces. The seller `search` count (11,354) suggests an internal search/merchant-tool surface; verify before product decisions.
- **TKP-BUYER `wishlist` (325) with SHP-BUYER 0:** In the Shopee DEX index, wishlist classes may be named differently (e.g., "favorite"/"collect"). Absence here is NOT proof of feature absence — see limitations.

**Limitations:** Keyword matching is string-based on class names. It is not proof of user-visible features or runtime behavior. Rename/abbreviation in obfuscated code is possible. Do not treat these counts as feature discovery without activity/manifest corroboration.

---

## 4. Architecture Observations for Lokara

1. **Narrow, single-responsibility modules:** Both app families ship separate namespaces for order states, cart, payments, address, chat, and notification. This supports a modular architecture for Lokara (feature modules or clean layers).
2. **Hybrid/SDK-heavy stacks:** Shopee uses React Native bridge classes; Tokopedia uses Lynx/ByteDance integration. Lokara avoids this by using Flutter/Supabase and will not replicate third-party UI engines.
3. **Kotlin presence:** Tokopedia apps include `kotlin.jvm` and `kotlin.jvm.internal` classes, indicating Kotlin source; Shopee DEX contains AndroidX/React Native core, so language inference is mixed across targets.
4. **DEX→class count:** Total DEX classes exceed REA's manifest-reported counts. Future deep analysis should use the DEX-derived indexes as the authoritative inventory.

**Confidence:** VERIFIED for DEX counts and namespace sizes; INFERRED for framework/stack characterization. NOT_TESTED for runtime behavior and actual navigation/UI.

---

## 5. Outstanding Questions

1. Which of Shopee's React Native modules are user-facing vs internal bridges? (Requires class/method trace or runtime capture.)
2. Is Tokopedia Buyer's huge `live` keyword count real live-commerce or content/audio/video? (Needs targeted search, e.g., `.*live.*activity` / `.*live.*commerce`.)
3. Do any seller apps expose product creation/order fulfillment classes explicitly in their own namespace? (Search TKP-SELLER for `product|order|inventory` beyond generic SDK matches.)
4. How much of the ByteDance/TikTok surface is Tokopedia-branded vs inherited TikTok commerce code?

---

## 6. Evidence Locations

- Class indexes: `09-evidence/class-index/shopee-buyer.txt`, `shopee-seller.txt`, `tokopedia-buyer.txt`, `tokopedia-seller.txt`
- Feature matches: `09-evidence/class-index/feature-matches.json`
- Namespace stats: `09-evidence/class-index/namespace-stats.json`
- Raw manifest/signature Evidence: `09-evidence/raw/<ref>/android-package.json`, `apk-signature.json`
- Tools: `09-evidence/tools/build-class-index.mjs`, `feature-matrix.mjs`, `namespace-stats.mjs`

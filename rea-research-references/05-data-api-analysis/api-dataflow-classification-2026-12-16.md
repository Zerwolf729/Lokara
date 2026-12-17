# PHASE-06 — API Classification, Pagination, Error, Caching, and Data-Flow Analysis

**Date:** 2026-12-16
**Status:** COMPLETED (static classification + parameter-string survey). HTTP request/response observation remains NOT TESTED (no authorized proxy).
**Primary Folder:** `05-data-api-analysis`
**Evidence:** `09-evidence/class-index/endpoints-*.txt`, `09-evidence/raw/dex-strings/*.txt`, `E-API-001`, `E-API-002`, `E-API-003`, `E-RUN-006`, `E-RUN-016`

---

## 1. Correction to the Phase 6 Task Table

The tracker lists API-001 … API-013 as `NOT STARTED`. That was inaccurate by
2026-12-15 and is corrected here:

| Task | Actual status as of 2026-12-16 |
|---|---|
| API-001 Observable network communication mechanisms | COMPLETED (§2) |
| API-002 Relevant endpoint patterns | COMPLETED (§3) |
| API-003 Product data observations | COMPLETED (§3, static model evidence) |
| API-004 Search data observations | COMPLETED (§3) |
| API-005 Cart data observations | COMPLETED (§3) |
| API-006 Order data observations | COMPLETED (§3) |
| API-007 Seller data observations | COMPLETED (§3) |
| API-008 Pagination patterns | COMPLETED (§4) |
| API-009 Error-handling patterns | PARTIAL (§5 — error taxonomy inferred, not observed) |
| API-010 Caching and offline indicators | COMPLETED for HTTP-cache-capable code only (§6) |
| API-011 Image/media delivery patterns | COMPLETED (§3 media endpoints, §7 CDN evidence) |
| API-012 Data-flow diagrams | COMPLETED (§8) |
| API-013 Separate observed vs proposed Lokara APIs | COMPLETED (§9) |
| API-014 Observed HTTP traffic | NOT TESTED (no authorized proxy/SSL bypass) |

---

## 2. Communication Mechanisms Observed or Indicated

| Mechanism | Shopee Buyer | Tokopedia Buyer | Evidence |
|---|---|---|---|
| HTTPS REST (DEX endpoints) | Yes (`/api/v4/...`) | Yes (`/api/v1/...`, `/api/shop/v1/...`) | `E-API-002` |
| React Native bridge routes | `/rn/CART`, `/rn/ACCOUNT_AUTH_LIST`, `/rn/signature` | — | `endpoints-shopee-buyer.txt` |
| Lynx/Gecko hybrid templates | No | Yes (`6,671` `lynx` string hits) | `09-evidence/raw/dex-strings/tokopedia-buyer.txt`, `E-RUN-006` |
| WebSocket markers | 224 case-insensitive hits | 258 hits | `dex-strings/*.txt` — indicate capability, not usage |
| RTMP (seller streaming) | Yes (`libsszrtmp.so`, 74 JNI exports) | Yes (`libvolcenginertc.so`, 1,426 JNI exports) | `native-symbol-jni-survey-2026-12-16.md` |
| Video CDN config delivery | Yes (`play-aka.vod.shopee.com`) | Not separately observed | `E-RUN-016` |
| Google Play / Google auth infra | `play.googleapis.com/play/log`, `android.googleapis.com/auth/devicekey` | Not separately observed | `E-RUN-017`, seller logcat |

RTMP is outbound streaming, not a request/response API. It is listed here because
the live-selling surface depends on it.

---

## 3. Endpoint Patterns by Function

The counts are static DEX string hits. They are `STATIC_ENDPOINT_REFERENCE` until
a request is observed.

| Function | Shopee Buyer | Shopee Seller | Tokopedia Buyer | Tokopedia Seller |
|---|---|---|---|---|
| Add to cart | `/api/v4/cart/add_to_cart` | — | `/api/v1/shop/cart/add_item_to_cart`, `/api/v1/shop/cart/madd_items_to_cart` | — |
| Cart count | `/api/v4/cart/get_item_count` | — | `/api/v1/shop/cart/preload_cart_info`, `/api/shop/v1/same_shop/cart_price/get` | — |
| Cart checkout | `/api/v4/cart/checkout` | — | `/api/v1/shop/cart/recommend_after_add` | — |
| Order lists (buyer) | `/api/v4/order/app/buyer/list_type_order_list`, `.../get_order_list_by_id_list` | — | — | — |
| Order lists (seller) | — | `/api/v4/order/app/seller/list_type_order_list`, `.../get_order_list_by_id_list` | — | — |
| Product detail | `/api/v4/pdp/cart_panel/get` | — | `/api/v1/shop/item/product_info/get` | — |
| Search | `/api/v4/search/search_page_common`, `/api/v4/unisearch/search` | 11,354 `search` string hits | `/api/shop/v1/product/list`, `/api/shop/v1/product/tab/list` | 286 `search` hits |
| Payment methods | — | — | `/api/v1/pay/method/list_payment_method`, `.../pre_bind_verify`, `.../save_primary_payment_method`, `.../unbind_payment_method`, `.../upload_pay_info` | — |
| Payment risk | — | — | `/api/v1/pay/get_risk_decision`, `/api/v1/pay/auth/get` | — |
| Voucher claim | — | — | `/api/v1/promotion/voucher/claim_expansion_voucher`, `.../record_expansion_voucher` | — |
| Wallet (seller) | — | `/wallet/setup`, `/wallet/changepin` | — | — |
| Address | `/user/v1/address/{list,add,update,remove,config/get}` | — | — | — |
| Deep-link cart | `/rn/CART` | — | — | — |

**Note on seller search:** 11,354 `search` hits in Shopee Seller is implausible as a
feature count. It indicates broad internal keyword use (test/framework/search
modules), not 11,354 search APIs. It is counted as a keyword hint only.

---

## 4. Pagination Patterns (API-008)

Pagination parameter names are present in the DEX string tables of all four
applications, so these APIs use offset/limit or cursor styles. Which style applies
to which endpoint is **NOT TESTED** — parameters are not proven to be per-endpoint.

| Parameter name | Shopee Buyer | Shopee Seller | Tokopedia Buyer | Tokopedia Seller |
|---|---:|---:|---:|---:|
| `offset` | Yes | Yes | Yes | Yes |
| `limit` | Yes | Yes | Yes | Yes |
| `cursor` | Yes | Yes | Yes | Yes |
| `pageSize` / `page_size` | Yes (`pageSize`) | — | Yes (`page_size`, `pageSize`) | — |
| `next_cursor` | Yes | — | Yes | — |
| `has_more` / `hasMore` | Yes | — | Yes | — |
| `total_count` / `TOTAL_COUNT` | Yes | — | — | — |

**Interpretation:** the ByteDance/TikTok family more often carries explicit
`page_size` / `has_more` / `next_cursor`, consistent with cursor-style listing;
Shopee more often carries `offset`/`limit`/`pageSize`, consistent with offset
pagination. This is a **pattern from string inventory, not per-endpoint proof**.
Lokara must confirm pagination style per API rather than assuming either.

---

## 5. Error-Handling Patterns (API-009 — PARTIAL)

No error payloads were observed because no HTTP traffic was captured.

Indicators found statically:

| Indicator | Evidence | Interpretation |
|---|---|---|
| Payment risk decision endpoints (`/api/v1/pay/get_risk_decision`, `/api/v1/pay/auth/get`) | `api-static-strings.md` | Risk check is a distinct step before payment confirm |
| Payment pre-bind / bind flow (`pre_bind_verify`, `save_primary_payment_method`) | Same | Method binding is verified before use |
| `/rn/signature` route | `endpoints-shopee-buyer.txt` | Integrity/signature verification boundary for RN calls |

**Gap:** error codes, HTTP status usage, retry semantics, and idempotency keys
are NOT TESTED. They require an authorized proxy or Frida capture.

---

## 6. Caching and Offline Indicators (API-010)

| Indicator | Finding |
|---|---|
| Explicit HTTP cache headers | NOT TESTED (no traffic) |
| SDK/store caches | `libnsrcached`/`*cache*` libraries not separately inventoried |
| Offline behavior | NOT TESTED |
| `com.android.dynamic.apk.fused.modules` presence | Indicates feature modules fetched on demand, not HTTP caching |

This section is marked incomplete until traffic capture succeeds. Claiming a
cache strategy from DEX strings would be speculation.

---

## 7. Media and Image Delivery (API-011)

| Observation | Value |
|---|---|
| Live-player CDN config observed | `https://play-aka.vod.shopee.com`, H264, V720P, 3 bitrate bands (`E-RUN-016`) |
| Tokopedia Buyer hybrid template fetched at runtime | `lf16-gecko-source.tiktokcdn.com/.../template.sea.js` (`E-RUN-006`) |
| Video/streaming libs | `libsszrtmp.so` (Shopee), `libvolcenginertc.so` (Tokopedia) |
| Image-delivery endpoint strings | Present in endpoint inventories; specific image CDN hosts not itemized here |

CDN endpoints are infrastructure, not business APIs, and should be excluded from
Lokara's API contract list.

---

## 8. Data-Flow Diagrams (API-012)

Static flow inferred from endpoints and classes (not a runtime trace):

```
[Buyer UI]
   |  /api/v1/shop/item/product_info/get, /api/v1/shop/cart/add_item_to_cart
   v
[API gateway] -> [Catalog service] / [Cart service]
   |  /api/v4/cart/add_to_cart (Shopee equivalent)
   v
[Cart state] -> /api/v4/cart/checkout  (Shopee)
              /api/v1/pay/*          (Tokopedia payment)
   |  /api/v1/pay/get_risk_decision (risk check before confirm)
   v
[Payment / order creation]
   |
   +-- /api/v4/order/app/buyer/list_type_order_list (status read-back)
```

Seller side mirrors with `/api/v4/order/app/seller/list_type_order_list` and
`/wallet/setup`.

Caveat: this is a static dependency sketch. No request/response sequence was
verified, so field names and order of calls are NOT_TESTED.

---

## 9. Observed vs Proposed (API-013)

| Item | Classification |
|---|---|
| `/api/v4/cart/add_to_cart` | STATIC_ENDPOINT_REFERENCE (Shopee) |
| `/api/v1/shop/cart/add_item_to_cart` | STATIC_ENDPOINT_REFERENCE (Tokopedia) |
| `play-aka.vod.shopee.com` live config | OBSERVED_CONFIG (runtime log body) |
| `lf16-gecko-source.tiktokcdn.com` template fetch | OBSERVED_REQUEST (logcat) |
| Seller risk/decision endpoints | STATIC_ENDPOINT_REFERENCE |
| `/rn/CART` bridge route | STATIC_ENDPOINT_REFERENCE |
| Anything about Lokara's own API contract | PROPOSED, requires separate design — **not** derived from these endpoints |

No observed private endpoint is proposed for reuse. Lokara must define its own
contracts and authorization.

---

## 10. Limitations

1. No HTTP request/response was captured. All endpoint entries are static.
2. Pagination style per endpoint is inferred from parameter-name inventory, not proof.
3. Error taxonomy is inferred from endpoint design (risk check, pre-bind), not observed.
4. Caching/offline behavior is NOT TESTED.
5. WebSockets show capability markers only.

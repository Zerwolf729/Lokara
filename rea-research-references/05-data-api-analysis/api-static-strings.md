# API, Network, and Data-Flow Analysis — Shopee and Tokopedia (Consolidated, PHASE-06)

**Research Phase:** PHASE-06  
**Date:** 2026-12-15  
**Evidence:**
- `09-evidence/class-index/endpoints-{shopee-buyer,shopee-seller,tokopedia-buyer,tokopedia-seller}.txt`
- `09-evidence/raw/dex-strings/*.txt`
- Model class inspection: `09-evidence/raw/tokopedia-seller/classes/*.json`

**Status:** OBSERVED static strings. No traffic captured. No endpoint called.

---

## 1. What Is Static Evidence

Endpoint-like strings are extracted from the DEX string table of each base APK. They are static constants and templates. Presence does not prove liveness, versioning, or parameter shapes. Endpoint path counts: Shopee Buyer 818, Shopee Seller 705, Tokopedia Buyer 1,263, Tokopedia Seller 707.

---

## 2. Shopee Endpoints

The Shopee buyer and seller APKs share a common marketplace API surface (`/api/v4/...`), which is consistent with a shared platform. The clearest cart/order flows:

| Function | Endpoint (static) |
|---|---|
| Add to cart | `/api/v4/cart/add_to_cart` |
| Cart item count | `/api/v4/cart/get_item_count` |
| Cart checkout | `/api/v4/cart/checkout` |
| Shop order retrieval | `/api/v4/cart/get_shop_order` |
| Buyer order lists | `/api/v4/order/app/buyer/list_type_order_list`, `/api/v4/order/app/buyer/get_order_list_by_id_list` |
| Seller order lists | `/api/v4/order/app/seller/list_type_order_list`, `/api/v4/order/app/seller/get_order_list_by_id_list` |
| Product detail cart panel | `/api/v4/pdp/cart_panel/get` |
| Search | `/api/v4/search/search_page_common`, `/api/v4/unisearch/search` |
| Address list/add/update/remove | `/user/v1/address/{list,add,update,remove,config/get}` |
| Wallet (seller) | `/wallet/setup`, `/wallet/changepin` |
| Deep-link cart route | `/rn/CART` (bridge) |

**Observations:** Shopee exposes separate buyer and seller order list endpoints on the same API version, and cart operations center on `add_to_cart`, `get_item_count`, and `checkout`. Address operations are grouped on `/user/v1/address`. Wallet has setup and PIN-change endpoints.

---

## 3. Tokopedia Buyer Endpoints

Tokopedia buyer uses a TikTok Shop (ByteDance) request surface plus Tokopedia-specific store/cart endpoints.

| Function | Endpoint (static) |
|---|---|
| Add one item to cart | `/api/v1/shop/cart/add_item_to_cart` |
| Add multiple items | `/api/v1/shop/cart/madd_items_to_cart` |
| Preload cart | `/api/v1/shop/cart/preload_cart_info` |
| Recommend after add | `/api/v1/shop/cart/recommend_after_add` |
| Cart price (same shop) | `/api/shop/v1/same_shop/cart_price/get` |
| Product list | `/api/shop/v1/product/list`, `/api/shop/v1/product/tab/list` |
| Showcase (store) | `/api/showcase/v1/product/list`, `/api/showcase/v1/product/tab/list` |
| Product info | `/api/v1/shop/item/product_info/get` |
| Mega-sale products | `/api/shop/v1/mega_sale/product/list` |
| Payment methods | `/api/v1/pay/method/list_payment_method` |
| Payment bind/unbind | `/api/v1/pay/pre_bind_verify`, `/api/v1/pay/save_primary_payment_method`, `/api/v1/pay/unbind_payment_method`, `/api/v1/pay/upload_pay_info` |
| Payment risk | `/api/v1/pay/get_risk_decision`, `/api/v1/pay/auth/get` |
| Voucher claim | `/api/v1/promotion/voucher/claim_expansion_voucher`, `/api/v1/promotion/voucher/record_expansion_voucher` |
| Promotion task | `/api/v1/promotion_task/claim` |
| Order attribute report | `/api/trade/order/report_order_attribute` |
| Order refund coupon | `/api/v1/reverse/coupon_system_cancel_order` |
| Logistics | `/api/v1/logistics/district/search`, `/api/v1/logistics/get_pudo_address` |
| Address | `/address/list`, `/address/edit`, `/address/map_detail`, `/address/map_detail_full_screen` |

**Observations:** The buyer cart API is separate from Shopee's; it has batch add (madd), preload, and post-add recommendation. Payment includes method binding, risk decision, and pre-bind verification. Logistics has district search and PUDO (pick-up/drop-off) address lookup.

---

## 4. Tokopedia Seller Endpoints

See `05-data-api-analysis/api-static-strings-tiktok-seller.md` for the full breakdown. Summary:

- Product: `local/product/create|edit|get`, `local/product/skus/list`, `products/activate|deactivate`, `sku/price/stocks/update`, `audit/product/get`, `category/bind_info/get`, `child_categories/list`, `product_creation/preload`.
- Trade: `trade/orders/get|list|order_index/list|order_lines/list|order_service_status/get|pick_up_conf|shipment_patterns|tag|download|export|refund|refund_preview|rts|confirm_rts|verify_rts`.
- Reverse: `reverse/orders/get|list`, `reverse/orders/actions/{delay_receiving,return_apply_accept,return_apply_reject,return_parcel_accept,return_parcel_reject}`.
- Fulfillment: `fulfillment/logistic_detail/list`, `fulfillment/shipping/options`, `fulfillment/shipping_doc/generate`, `logistics/district/list`, `logistics/logistics_service/get_subscribable_service`.
- Tokopedia-specific: `/api/app/seller/toko/consolidation/product_merge/query`, `/api/app/seller/onboard/order/get`.

---

## 5. Cross-App Comparison

| Aspect | Shopee | Tokopedia/TikTok Shop |
|---|---|---|
| API prefix style | `/api/v4/...`, `/user/v1/...` | `/api/v1/...`, `/api/app/...` |
| Cart model | `add_to_cart`, `get_item_count`, `checkout` | `add_item_to_cart`, `madd_items_to_cart`, `preload_cart_info`, `recommend_after_add` |
| Order endpoints | Separate buyer/seller order list | `trade/orders/*` seller; order report buyer |
| Payment | Wallet endpoints, Google payment proxy | Payment method binding, risk decision, PUDO |
| Returns | Order return status in chat namespace | `reverse/orders/*` with explicit actions |
| Fulfillment docs | Not in static strings sample | `fulfillment/shipping_doc/generate` |
| Address | `/user/v1/address/*` | `/address/*`, `logistics/district/search` |

---

## 6. Confidence and Limitations

- **OBSERVED:** endpoint strings and path counts.
- **INFERRED:** function mapping to endpoints by naming.
- **NOT_TESTED:** HTTP methods, auth headers, payloads, response codes, rate limits, and which endpoints are live in Indonesia.
- **UNKNOWN:** whether path strings are used by a given product region, or are legacy/dead code.

**Lokara relevance:** Reference endpoints confirm the functional surface Lokara must implement server-side (cart add/count, checkout, order list/detail, address CRUD, payment method binding, refund/return actions, fulfillment/shipping options). Paths, protocols, and payloads are NOT to be copied. Lokara should design Supabase Edge Function / Postgres RPC contracts with server-side authorization and role checks.

---

## 7. Verification Notes

Endpoint extraction derived from the same DEX files used for class indexes (E-NAT-001). No original APK was modified. All raw strings remain under `09-evidence/raw/dex-strings/`.

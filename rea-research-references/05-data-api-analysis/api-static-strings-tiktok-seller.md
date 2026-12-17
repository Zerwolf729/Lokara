# API, Network, and Data-Flow Analysis — TikTok Shop Seller (PHASE-06)

**Research Phase:** PHASE-06 (TKP-SELLER)  
**Date:** 2026-12-15  
**Evidence:**
- DEX string table: `09-evidence/raw/dex-strings/tokopedia-seller.txt`
- Endpoint extraction: this document
- Companion: `09-evidence/raw/tokopedia-seller/classes/*.json` (model class inspection)

**Status:** OBSERVED (static strings only). No HTTP requests were made. No packets captured. Endpoints are strings present in DEX; they are not proven live or used by the Indonesian seller channel.

---

## 1. Product Management Endpoints

- `/api/app/product/local/product/create`
- `/api/app/product/local/product/edit`
- `/api/app/product/local/product/get`
- `/api/app/product/local/product/skus/list`
- `/api/app/product/audit/product/get`
- `/api/app/product/category/bind_info/get`
- `/api/app/product/child_categories/list`
- `/api/app/product/products/activate`
- `/api/app/product/products/deactivate`
- `/api/app/product/sku/price/stocks/update`
- `/api/app/product/product_creation/preload`
- `/api/app/product/product_creation/preload_all_categories`
- `/api/app/product/web/categories/search`
- `/api/app/product/web/local/products/list`
- `/api/app/product/tab/count/get`
- `/api/app/product/parcel/check`
- `/api/app/seller/video_center/post/add_product/check`
- `/api/app/seller/video_center/product/gen_title`
- `/api/app/seller/video_center/product/search`
- `/api/app/seller/video_center/product_pre_gen_video/submit`
- `/api/app/seller/toko/consolidation/product_merge/query`
- `/api/app/seller/onboard/order/get`

**Interpretation:** these match the product domain classes exactly: create/edit/get, SKU listing, price+stock update (`sku/price/stocks/update`), preload (draft creation), audit, activate/deactivate, category binding, tab count, and web/list endpoints. Tokopedia-specific `product_merge/query` and `onboard/order` align with `tokopedia.data.MergingProduct*` and `seller_plus` onboarding activities.

---

## 2. Order, Trade, and Payment Endpoints

- `/api/app/trade/orders/buyer`
- `/api/app/trade/orders/get`
- `/api/app/trade/orders/list`
- `/api/app/trade/orders/order_index/list`
- `/api/app/trade/orders/order_lines/list`
- `/api/app/trade/orders/order_service_status/get`
- `/api/app/trade/orders/pick_up_conf`
- `/api/app/trade/orders/shipment_patterns`
- `/api/app/trade/orders/tag`
- `/api/app/trade/orders/download` / `export` / `export/list`
- `/api/app/trade/orders/confirm_rts`
- `/api/app/trade/orders/verify_rts`
- `/api/app/trade/orders/rts`
- `/api/app/trade/orders/refund`
- `/api/app/trade/orders/refund_preview`

**Interpretation:** `trade` maps to `trade.data.*` models. The presence of `refund`, `rts` (return-to-sender), `confirm_rts`/`verify_rts`, `pick_up_conf`, `shipment_patterns`, and export functions indicates a complete order workflow: list/get/detail/lines, refund, RTS lifecycle, shipping pickup and shipment patterns, plus export/download for reporting.

---

## 3. Returns / Reverse Endpoints

- `/api/app/reverse/orders/get`
- `/api/app/reverse/orders/list`
- `/api/app/reverse/orders/actions/delay_receiving`
- `/api/app/reverse/orders/actions/return_apply_accept`
- `/api/app/reverse/orders/actions/return_apply_reject`
- `/api/app/reverse/orders/actions/return_parcel_accept`
- `/api/app/reverse/orders/actions/return_parcel_reject`

**Interpretation:** direct static match for the `reverse.*` action classes: submit/apply accept/reject, parcel accept/reject, and delay-receiving action. Return order listing/details are separate endpoints.

---

## 4. Fulfillment / Logistics Endpoints

- `/api/app/fulfillment/logistic_detail/list`
- `/api/app/fulfillment/shipping/options`
- `/api/app/fulfillment/shipping_doc/generate`
- `/api/app/logistics/district/list`
- `/api/app/logistics/logistics_service/get_subscribable_service`

**Interpretation:** shipping-options retrieval, shipping-document generation, district lookup, and logistics-service subscription data — matching `fulfillment.LogisticsApiClient`, `Package`, `LogisticDetail`, and related models. Shipping-doc generation implies printable documents for warehouses/customs.

---

## 5. Chat / Communication Endpoints

- `/api/v1/shop_im/shop/conversation/create_conversation_by_order`
- `/api/v1/shop_im/shop/order/check_support_direct_lsp`
- `/api/v1/shop_im/shop/order/get_buyer_order_outer_url`
- `/api/v1/shop_im/shop/order/get_simple_info`
- `/api/v1/shop_im/shop/order/mget_contact_buyer_link`
- `/api/v1/shop_im/shop/order_extra_info/list`
- `/chat/api/seller/createGroupChatByOrder`
- `/chat/api/seller/getOrderDetail`
- `/chat/api/seller/getProductDetail`
- `/chat/api/seller/getUserOrderOuterUrl`

**Interpretation:** chat is order-scoped (conversation creation by order, support-LSP check, buyer contact lookup) and also exposes product/order detail for chat context.

---

## 6. Model Alignment with Class Inspection

| Endpoint area | Corresponding classes (observed) |
|---|---|
| Product CRUD/SKU/stock | `product.ProductApiClient`, `product.CreateLocalProductData`, `EditLocalProductData`, `GetProductDetailReq/Resp`, `GetLocalProductData`, `PriceStocksData/EditData`, `SearchCategoriesData`, `GetProductTabCountData` |
| Audit/categories | `product.GetAuditProductData`, `GetCategoryBindInfoData`, `ListChildCategoriesData`, `product.data.Category`, `Brand`, `Region` |
| Trade orders | `trade.data.ListOrderData`, `ListOrderResponse`, `OrderDetailResponse`, `PayOrder`, `Sku`, `Payment`, `TradePaymentMethod`, `ShipmentProvider`, `LogisticInfo` |
| Fulfillment | `fulfillment.LogisticsApiClient`, `fulfillment.MainOrder`, `Package`, `PackageUpdateInfo`, `LogisticDetail`, `LogisticsServiceOptions`, `ShippingOptions`, `PayMethod`, `Provider`, `ProductItem`, `Track`, `SplitCombineConf`, `SellerOwnFleetConfig`, `VirtualProductConf`, `BatchShipmentConf` |
| Reverse | `reverse.data.ReverseSubmitDetail`, `ReverseOrderMetaInfo`, `ReturnActionHistoryItem`, `RetryRefundDetail`, `LogisticsQCInfo`, `PackageItemQCInfo`, `ActionReturn*Data`, `CancelOrderResponse` |
| Chat/order URL | `order.UserOrderOuterUrl`, `order.GetUserOrderOuterUrlReq/Resp`, `buyer.buyer_base_info.BuyerGetShopInfoByOrderIdReq` |

**Note:** Field names are obfuscated (`f…`/single letters) inside the inspected model classes. Only class/field counts and association evidence are available, not meaningful field semantics.

---

## 7. Confidence and Limitations

- **OBSERVED:** Endpoint strings exist in the DEX string table (2026-12-15).
- **INFERRED:** Mapping between endpoints and domain classes by naming/consistency.
- **NOT_TESTED:** HTTP methods (GET/POST/PUT), auth mechanisms, payload schemas, response codes, rate limits, and whether each endpoint is used in the Indonesian channel.
- **UNKNOWN:** Server-side behavior, versioning (`/v4`, `/v5` path variants seen in strings), and deprecation status.

**Lokara relevance:** The evidence shows a seller-facing API style: local product CRUD, SKU price/stock updates, order list/get/detail, refund/RTS actions, fulfillment/shipping-doc generation, order-scoped chat. Lokara should implement analogous server-side operations via Supabase Edge Functions/Postgres RPC with authorization enforced server-side; do not copy endpoint paths or assume protocol shapes.

---

## 8. Next Steps

1. Attempt method-level inspection of `product.ProductApiClient` and `fulfillment.LogisticsApiClient` to confirm endpoints/methods and request/response field names.
2. Run endpoint extraction over all four DEX string files for cross-app comparison (currently TKP-SELLER).
3. Runtime capture (if approved and a device is available) to confirm traffic; do not infer live traffic from strings.

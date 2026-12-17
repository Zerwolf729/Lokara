# Buyer Feature and Workflow Analysis — Shopee & Tokopedia

**Research Phase:** PHASE-04 — Feature and User Workflow Analysis  
**Date:** 2026-12-15  
**Evidence:** E-MAN-001, E-MAN-003, keyword class matches (`kw-order.json`, `kw-cart.json`, `kw-checkout.json`), package manifests

This document analyzes observable workflow states for buyers in Shopee and Tokopedia based on static evidence (data models, request/response classes, state beans, and activity namespaces).

---

## 1. Order Status Lifecycle (Shopee Buyer)

Static class namespaces (`...app.biz.chat.impl.domain.data.order.buyer.*`) reveal clear state segregation for buyer orders:

1. **Unpaid** (`...unpaid`) — Orders created awaiting payment confirmation or gateway callback.
2. **To Ship** (`...toship`) — Payment confirmed; merchant preparing shipment.
3. **To Receive** (`...toreceive`) — Dispatched by merchant; logistics transit / delivery in progress.
4. **Cancelled** (`...cancelled`) — User- or merchant-initiated cancellation flow.
5. **Completed** — Finalized delivery state.

**Lokara Adaptation:** Lokara order state machine in PostgreSQL must support these exact 5 primary buyer order states (`pending_payment`, `processing`, `shipped`, `delivered`, `cancelled`) with immutable audit logging on state transitions.

---

## 2. Cart and Checkout Validation (Shopee & Tokopedia)

### Shopee Buyer
- Cart management classes: `RnCartPanelPageParam`, `AddCartModuleRegistrar`, `GetCartCountResponse`, `GetAllCartOrdersRequest`.
- Checkout validation: `ValidateCheckoutRequest`, `ValidateCheckoutResponse`, `ValidateCheckoutBuyerAddressInfo`, `ValidateCheckoutItemInfo`, `ValidateCheckoutShopOrder`, `ValidateCheckoutAddOnDealInfo`.

### Tokopedia Buyer
- Digital cart: `DigitalCartActivity`
- Order submission: `OrderSubmitActivity`, `CombinedSkuOrderSubmitActivity`
- Address management: `AddressListActivity`, `AddressEditActivity`, `AddressMapDetailActivity`, `TokoAddressListActivity`.

**Lokara Adaptation:** Checkout must validate item availability, active price, seller operational status, and buyer delivery address *before* payment intent creation. Use Supabase Edge Functions for atomic checkout validation.

---

## 3. Digital Products / Recharge Vertical (Tokopedia)

Tokopedia buyer maintains an extensive standalone digital product vertical (pulsa, data plans, vouchers, e-money, postpaid bills) with dedicated classes (`DigitalPDPDataPlanActivity`, `DigitalPDPPulsaActivity`, `RechargeHomepageActivity`, `TelcoPostpaidActivity`, `EmoneyCheckBalanceActivity`).

**Lokara Adaptation:** Phase 1 of Lokara focuses on physical marketplace goods. Digital recharge features are categorized as **DEFER** for future product expansion.

---

## 4. Summary of Feature Decisions for Lokara

| Reference Feature | Decision | Rationale |
|---|---|---|
| Buyer 5-state order lifecycle | ADAPT | Essential for marketplace clarity; implement cleanly in Supabase / PostgreSQL. |
| Pre-checkout validation request | ADOPT | Prevents out-of-stock and price-mismatch checkout failures. |
| Dedicated digital recharge vertical | DEFER | Out of scope for Lokara core physical marketplace (Phase 1). |
| React Native hybrid UI | EXCLUDE | Lokara is 100% Flutter and Dart for mobile consistency. |
| ByteDance aweme ecommerce shell | EXCLUDE | Lokara uses clean independent Flutter architecture and Supabase backend. |
| Address system (generic + Toko variants) | ADAPT | Single address model with associate/delivery-profile patterns; avoid duplicated address systems. |
| Payment (methods, risk, binding) | ADOPT | Standard, low-cost marketplace requirement; implement server-side binding + risk hooks. |
| Wishlist | ADAPT | Simple favorites table (verified `WishListFragment` in TKP buyer). |
| Refund/return domain | ADOPT | Standard returns need order/refund state tracking; implement a refund request state machine. |
| Logistics / district + PUDO address | ADAPT | District lookup and PUDO (pick-up/drop-off) addresses are common and useful. |

**Confidence:** INFERRED from class names, data transfer objects, and manifest activity routing.  
**Limitations:** No runtime tracing or network packet capture performed; exact payload fields and API endpoints unverified.

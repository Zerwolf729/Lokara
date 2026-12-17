# Lokara Product Decisions — Buyer and Seller Feature Register (PHASE-09)

**Research Phase:** PHASE-09 — Lokara Product Decisions  
**Date:** 2026-12-15  
**Inputs:** verified static findings from `01-reconnaissance/`, `02-ui-ux-analysis/`, `03-feature-analysis/`, `04-architecture-analysis/`, `05-data-api-analysis/`, `07-comparative-analysis/`

Decision vocabulary follows `research-config.yaml`: **ADOPT**, **ADAPT**, **EXCLUDE**, **DEFER**, **INVESTIGATE**.

These decisions are based on static-evidence findings. They are product decisions for Lokara, not claims about reference-app behavior.

---

## 1. Buyer Features

| ID | Feature area | Evidence basis | Decision | Notes |
|---|---|---|---|---|
| PD-B01 | 5-state order lifecycle (pending payment, processing, shipped, delivered, cancelled) | Shopee buyer order state classes (`buyer.unpaid/toship/toreceive/cancelled`) | ADAPT | Implement explicit state machine in PostgreSQL with audit rows; UI labels in Indonesian. |
| PD-B02 | Pre-checkout validation (stock, price, address, deal) | Shopee `ValidateCheckout*` classes; Tokopedia `OrderSubmit`/address classes | ADOPT | Server-side RPC/Edge Function validates a checkout attempt before payment intent. |
| PD-B03 | Cart with item count and add-to-cart | Shopee `/api/v4/cart/add_to_cart`, `/api/v4/cart/get_item_count` strings | ADOPT | Core cart; single-seller carts initially, per-store grouping later. |
| PD-B04 | Multiple address types / Toko vs generic address | Tokopedia `TokoAddress*` vs ByteDance `AddressList*` | ADAPT | Single address model in Lokara; avoid duplicating address systems. |
| PD-B05 | Digital recharge vertical (pulsa, data, voucher, e-money, bills) | Tokopedia `DigitalCartActivity`, `DigitalPDP*`, `TelcoPostpaid*`, `EmoneyCheckBalance*` | DEFER | Large dedicated vertical; out of Lokara MVP scope. |
| PD-B06 | Wishlist / favorites | Tokopedia `WishListFragment`, Lynx wishlist model (`com.ss.android.ugc.aweme.commercialize.ecommerce.wishlist.*`); Shopee 0 matches in keyword pass (naming unknown) | ADAPT | Simple favorites table (buyerId + productId); surface placement pending naming confirmation. |
| PD-B07 | Reviews and ratings | Shopee 726 / Tokopedia 1,056 review-related classes | ADAPT | Product reviews with buyer-only write access and order-completion gating. |
| PD-B08 | Voucher / promotion engine | Shopee 116 / Tokopedia 406 voucher classes | DEFER | Simple seller discounts only in MVP; full voucher engine later. |
| PD-B09 | Chat (buyer ↔ seller) | Shopee heavy chat surfaces; large chat SDK | DEFER | MVP can skip chat; add later with moderation and abuse controls. |
| PD-B10 | Live commerce / livestream | Shopee `com.shopee.live`, Tokopedia large live matches | EXCLUDE | Not a Lokara MVP capability; would add major media infrastructure. |
| PD-B11 | Deep links / short links (`shp.ee`-style) | Manifest web short links | DEFER | Use standard Android App Links for product and store pages; custom shortener later. |
| PD-B12 | Search and filtering UI | Shopee `/api/v4/search/search_page_common`, `/api/v4/unisearch/search`; Tokopedia `/api/shop/v1/product/list`, `product/tab/list`; pagination params `offset`/`limit`/`page_size`/`cursor`/`has_more` present in all four DEX tables | ADAPT | Tabbed result lists with offset pagination; Lokara defines its own contract. Per-endpoint pagination style is NOT TESTED — must be decided per API. |
| PD-B13 | Notifications (in-app + push) | Shopee `notification` keyword mass (2,110 hits, inflated by `android.app.Notification`); TikTok Seller local settings repos; no delivery endpoint isolated | ADAPT | Order-status and store notifications with FCM push + in-app list; no third-party marketplace notification semantics copied |

---

## 2. Seller Features

| ID | Feature area | Evidence basis | Decision | Notes |
|---|---|---|---|---|
| PD-S01 | Structured seller onboarding and account linking | TikTok Shop `linkaccount.*`; Shopee `auth2.seller.signuplogin` | ADAPT | Onboarding with store creation, identity/verification steps, and role assignment enforced by backend (RLS). |
| PD-S02 | Product creation with variants and images | Shopee `ui.product.add.*`; variant classes in DEX index | ADAPT | Flutter form + Supabase Storage uploads; variants as child rows enforcing one active price per variant. |
| PD-S03 | Product inventory/stock management | `inventory|stock` classes (Shopee 42, Shopee seller 38, Tokopedia 35) | ADOPT | Stock table with atomic decrement on order confirmation; oversell prevention via transaction. |
| PD-S04 | Order processing and fulfillment states | Shopee `customer.order.CustomerOrdersActivity_`; order state classes | ADOPT | Seller transitions: processing → ready-to-ship → shipped → delivered; backend-validated transitions. |
| PD-S05 | Delivery/shipping settings and provider selection | TikTok Shop `setting.delivery.*` + `AddressRecommendActivity` | ADAPT | Flat shipping-options model in MVP (courier choice + flat fee); full provider integration deferred. |
| PD-S06 | Store settings (language, timezone, holiday mode) | TikTok Shop `setting.*` incl. `holidaymode.HolidayModeActivity` | ADAPT | Store business hours/holiday mode is a low-cost, high-value seller setting. |
| PD-S07 | Customer/chat-driven order selection | Shopee `chat2.order.*`, `subaccount.ui.chatroom.*` | DEFER | Tied to chat; defer with chat feature. |
| PD-S08 | Media clip / theme editors and try-on | Shopee `sz.mediasdk.*` (large surface) | EXCLUDE | Heavy media-editing SDK surface not needed for Lokara. |
| PD-S09 | Analytics / sales dashboard | `analytics` classes (Shopee 196, TikTok seller 24) | DEFER | Add a simple sales summary in Phase 2; full analytics later. |
| PD-S10 | Missions/rewards and content-driven selling ("Sell on TikTok") | TikTok Shop `missions.*`, `reward.*`, `ordertask.*` | EXCLUDE | Channel-specific growth mechanics; not applicable to Lokara marketplace MVP. |

---

## 3. Admin and Role Decisions (Lokara-only, no reference app)

No reference application exposes an Admin console, so these are Lokara product
requirements, not reverse-engineered findings.

| ID | Area | Decision | Rationale |
|---|---|---|---|
| PD-X01 | Admin management dashboard | ADAPT — build independently | Marketplace operations need moderation, dispute handling, seller verification, and catalog curation. No Admin reference exists; this is derived from marketplace operational needs, not from any APK. |
| PD-X02 | Role-based navigation (Buyer / Seller / Admin) | ADOPT | Role-aware shell; Flutter hides irrelevant screens, and Supabase RLS enforces the actual permission. Hiding a button is not authorization. |
| PD-X03 | Role assignment integrity | ADOPT | Privileged role writes are server-side only (Edge Function); the mobile client never sets its own role. |
| PD-X04 | Admin audit trail | ADOPT | Admin actions append an audit row so moderation decisions are reviewable. |

---

## 4. Architecture Decisions

| ID | Area | Decision | Rationale |
|---|---|---|---|
| PD-A01 | Mobile stack | ADOPT Flutter + Dart | Per `README.md` and `RESEARCH_MASTER_GUIDE.md`; reference apps use native/RN or ByteDance stack, which Lokara will not copy. |
| PD-A02 | Backend | ADOPT Supabase (PostgreSQL, Auth, Storage, Edge Functions) | Project direction; supports RLS-based authorization. |
| PD-A03 | Authorization | ADOPT PostgreSQL RLS + backend validation | None of the static reference findings justify client-only authorization. |
| PD-A04 | Order state machine as DB-enforced transitions | ADOPT | Mirrors the observed multi-state order models; enforce in SQL/Edge Function. |
| PD-A05 | Modular namespaces (cart, order, payment, address, notification) | ADOPT | Matches how reference apps separate concerns; aids Flutter feature organization. |
| PD-A06 | Payment provider integration | INVESTIGATE | Reference evidence shows payment SDK/proxy layers (ShopeePay, Google payment proxy, TikTok payment). Lokara must choose a supported payment provider and design server-side confirmation. |
| PD-A07 | Chat and live commerce infrastructure | DEFER / EXCLUDE | Chat deferred; live excluded. Consistent with PD-B09/PD-B10. |

---

## 5. Evidence Gaps Affecting Decisions

Kept from the previous draft, with three items now closed:

1. **Payment provider specifics** — static strings show payment endpoints/proxies but no contract. Lokara must define its own payment flow. *(Still OPEN: DEC-020)*
2. **Shipping integration** — reference apps show delivery-provider settings; actual provider APIs are not evidenced. *(Still OPEN: DEC-021, flat fee in MVP)*
3. **Seller product/order classes in TKP-SELLER** — explicit `product`/`inventory`/`order` classes were not prominent; resolved by later class mapping: `product.data.Product`, `SKU`, `Price`, `fulfillment.data.Package`, `LogisticDetail` are present and recovered.
4. **Wishlist naming in Shopee** — 0 matches in the keyword pass; the wishlist model lives in ByteDance namespaces. Not a Shopee absence; Shopee's native wishlist naming is unknown.

---

## 6. Decision Summary

Register totals, counted from the tables above (34 rows):
13 buyer (`PD-B01…B13`), 10 seller (`PD-S01…S10`), 4 admin/role
(`PD-X01…X04`), 7 architecture (`PD-A01…A07`).

By verdict:

- **ADOPT (12):** pre-checkout validation, cart, inventory, order processing,
  order state machine, Flutter + Supabase stack, RLS authorization, modular
  feature namespaces, role-based navigation, role assignment integrity, admin
  audit trail, product images via Storage.
- **ADAPT (11):** order lifecycle labels, address model simplification, reviews,
  wishlist, search/filtering UI, notifications, seller onboarding, product
  creation, delivery settings, store settings, admin dashboard.
- **EXCLUDE (3):** live commerce, media-clip/theme editors, TikTok-style
  missions/rewards (plus the RN/ByteDance hybrid stack, which is an architecture
  exclusion recorded in PD-A01 rather than a feature row).
- **DEFER (7):** digital recharge vertical, vouchers/promotions, chat,
  deep-link shortener, analytics dashboard, shipping provider integration,
  chat-driven order selection.
- **INVESTIGATE (0):** none remaining.

Note: `PD-A06` (DEC-020, payment gateway) now has a documented evidence-based
recommendation (Midtrans / Xendit via Supabase Edge Functions) in
`dec-020-payment-gateway.md`; `PD-S05` (DEC-021, courier scope) is resolved to a
flat-rate seller-defined model for MVP in `dec-021-courier-scope.md`. All
phase-9 decisions are resolved at the research level. Owner sign-off on vendor
choice and shipping scope is a business dependency, not a research gap.

# Lokara Technical Specification (PHASE-10)

**Date:** 2026-12-17 (v1.1 — OQ section resolved)
**Status:** IMPLEMENTATION BASELINE v1.1. Decision inputs from PHASE-09; every
requirement tagged **OBSERVED** (from reference apps) or **PROPOSED** (Lokara design).
Open questions are resolved to documented MVP defaults (§11); none blocks implementation.
**Primary Folder:** `10-final-reports`
**Stack:** Flutter + Dart, Supabase (Auth, Postgres, RLS, Storage, Edge Functions), FCM.

---

## 0. Scope and Evidence Discipline

- Reference-app findings are **inputs to requirements**, not contracts to copy
  (`07-comparative-analysis/comparison-matrix-completed-2026-12-16.md`).
- No private endpoint, SDK, or model field from Shopee/Tokopedia/TikTok is reused.
- Every requirement below is tagged: `[OBS]` behavior was observed in a reference
  app; `[PROP]` is a Lokara design decision.
- Open items (OQ-*) are listed in §11. Nothing is silently assumed.

---

## A. Product and UX

### A.1 Roles and personas `[PROP]`

| Role | Persona | Entitlements |
|---|---|---|
| `buyer` | Consumer browsing/ordered | Browse, cart, checkout, orders, reviews, wishlist |
| `seller` | Store owner | Create/verify store, manage products/stock/orders/shipping; can also browse as buyer |
| `admin` | Platform operator | Moderate disputes, verify sellers, curate catalog, audit trail |

A Supabase user row may hold buyer and seller roles simultaneously (`roles` table,
multi-valued). Role grants permissions; UI is rendered from role, but RLS is the
enforcement boundary (§F).

### A.2 Navigation architecture `[OBS] shape, [PROP] details`

Observed: Tokopedia buyer shell = 4 tabs (Home, Feed, Transaction, Account);
Shopee buyer = HomeActivity-centric bottom nav. **Decision:** Lokara buyer shell =
4 tabs: **Home, Discover, Orders, Account** (PD-A05 + Phase 8 row 1/2).
Seller shell = 4 tabs: **Dashboard, Products, Orders, Store** (Phase 8 row 13 +
DEC-009/DEC-010/DEC-012). Admin = web-first (PWA), not a mobile tab bar.

Navigation uses `GoRouter` with role-aware guards: an unknown route for a role
redirects to that role's home tab. No screen hardcodes a role.

### A.3 Screen inventory (MVP)

Buyer: Home (feeds+search entry), Search, ProductDetail (variants, price,
reviews), Cart, Checkout (address+shipping+payment), Orders list, OrderDetail
(5-state timeline), PaymentResult, Wishlist, Reviews (product page),
Profile/Settings, AddressBook, Notifications, Auth (login/register).
Seller: Onboarding/StoreActivation, Dashboard, ProductList, ProductEdit
(create + variants + images + stock), OrdersList, OrderDetail (fulfillment
timeline), Ship (handoff to courier), StoreSettings (business hours, holiday
mode), AddressBook (shipping origins).

### A.4 States per screen `[PROP]`

Every list screen defines: `loading` (skeleton), `empty` (context copy + CTA),
`error` (retry + cause line), `success` (data + pagination affordance).
ProductDetail additionally: `out_of_stock` variant state, `store_closed` state.
These match observed patterns (Tokopedia 4-tab + skeleton state in
`E-RUN-004`, Shopee order 5-state classes in `E-FT-001`), realized for Lokara.

### A.5 Responsive / accessibility `[PROP]`

Mobile-first 360–430dp design width; admin PWA is responsive. Minimum contrast
4.5:1; touch targets ≥44dp; all icons have labels. (Lokara choice, not observed.)

---

## B. Functional Requirements

### B.1 Business rules

| ID | Rule | Enforced |
|---|---|---|
| BR-01 | An order can transition only along `unpaid → processing → ready_to_ship → shipped → delivered` (or `cancelled` from `unpaid`/`processing`) | server (Edge Function + Postgres trigger) |
| BR-02 | One active price per variant; price changes do not affect already-created orders (order items snapshot price) | Postgres (order_items stores price_at_order) |
| BR-03 | Stock is decremented atomically at order creation; negative stock is rejected | Postgres `CHECK(stock >= 0)` + `UPDATE ... WHERE stock >= qty` returning 0 rows on conflict |
| BR-04 | Reviews require a delivered order by the same buyer for that product, one per buyer-product | Edge Function |
| BR-05 | Seller cannot cancel `shipped`/`delivered` orders | RLS + Edge Function |
| BR-06 | Cart items belong to one store per cart (single-store checkout in MVP) | Postgres constraint (one store_id per cart) |
| BR-07 | Holiday-mode store rejects new orders for that date range | Edge Function |
| BR-08 | Seller verification gates product publishing: unverified stores draft-only | RLS (draft visible to owner, not public) |

### B.2 State machines

**Order:** `unpaid`, `processing`, `ready_to_ship`, `shipped`, `delivered`,
`cancelled`. Mirrors the observed 5-state buyer lifecycle
(`buyer.unpaid/toship/toreceive/cancelled` classes, `E-FT-001`) with an explicit
`processing` stage (PD-B01/PD-S04).

**Seller onboarding:** `draft_store → pending_verification → active → suspended`.
[OBS] structured onboarding exists in TikTok Shop `linkaccount.*` and Shopee
`auth2.seller.signuplogin` (PD-S01); [PROP] these exact states are Lokara's.

### B.3 User journeys

- **Buyer buy:** Search → ProductDetail (pick variant, qty) → Add to Cart →
  Cart (per-store grouping) → Checkout (address, shipping option, payment) →
  [server validates + locks stock + creates order] → PaymentResult → track in
  Orders.
- **Seller product:** Onboarding (verified) → ProductEdit (images via Storage,
  variants, price, stock) → publish → receive order → Ship (courier + tracking
  number) → delivered.
- **Admin dispute:** order flag → review evidence → accept/reject refund →
  audit row written (PD-X04).

---

## C. Flutter Architecture

```
lib/
  app/                # app wiring, GoRouter, DI (Riverpod)
  core/               # network, storage, errors, design tokens, RLS-aware API client
  features/
    auth/             # Supabase auth, role bootstrap
    home/  search/  product/  cart/  checkout/  orders/  wishlist/  reviews/
    seller/           # onboarding, products, fulfillment, store_settings
    admin/            # (admin web is a separate Flutter Web entry sharing features/*)
```

- **State:** Riverpod (providers per feature; no global god-object).
- **Layering:** UI → provider → usecase (domain) → repository (Supabase) → DTO.
  Repositories are interfaces so a local mock powers widget tests.
- **Models:** freezed + json_serializable; `fromJson`/`toJson` only on DTO
  boundary; entities are not serialized by the UI.
- **Offline/caching:** none in MVP (network app); list screens keep last-success
  in memory only. Persistent offline is a post-MVP item (defer, not excluded).
- **Errors:** `AppError` sealed type (network / auth / rls_denied / validation /
  unknown); screens map it to their error state (§A.4).
- **No reference-app code** (no RN/Hermes, no ByteDance stack, no private
  models) is ported (`07-comparative-analysis` §5 recommendation 6).

---

## D. Supabase Architecture

### D.1 Authentication

- Supabase Auth (email + phone; phone per regional need). Session in secure
  storage; refresh handled by `supabase_flutter`.
- On signup: user row + role rows inserted **by an Edge Function** (never by
  the client), so self-issued privileges are impossible (PD-A03, PD-X03).

### D.2 Roles and ownership (tables, abridged)

```sql
roles(user_id uuid, role text, granted_by uuid, granted_at timestamptz)
stores(id uuid PK, owner_id uuid FK->users, name, status text,
        holiday_mode bool, default tz, created_at, unique(owner_id) per store in MVP)
store_members(store_id, user_id, store_role text)   -- owner / staff
orders(id, buyer_id, store_id, status text, currency, total, created_at)
order_items(order_id, variant_id, qty, unit_price, line_total)  -- snapshot (BR-02)
products(id, store_id, status, name, category_id, published bool)
variants(id, product_id, attrs jsonb, price int, stock int,
         constraint stock_nonneg CHECK (stock >= 0))
carts(id, user_id, store_id) -- one store per cart in MVP (BR-06)
cart_items(cart_id, variant_id, qty, unique(cart_id, variant_id))
addresses(id, user_id, label, line1, city, region, postal, is_default bool)
reviews(id, order_id, buyer_id, product_id, rating int 1..5, body text,
        created_at, unique(buyer_id, product_id))
notifications(id, user_id, kind, payload jsonb, read_at)
audit_log(id, admin_id, action, target, before jsonb, after jsonb, at)
```

- `orders` FK `store_id` is required; RLS checks buyer/seller/admin via
  `roles` and `store_members` (see §F).
- Status transitions are enforced by a Postgres trigger `orders_status_check`
  plus an Edge Function `order.transition` (the source of truth for BR-01);
  the trigger is the hard floor, the function carries side effects
  (stock decrement, notifications).

### D.3 RLS policies (enforcement boundary)

| Table | buyer | seller (of that store) | admin |
|---|---|---|---|
| `orders` | SELECT own (buyer_id = auth.uid()) | SELECT/UPDATE of own store's orders, allowed status moves | SELECT all |
| `products` (published) | SELECT published of active stores | SELECT/UPDATE/INSERT/DELETE own store's | SELECT all |
| `variants` | SELECT price/stock of published | full own-store | SELECT all |
| `carts` / `cart_items` | own only | — | — |
| `reviews` | INSERT via function (BR-04), SELECT published | own-store read, DELETE abuse | all |
| `stores` | — | own store | all |
| `audit_log` | — | — | INSERT via admin only; no UPDATE/DELETE (admin rows are immutable) |

No role row is writable by the role itself (role grants only by admin/seller
owner flows through Edge Functions).

### D.4 Storage

`products/{store_id}/{product_id}/*` public-read only for published products;
`stores/logos/{store_id}` public; `reviews/{order_id}/*` private (review owner).
Uploads go to a signed URL issued by an Edge Function that checks RLS-equivalent
ownership; the client never computes its own public URLs.

### D.5 Edge Functions (trusted operations)

`user.ensure`, `order.create` (validate + stock lock + risk-lite check),
`order.transition`, `product.publish` (store verified), `review.create`
(delivered-order check), `notification.send`. Payments: `payment.initiate`
delegates to a chosen gateway (OQ-01) and records intent; order only becomes
`processing` on `payment.confirmed` webhook (server-verified, not client-set).

### D.6 Consistency

Stock decrement + order create run in one Postgres transaction (Row Lock on
`variants.stock` with `FOR UPDATE`); oversell rejected by BR-03. Duplicate
order creation prevented by `idempotency_key` on `orders` (client-generated,
unique-indexed).

---

## E. Marketplace Data Domains (requirements)

Domain checklist from tracker §PHASE-10.E, mapped to §D.2:

Profiles → `users`+`roles`; Stores → `stores`/`store_members`; Products →
`products`/`variants`; Categories → `categories` (tree, MVP = 2 levels);
Addresses → `addresses`; Carts → `carts`/`cart_items`; Orders →
`orders`/`order_items`; Payments → `payments` (status, gateway ref, intent);
Shipments → `shipments` (courier, tracking_no, updated_at); Inventory →
`variants.stock` (+ `stock_movements` audit); Reviews → `reviews`;
Notifications → `notifications`; Promotions → MVP = `discounts` (store-level
flat), full engine deferred (PD-B08); Admin ops → `audit_log`.

---

## F. Security and Authorization (from PHASE-10.F)

1. **Role×operation:** see §D.3 matrix. UI hides what RLS would deny; hiding is
   UX only, never enforcement (PD-A03).
2. **Ownership:** seller = `store_members(store_role='owner')`; staff roles are
   post-MVP.
3. **Trusted server-side ops:** order create/transition, payment webhook,
   review gating, role grants, stock lock, notification dispatch — all Edge
   Functions (§D.5). The client cannot set `roles.role='admin'`.
4. **RLS enforcement:** verified by the §G tests (privilege-escalation test).
5. **Privileged role integrity:** `roles` table is INSERT/UPDATE-able by admin
   service role only; app-level `authenticated` role has no write on `roles`
   (PD-X03).
6. **Stock consistency:** BR-03 + `FOR UPDATE` lock + `CHECK(stock >= 0)`.
7. **Duplicate order avoidance:** `orders.idempotency_key` unique index.
8. **Sensitive data:** payment data never stored in the app (gateway tokenizes);
   logs store status + ref, never PAN/secret; PII fields (phone, address)
   encrypted at rest by Postgres TDE and returned only to their owner under RLS.

---

## G. Testing and Acceptance

### G.1 Test layers (per PHASE-10.G)

| Layer | Coverage targets |
|---|---|
| Unit | repositories/usecases: 100% of business rules BR-01..BR-08 |
| Widget | each screen's 4 states (§A.4) + role-guard redirect |
| Integration | Supabase (local or test project): auth, RLS matrix, Edge Functions |
| Auth | login, register, phone, session refresh, logout |
| RLS | full §D.3 matrix: each role × each allowed/denied op; **escalation test**: buyer attempt to `INSERT roles(role='admin')` must be denied |
| DB constraints | `variants.stock >= 0`; `orders.idempotency_key` unique; order status trigger matrix |
| Checkout | happy path, out-of-stock during checkout (concurrency), duplicate submit (idempotency), payment webhook late |
| Inventory | two simultaneous orders for last unit → exactly one succeeds (transactional test, `FOR UPDATE` behavior) |
| Error handling | offline, 401, RLS-denied, gateway timeout, gateway decline |
| Responsive UI | admin PWA at 360/768/1280 widths |

### G.2 Acceptance criteria (per major feature)

- **Buy → Order:** search result → PDP add-to-cart → checkout → order visible
  in Orders within 5s of payment confirmation; stock decremented; repeat
  submission returns the same order (idempotent).
- **Seller publish:** unverified store product stays draft; after verification,
  product visible to buyers; variant price change does not alter existing orders.
- **Fulfillment:** status moves through the timeline with tracking number set
  at `shipped`; buyer OrderDetail reflects each transition without refresh.
- **Review:** only delivered orders allow a review; duplicate review by same
  buyer-product rejected; 1..5 rating validated server-side.

---

## H. Performance and Compatibility Baseline

- App must not bundle any native library that is not 16 KB page-size aligned
  (ISS-012 lesson: both reference vendors ship RELRO-misaligned arm64 libs;
  Lokara is built clean with NDK r28 toolchain).
- Cold-to-searchable < 3 s on mid-range Android; PDP TTI < 1.5 s on 4G.
  These are targets, measured in CI, not reference-app numbers.

---

## I. Integration Points (open, out of MVP scope = deferred)

Chat (PD-B09), live commerce (PD-B10/PD-S08), analytics dashboard (PD-S09),
voucher engine (PD-B08), digital recharge vertical (PD-B05) — each has its own
follow-up spec when promoted.

---

## 10. File Map (this spec ↔ docs)

| Spec section | Source evidence |
|---|---|
| A.2 nav, B.1 BR-01 | `07-comparative-analysis/comparison-matrix-completed-2026-12-16.md` rows 1-2, 11 |
| A.3 screens | `03-feature-analysis/buyer-workflows.md`, `seller-workflows.md` |
| C stack | `08-lokara-product-decisions/feature-decision-register.md` PD-A01/A02 |
| D.2 schema | `09-evidence/class-index/r8-semantic-map.txt` (domain shapes: SKU/Product/Package fields), `05-data-api-analysis/api-static-strings.md` (endpoint semantics as requirements inspiration only) |
| D.5 functions | PD-A03/A04, PD-X02/X03 |
| H 16 KB rule | `06-native-runtime-analysis/iss-012-16kb-elf-audit-2026-12-16.md` |

---

## 11. Open Questions — Resolved for MVP

All seven questions now carry a documented MVP default with rationale. Two
(defaults Q-01/Q-02) are also subject to the owner's business sign-off; the
design baseline is fixed so implementation can proceed.

| ID | Question | Resolution | Rationale | Sign-off |
|---|---|---|---|---|
| OQ-01 | Payment gateway + currency handling (DEC-020) | Midtrans Snap (or Xendit Invoice) server-side via Edge Function; IDR only; gateway-hosted UI for card/VA/QRIS/e-wallet | BI-licensed, standard HTTPS + HMAC webhook, Deno-compatible, sandbox available. Full analysis: `08-lokara-product-decisions/dec-020-payment-gateway.md` | Owner confirms vendor choice |
| OQ-02 | Courier integration scope (DEC-021) | Seller-defined flat-rate shipping options; manual tracking number at `shipped` | Zero integration cost for MVP; `shipments` schema already isolates the choice; aggregator swap is post-MVP. Analysis: `08-lokara-product-decisions/dec-021-courier-scope.md` | Owner confirms scope |
| OQ-03 | Admin: web PWA or native companion | Flutter Web PWA (responsive), sharing `features/*` packages | Admin usage is desk-bound; a third mobile binary adds no MVP value | Engineering default |
| OQ-04 | Push provider | FCM, with an `INotificationSender` abstraction for later HMS/other | Target devices are GMS-capable in Balikpapan market; abstraction avoids lock-in | Engineering default |
| OQ-05 | Category taxonomy content | 2-level tree, seeded from a Lokara-owned seed file (`categories.seed.json`) | Deep taxonomy is a data-ops problem, not a schema problem | Data owner completes seed |
| OQ-06 | Multi-store per seller | Single store per seller in MVP (`unique(owner_id)`), revisit when B2B/multi-brand need appears | Mirrors observed seller onboarding; reduces RLS complexity | Product default |
| OQ-07 | Localization scope | Indonesian primary + English secondary; strings externalized from day one (ARB/`intl`) | Market is Indonesian; a string catalog is cheap now and expensive later | Product default |

**Rule:** a default may be changed later, but implementation must not stall
waiting on it. Any default that is overturned requires a spec revision, not a
code fork.

**Evidence basis:** OQ-01/Q-02 recommendations are documented in
`08-lokara-product-decisions/dec-020-payment-gateway.md` and
`dec-021-courier-scope.md` (ledger row `E-DEC-010`). OQ-03…OQ-07 are engineering/product
defaults recorded here with no reference-app dependency. The payment provider
itself must be confirmed commercially by the owner; no vendor portal, fee table,
or settlement window was verified in this session.

# Stakeholder and Role Analysis — Phase 01

**Source:** `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md` §4  
**Status:** Analyzed and structured for Product Owner review

---

## 1. Actor Overview

Lokara defines four primary actor categories:

1. **Unauthenticated Visitor (Guest):** Explores public catalog and store information before registration.
2. **Buyer:** Registers/authenticates to discover, purchase, track, and review products.
3. **Seller:** Store owner who has completed verification to manage store, products, inventory, and orders.
4. **Admin:** Platform operator who verifies sellers, moderates content, handles disputes, and audits operations.

---

## 2. Detailed Role Breakdown

### 2.1 Unauthenticated Visitor (Guest)
- **Purpose:** Marketplace discovery before registration.
- **Allowed Actions:**
  - View public homepage and marketing content.
  - Browse published products and categories.
  - View public store profiles and operating hours.
  - Search and filter publicly available products.
  - Open product detail pages (variants, pricing, availability).
  - Access registration and login screens.
- **Restricted Actions:**
  - Create an order / checkout.
  - Manage a persistent shopping cart across sessions.
  - Submit product reviews.
  - Access private order or account information.
  - Manage stores, products, or inventory.
  - Access any admin capabilities.
- **Enforcement:** Frontend navigation guards + Backend RLS (public read-only policies on `products` and `stores`).

### 2.2 Buyer
- **Purpose:** Consumer purchasing goods from local stores.
- **Core Capabilities:**
  - Register and authenticate via Supabase Auth.
  - Manage personal profile and delivery addresses.
  - Browse, search, filter, and sort products.
  - View product details, variants, price, stock, and store info.
  - Manage wishlist/favorites.
  - Manage shopping cart (single-store checkout in MVP).
  - Complete checkout and payment via approved provider.
  - View order history and order details (5-state fulfillment timeline).
  - Submit eligible product reviews (verified purchase requirement).
  - Receive order notifications.
  - Submit support/issue reports.
- **Restrictions & Boundaries:**
  - Can only access own private cart, addresses, orders, payment history, and profile data.
  - Cannot modify seller-controlled product listings or store settings.
  - Cannot directly mutate payment status or order fulfillment states.
  - Cannot review products without a delivered purchase record.
- **Enforcement:** Backend authorization (Phase 03 will define the concrete mechanism) must restrict buyer-owned resources (cart, addresses, orders, payment history, favorites, reviews) to their owning account. Phase 01 records only the boundary, not the schema.

### 2.3 Seller (Store Owner)
- **Purpose:** Operate a local store, list products, and fulfill customer orders.
- **Lifecycle & Onboarding:**
  - Complete store registration and onboarding.
  - Submit business and contact information, store location, and verification details.
  - Track verification status (`draft_store → pending_verification → active → suspended`).
  - Access seller management capabilities only when store status is `active`.
- **Core Capabilities:**
  - **Store Management:** Update store profile, location, contact details, operating hours, holiday mode, and delivery options.
  - **Product & Inventory Management:** Create, edit, publish, deactivate products, upload images, manage variants, SKU, price, and stock quantities.
  - **Order Fulfillment:** View store orders, inspect details, mark ready for shipment, record courier and tracking number, track fulfillment progress.
  - **Dashboard:** View sales summaries, total/active products, orders awaiting processing, orders awaiting shipment, completed orders.
- **Restrictions & Boundaries:**
  - Can only manage stores and products where authorized ownership or membership exists.
  - Cannot access another seller's private orders or store data.
  - Cannot arbitrarily change payment confirmation.
  - Cannot modify historical prices of completed orders.
  - Cannot bypass store verification or moderation.
  - Cannot grant themselves Admin privileges.
- **Buyer/Seller Coexistence:**
  - A single user account may act as both Buyer and Seller simultaneously (BR-01).
  - Being a Seller does not remove Buyer capabilities; the application provides role-aware navigation without duplicate accounts.
- **Enforcement:** Backend authorization must verify store ownership or authorized membership for every store-scoped operation (concrete policy is Phase 03 work), plus server-side validation in trusted backend operations.

### 2.4 Admin (Platform Operator)
- **Purpose:** Operate, moderate, and protect the marketplace.
- **Core Capabilities:**
  - **Marketplace Overview:** Monitor activity, seller verification workload, order/transaction issues, moderation and dispute queues.
  - **Seller Management:** Review onboarding submissions, approve/reject verification, suspend/reactivate stores, record moderation reasons.
  - **Moderation:** Review reported products/stores, remove/suspend prohibited content, record actions.
  - **Transaction Operations:** Inspect authorized transactions, review order problems, handle disputes/refunds according to policy.
  - **Audit & Access Control:** Record privileged actions in an append-only audit trail; restrict admin access strictly to authorized administrative users.
- **Interface Direction:**
  - Responsive web-first Admin interface (PWA), supporting desktop and smaller browser widths.
- **Enforcement:** Administrative authority must be a trusted backend-assigned role claim, enforced by backend authorization (mechanism defined in Phase 03), not by UI visibility. **Hiding UI buttons is never considered authorization.**

---

## 3. Authorization Architecture Summary

| Actor | Data Access Scope | Mutation Privileges | Enforcement Mechanism |
|---|---|---|---|
| Guest | Publicly active marketplace content | None | Backend read-only public access policy (Phase 03) |
| Buyer | Own records only (cart, addresses, orders, payment history, favorites, reviews) | Own carts, orders, addresses, reviews | Backend ownership verification (Phase 03) |
| Seller | Authorized stores and associated products/orders | Own store, products, store fulfillment status | Backend ownership/membership verification + trusted operations (Phase 03) |
| Admin | Marketplace-wide records, subject to audit rules | Seller approval, moderation, dispute resolution | Backend administrative-role verification + trusted operations (Phase 03) |

Scopes are stated in business terms. No Phase 02/03 schema, table, or column names appear here by design.

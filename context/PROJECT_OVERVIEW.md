# Lokara

## 1. Overview

Lokara is a local marketplace application designed to connect buyers with local sellers, initially focusing on Balikpapan, East Kalimantan, Indonesia.

The platform enables customers to discover and purchase products from local stores, while sellers can manage their stores, products, inventory, and orders through dedicated seller features.

Lokara also provides administrative capabilities for managing marketplace operations, users, sellers, products, and transactions.

The application is built with Flutter and Dart, using Supabase as its remote backend and source of truth, with Drift/SQLite supporting local persistence and offline-first functionality.

Lokara takes inspiration from established marketplaces such as Shopee and Tokopedia, but its product scope and implementation must be adapted to local marketplace requirements rather than copying competitor features indiscriminately.

## 2. Product Goals

1. Provide a simple, responsive, and reliable local marketplace experience.
2. Connect buyers with local stores and products.
3. Help buyers discover, compare, and purchase products conveniently.
4. Allow sellers to manage stores, products, inventory, and customer orders.
5. Provide administrators with tools to monitor and manage marketplace operations.
6. Support local delivery, pickup, and other location-aware commerce workflows according to confirmed requirements.
7. Provide secure authentication, role-based access, and protected user data.
8. Support local data persistence and synchronization when network connectivity is limited.
9. Maintain a modular, scalable, and maintainable application architecture.

## 3. Target Users and Application Roles

Lokara has three primary application roles.

### 3.1 Buyer

Buyers use Lokara to discover products, interact with local stores, and complete purchases.

Primary responsibilities:
- Browse products and categories.
- Search, filter, and sort products.
- View product details, prices, variants, and availability.
- Discover local stores.
- Manage wishlist and shopping cart.
- Manage delivery addresses.
- Complete checkout and payment.
- Track orders and transaction status.
- Submit reviews and ratings for eligible purchases.
- Manage account information and preferences.

### 3.2 Seller

Sellers use dedicated seller features to manage their stores and commercial activities.

Primary responsibilities:
- Register and manage seller accounts and stores.
- Maintain store profiles and operational information.
- Create, edit, and manage product listings.
- Upload and manage product images.
- Manage product variants, prices, and stock.
- Receive and process customer orders.
- Configure supported delivery and pickup options.
- Handle cancellations, returns, and refunds according to platform policies.
- Monitor sales, orders, and store performance.
- Manage store-related settings.

### 3.3 Admin

Administrators manage marketplace operations and platform-level activities.

Primary responsibilities:
- Monitor marketplace activity and performance.
- Review and verify seller registrations.
- Moderate stores and product listings.
- Manage buyer and seller accounts.
- Monitor transactions and order issues.
- Handle disputes and administrative refund workflows.
- Review reports and suspicious activities.
- Manage authorized administrative roles and permissions.
- Maintain platform operational integrity.

Administrative permissions must be enforced by the backend, not merely by hiding or displaying UI elements.

## 4. Core User Flows

### 4.1 Buyer Flow

1. User opens Lokara.
2. User signs in or creates an account.
3. User explores products, categories, or local stores.
4. User searches, filters, and selects a product.
5. User reviews product information, price, availability, and seller details.
6. User adds products to the cart or uses an available direct-purchase action.
7. User selects an address and supported delivery or pickup option.
8. User reviews checkout details and applicable costs.
9. User completes payment through an approved payment method.
10. User tracks order processing and fulfillment.
11. User receives the order and completes the transaction.
12. User may submit a review when eligible.

### 4.2 Seller Flow

1. User registers or accesses an authorized seller account.
2. Seller completes the required store registration and verification process.
3. Seller manages store information.
4. Seller creates and publishes product listings.
5. Seller maintains product prices, variants, images, and inventory.
6. Seller receives customer orders.
7. Seller accepts and processes eligible orders.
8. Seller prepares orders for delivery or pickup.
9. Seller updates fulfillment status through authorized workflows.
10. Seller handles order issues when required.
11. Seller monitors sales and store performance.

### 4.3 Admin Flow

1. Authorized administrator signs in.
2. Admin accesses the administrative dashboard.
3. Admin monitors marketplace activity.
4. Admin reviews seller verification requests.
5. Admin moderates products and stores.
6. Admin manages user accounts and permissions.
7. Admin monitors orders, transactions, and disputes.
8. Admin performs authorized administrative actions.
9. Admin reviews operational records and audit information.

These flows describe the intended product workflows. Detailed business rules and status transitions must be defined in the relevant feature specifications.

## 5. Core Features

### 5.1 Authentication and Account Management

- User registration and sign-in.
- Supported authentication providers.
- Session management and sign-out.
- User profile management.
- Authorized role resolution.
- Protected navigation and access control.

### 5.2 Buyer Marketplace

- Home and product discovery.
- Product catalog and categories.
- Search, filtering, and sorting.
- Product details and variants.
- Store profiles and product availability.
- Wishlist and shopping cart.
- Address management.
- Checkout and payment integration.
- Order history and tracking.
- Reviews and ratings.
- Notifications and customer support.

### 5.3 Seller Center

- Seller onboarding and store verification.
- Seller dashboard and sales overview.
- Store profile management.
- Product CRUD operations.
- Product images and media management.
- Product variants and inventory.
- Order management and fulfillment.
- Delivery and pickup configuration.
- Return, cancellation, and refund management.
- Store performance and operational settings.

### 5.4 Admin Management

- Administrative dashboard.
- Seller and store verification.
- Product and store moderation.
- Buyer and seller management.
- Order and transaction monitoring.
- Dispute and refund management.
- Reports and operational monitoring.
- Administrative roles and permissions.
- Audit logs for sensitive operations.

### 5.5 Local Commerce Support

Lokara prioritizes local marketplace operations.

Relevant capabilities may include:
- Location-aware product and store discovery.
- Store operating hours and availability.
- Local delivery configuration.
- Customer pickup options.
- Delivery fees and service-area restrictions.
- Local seller and buyer address management.

The exact delivery model, service radius, fee calculation, and operational rules must follow confirmed product requirements.

### 5.6 Offline-First Support

- Local persistence using Drift/SQLite.
- Cached data for supported application workflows.
- Pending operation tracking.
- Synchronization with Supabase.
- Explicit handling of synchronization failures.
- Recovery of pending operations when connectivity returns.

Offline availability must be defined per feature. Do not assume every transaction or sensitive operation can be completed offline.

## 6. Primary Application Navigation

Each role has a dedicated navigation experience.

### Buyer

1. Home
2. Explore
3. Orders
4. Account

Cart and notifications may use dedicated app-bar actions rather than primary navigation tabs.

### Seller

1. Dashboard
2. Orders
3. Products
4. Store

### Admin

1. Dashboard
2. Moderation
3. Transactions
4. Users

The navigation structure is a product baseline. Detailed screens, routes, interactions, and responsive behavior are defined in `UI_CONTEXT.md` and relevant feature specifications.

## 7. Technology and Architecture

Lokara uses the following technology stack:

| Area | Technology | Responsibility |
|---|---|---|
| Application | Flutter + Dart | Cross-platform UI and application logic. |
| State Management | Riverpod | State management and dependency injection. |
| Navigation | GoRouter | Application routing and navigation. |
| Backend | Supabase | Remote backend infrastructure. |
| Authentication | Supabase Auth | User identity and sessions. |
| Database | PostgreSQL | Authoritative remote data. |
| Authorization | Row-Level Security | Backend-enforced access control. |
| Backend Functions | Supabase Edge Functions | Trusted server-side workflows. |
| File Storage | Supabase Storage | Product images and authorized assets. |
| Local Database | Drift + SQLite | Local persistence and caching. |
| Models | Freezed + JSON Serializable | Immutable models and serialization. |

Detailed architectural responsibilities and system invariants are defined in `ARCHITECTURE_CONTEXT.md`.

## 8. Scope

### 8.1 In Scope

- Buyer, Seller, and Admin application experiences.
- Authentication and role-based authorization.
- Product catalog and local store discovery.
- Search, filtering, and product details.
- Shopping cart and checkout.
- Order management and tracking.
- Seller onboarding and store management.
- Product, variant, and inventory management.
- Administrative marketplace management.
- Payment integration according to approved requirements.
- Local delivery and pickup workflows according to approved requirements.
- Product image upload and storage.
- Reviews, ratings, and order-related support workflows.
- Offline-first local persistence and synchronization.
- Responsive mobile application interfaces.
- Secure backend data access and storage.

### 8.2 Out of Scope Unless Explicitly Approved

- Live streaming and live commerce.
- Unnecessary replication of every Shopee or Tokopedia feature.
- Unconfirmed payment gateway or courier integrations.
- Unsupported delivery regions and operational models.
- Complex enterprise features without a defined business requirement.
- Features that are not supported by the documented product scope.
- Unnecessary architectural changes or technology replacements.

Any scope expansion requires a documented product decision before implementation.

## 9. Product Design and Research Principles

Shopee and Tokopedia research provides reference material for product decisions, not mandatory implementation specifications.

Use research findings to:
- Understand common marketplace interaction patterns.
- Identify useful buyer and seller workflows.
- Compare navigation and information architecture.
- Evaluate marketplace management capabilities.
- Identify technical and operational considerations.
- Adapt relevant patterns to Lokara's local-marketplace objectives.

Distinguish documented competitor behavior from static APK findings, runtime observations, inferred behavior, and proposed Lokara functionality.

Evaluate potential features using:
- Adopt: implement a suitable established pattern.
- Adapt: modify it to fit Lokara.
- Exclude: do not implement it.
- Defer: postpone it to a later development phase.
- Investigate: gather more evidence before deciding.

Do not treat competitor implementation details as Lokara requirements without an explicit product decision.

## 10. Security and Data Integrity

- Supabase PostgreSQL is the authoritative remote source of truth.
- Enforce data access through RLS and trusted backend operations.
- Protect user-owned, store-owned, and role-restricted resources.
- Never expose privileged backend credentials in the Flutter application.
- Validate sensitive operations on the server.
- Maintain transaction and inventory integrity.
- Apply appropriate authorization to administrative operations.
- Protect private files and user information.
- Maintain reliable transaction and operational records.

Detailed rules are defined in `ARCHITECTURE_CONTEXT.md` and `CODE_STANDARDS.md`.

## 11. Success Criteria

Lokara is successful when:

1. Buyers can discover local products and stores through a responsive interface.
2. Buyers can complete supported purchase workflows and track their orders.
3. Sellers can manage stores, products, variants, inventory, and orders.
4. Administrators can securely manage marketplace operations.
5. Role-specific experiences and permissions work correctly.
6. Product images and other authorized assets are stored and accessed securely.
7. Remote data remains consistent with the documented business rules.
8. Supported offline workflows persist local data and synchronize reliably.
9. Critical workflows are verified through appropriate tests.
10. The application remains maintainable, secure, and responsive as features expand.

## 12. Documentation and Source of Truth

The following context files define the project-wide development baseline:

| File | Responsibility |
|---|---|
| `AI_WORKFLOW_RULES.md` | Development workflow and AI agent instructions. |
| `ARCHITECTURE_CONTEXT.md` | Architecture, system boundaries, and technical invariants. |
| `CODE_STANDARDS.md` | Coding conventions and implementation quality. |
| `PROJECT_OVERVIEW.md` | Product goals, scope, roles, and core workflows. |
| `PROGRESS_TRACKER.md` | Actual progress, blockers, and next tasks. |
| `UI_CONTEXT.md` | Design system, navigation, and UI/UX requirements. |

Detailed feature requirements must be maintained in their designated specification files.

When documentation conflicts:
1. Follow explicit and approved product decisions.
2. Follow the relevant detailed feature specifications.
3. Follow the project-wide architecture and coding constraints.
4. Record unresolved conflicts in `PROGRESS_TRACKER.md` instead of silently choosing an interpretation.

Never report planned features as implemented or unverified behavior as working.

---

**Core Principle:** Lokara is a local-first marketplace experience built around the needs of Buyers, Sellers, and Administrators. Prioritize usability, security, reliable transactions, local commerce workflows, and maintainable implementation over unnecessary feature complexity or direct competitor replication.
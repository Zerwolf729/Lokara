# PROJECT OVERVIEW

**Project Name:** Lokara  
**Application Type:** Local Marketplace Application  
**Primary Market:** Balikpapan, East Kalimantan, Indonesia  
**Framework:** Flutter  
**Language:** Dart  
**Backend:** Supabase  
**Architecture:** Feature-First + Layered + Modular Monolith + Hybrid Offline-First

---

# 1. PROJECT DESCRIPTION

Lokara is a local marketplace application that connects buyers with local sellers, initially focusing on Balikpapan, East Kalimantan, Indonesia.

The platform allows buyers to discover local products and stores, place orders, and track purchases. Sellers can manage their stores, products, variants, inventory, and customer orders. Administrators manage users, sellers, marketplace content, transactions, and platform operations.

Lokara uses Flutter and Dart for the application, Supabase as its remote backend and source of truth, and Drift/SQLite for local persistence and supported offline-first workflows.

Lokara uses established marketplaces such as Shopee and Tokopedia as research references. Their features and workflows must be evaluated and adapted to Lokara's requirements rather than copied indiscriminately.

# 2. PRODUCT GOALS

1. Provide a simple, responsive, and reliable local marketplace.
2. Connect buyers with local stores and products.
3. Help buyers discover, compare, and purchase products conveniently.
4. Enable sellers to manage stores, products, variants, inventory, and orders.
5. Provide administrators with secure marketplace management capabilities.
6. Support practical local delivery and pickup workflows.
7. Protect user accounts, business data, and transactions.
8. Support local persistence and synchronization when connectivity is limited.
9. Maintain a modular, secure, testable, and maintainable application.

# 3. TARGET USERS AND ROLES

Lokara has three primary application roles: Buyer, Seller, and Admin.

## 3.1 Buyer

Buyers use Lokara to discover products, interact with local stores, and purchase products.

Main capabilities:
- Browse products, categories, and stores.
- Search, filter, and sort products.
- View product details, prices, variants, and availability.
- Manage wishlist and shopping cart.
- Manage delivery addresses.
- Complete checkout and supported payments.
- View order history and track order status.
- Submit reviews and ratings for eligible purchases.
- Manage account information and preferences.

## 3.2 Seller

Sellers use the Seller Center to manage their stores and commercial activities.

Main capabilities:
- Complete seller onboarding and store verification.
- Manage store profiles and operational information.
- Create, edit, and manage product listings.
- Upload and manage product images.
- Manage product variants, prices, and inventory.
- Receive and process customer orders.
- Configure supported flat-rate shipping and pickup options.
- Handle eligible cancellations, returns, and refunds.
- Monitor sales, orders, and store performance.
- Manage store-related settings.

**Store rule:** Each Seller has one primary active Store. Do not introduce multiple active stores per Seller without an approved product decision.

## 3.3 Admin

Administrators manage platform-level operations.

Main capabilities:
- Monitor marketplace activity.
- Review and verify seller registrations.
- Moderate stores and product listings.
- Manage buyer and seller accounts.
- Monitor orders and transactions.
- Handle disputes and authorized refund workflows.
- Review reports and suspicious activities.
- Manage administrative roles and permissions.
- Review audit records and maintain platform integrity.

Administrative permissions must be enforced by trusted backend authorization, not merely by UI visibility.

## 3.4 Account and Role Rules

- One account may have both Buyer and Seller capabilities.
- Admin is a platform-level role, not a normal Buyer/Seller capability.
- Do not assume Buyer and Seller are mutually exclusive account types.
- Resolve capabilities from trusted backend data.
- Never trust client-submitted role, store ownership, or permission claims.

# 4. CORE USER WORKFLOWS

These workflows describe the product baseline. Detailed validation rules, business logic, and status transitions belong in the relevant feature specifications.

## 4.1 Buyer Workflow

1. Register or sign in.
2. Explore products, categories, and local stores.
3. Search, filter, and select products.
4. Review product details, variants, prices, availability, and seller information.
5. Add products to the cart.
6. Select a delivery address and supported fulfillment option.
7. Review checkout details and costs.
8. Initiate payment using the approved payment method.
9. Track order and fulfillment status.
10. Complete the purchase and submit a review when eligible.

## 4.2 Seller Workflow

1. Register or access an authorized Seller capability.
2. Complete required store registration and verification.
3. Manage store information.
4. Create and publish product listings.
5. Maintain product images, variants, prices, and inventory.
6. Receive customer orders.
7. Accept and process eligible orders.
8. Prepare orders for delivery or pickup.
9. Update fulfillment status through authorized workflows.
10. Handle eligible order issues.
11. Monitor store performance.

## 4.3 Admin Workflow

1. Sign in with an authorized Admin account.
2. Access the administrative dashboard.
3. Monitor marketplace activity.
4. Review seller verification requests.
5. Moderate stores and products.
6. Manage user accounts and permissions.
7. Monitor transactions, orders, and disputes.
8. Perform authorized administrative actions.
9. Review operational and audit records.

# 5. CORE PRODUCT FEATURES

| Feature Area | Main Responsibility |
|---|---|
| Authentication and Accounts | Registration, sign-in, sessions, profiles, and capability resolution. |
| Buyer Marketplace | Product discovery, categories, search, filtering, and store browsing. |
| Product Catalog | Product details, variants, images, prices, and availability. |
| Wishlist and Cart | Saved products and shopping cart management. |
| Checkout | Address selection, cost calculation, order placement, and payment initiation. |
| Orders | Order history, lifecycle management, and tracking. |
| Seller Center | Store, product, inventory, and order management. |
| Admin Management | User, seller, store, product, transaction, and moderation management. |
| Fulfillment | Seller-defined flat-rate shipping, manual tracking, and local pickup. |
| Payments | Approved Midtrans Snap Sandbox payment workflows. |
| Reviews and Ratings | Feedback for eligible completed purchases. |
| Notifications | Relevant account, order, and operational updates. |
| Storage | Secure product image and authorized media management. |
| Offline and Synchronization | Local persistence, caching, pending operations, and remote synchronization. |
| Security and Audit | Backend authorization, data protection, and operational traceability. |

Detailed feature requirements and acceptance criteria are maintained in `context/specs-feature/`.

# 6. LOCAL MARKETPLACE SCOPE

Lokara initially prioritizes Balikpapan, East Kalimantan, Indonesia.

Relevant capabilities include:
- Local product and store discovery.
- Store profiles and operating information.
- Product availability and inventory.
- Buyer and seller address management.
- Seller-defined flat-rate shipping.
- Manual shipment tracking.
- Local pickup.
- Applicable delivery fees and fulfillment information.

Do not introduce unsupported delivery regions, courier integrations, or automated shipping calculations without an approved product decision.

# 7. PAYMENT AND FULFILLMENT BASELINE

## 7.1 Payment

The approved MVP payment scope is **Midtrans Snap Sandbox only**.

Rules:
- Use Sandbox credentials and test transactions.
- Payment confirmation must come from trusted backend verification.
- Never treat a client callback as proof of successful payment.
- Handle duplicate and delayed webhook events safely.
- Keep payment and order states consistent.
- Do not implement production payment mode or real production settlement.
- Do not introduce another payment provider without explicit approval.

## 7.2 Shipping and Fulfillment

The approved MVP fulfillment scope is:
- Seller-defined flat-rate shipping.
- Manual tracking updates.
- Local pickup.

Rules:
- Shipping configuration and applicable fees must follow approved business rules.
- Tracking information is maintained through the supported manual workflow.
- Do not introduce courier API integrations or automated shipping services without approval.

# 8. PRIMARY APPLICATION NAVIGATION

Each role has a dedicated navigation experience.

## Buyer
1. Home
2. Explore
3. Orders
4. Account

Cart and notifications may use dedicated app-bar actions.

## Seller
1. Dashboard
2. Orders
3. Products
4. Store

## Admin
1. Dashboard
2. Moderation
3. Transactions
4. Users

This is the navigation baseline, not a complete screen specification. Detailed routes, screens, interactions, and responsive behavior belong in `UI_CONTEXT.md` and the relevant feature specifications.

# 9. TECHNOLOGY STACK

| Area | Technology | Responsibility |
|---|---|---|
| Application | Flutter + Dart | Cross-platform application and UI. |
| State Management | Riverpod | State management and dependency injection. |
| Navigation | GoRouter | Application routing. |
| Backend | Supabase | Remote backend infrastructure. |
| Authentication | Supabase Auth | Identity and session management. |
| Database | PostgreSQL | Authoritative remote data. |
| Authorization | PostgreSQL RLS | Backend-enforced data access. |
| Server Workflows | Supabase Edge Functions | Trusted server-side operations. |
| File Storage | Supabase Storage | Product images and authorized assets. |
| Local Database | Drift + SQLite | Local persistence and caching. |
| Models | Freezed + JSON Serializable | Immutable models and serialization. |

Architecture, layer responsibilities, data flow, and system invariants are defined in `ARCHITECTURE_CONTEXT.md`.

# 10. OFFLINE-FIRST APPROACH

Lokara uses a hybrid offline-first approach.

- Drift/SQLite stores supported local data.
- Cached data supports applicable offline reading workflows.
- Pending operations are tracked for later synchronization.
- Supabase remains the authoritative remote source of truth.
- Synchronization reconciles local changes with confirmed remote results.
- Failed and conflicting operations must be handled explicitly.

Offline support is feature-specific.

Do not assume checkout confirmation, inventory reservation, payment, refunds, authorization changes, or other sensitive operations can be completed offline.

# 11. PRODUCT SCOPE

## 11.1 In Scope

- Buyer, Seller, and Admin experiences.
- Authentication and backend-enforced authorization.
- Product catalog and local store discovery.
- Search, filtering, and product details.
- Product variants and inventory.
- Wishlist and shopping cart.
- Checkout and order management.
- Midtrans Snap Sandbox payment workflows.
- Seller onboarding and store management.
- Product image upload and secure storage.
- Seller-defined flat-rate shipping and manual tracking.
- Local pickup.
- Reviews, ratings, and relevant notifications.
- Administrative marketplace management.
- Offline-first persistence and synchronization.
- Responsive mobile application interfaces.
- Security, auditability, and data integrity.

## 11.2 Out of Scope Unless Explicitly Approved

- Live streaming and live commerce.
- Production payment integration or real payment settlement.
- Additional payment providers.
- Courier APIs and automated shipping integrations.
- Multiple active stores per Seller.
- Unsupported delivery regions or fulfillment models.
- Unnecessary replication of every Shopee or Tokopedia feature.
- Complex enterprise capabilities without a defined business requirement.
- Unapproved technology replacements or major architecture changes.

Any scope expansion requires a documented product decision before implementation.

# 12. PRODUCT RESEARCH PRINCIPLES

Shopee and Tokopedia are research references, not mandatory implementation specifications.

Use competitor research to:
- Understand established marketplace workflows.
- Evaluate Buyer and Seller experiences.
- Compare navigation and information architecture.
- Identify useful product and operational patterns.
- Understand relevant technical considerations.
- Adapt suitable patterns to Lokara's local-marketplace requirements.

Evaluate each potential feature as:

| Decision | Meaning |
|---|---|
| Adopt | Use a suitable established pattern. |
| Adapt | Modify it to fit Lokara. |
| Exclude | Do not implement it. |
| Defer | Postpone it to a later phase. |
| Investigate | Gather more evidence before deciding. |

Distinguish verified competitor behavior from inferred behavior and proposed Lokara functionality.

Never treat competitor features or implementation details as approved Lokara requirements without a product decision.

# 13. LOCALIZATION AND DESIGN DIRECTION

- Primary language: Indonesian.
- Secondary language: English.
- Currency: Indonesian Rupiah (IDR).
- Initial market: Balikpapan, East Kalimantan, Indonesia.
- Support responsive layouts across approved screen-size categories.
- Follow the approved Harbor Estuary design system and UI specifications.
- Keep Buyer, Seller, and Admin experiences visually consistent while respecting their different workflows.

Detailed design tokens, typography, components, navigation, and responsive rules belong in `UI_CONTEXT.md` and `04_UI_UX_DESIGN_SYSTEM.md`.

# 14. SECURITY AND DATA INTEGRITY

- Supabase PostgreSQL is the authoritative remote source of truth.
- Enforce access through database grants, RLS, and trusted backend operations.
- Protect user-owned and store-owned resources.
- Enforce administrative permissions on the backend.
- Never expose privileged backend credentials in Flutter.
- Validate sensitive operations on the server.
- Protect private files and user information.
- Preserve transaction, payment, order, and inventory consistency.
- Maintain appropriate audit records for sensitive operations.

Detailed security and implementation rules belong in `03_DATABASE_BACKEND.md`, `ARCHITECTURE_CONTEXT.md`, and `CODE_STANDARDS.md`.

# 15. SUCCESS CRITERIA

Lokara is successful when:

1. Buyers can discover local products and stores through a responsive interface.
2. Buyers can complete supported purchase workflows and track orders.
3. Sellers can manage their stores, products, variants, inventory, and orders.
4. Administrators can securely manage marketplace operations.
5. Buyer and Seller capabilities work correctly within the approved account model.
6. Product images and authorized assets are stored and accessed securely.
7. Payment and order workflows follow the approved Sandbox and business rules.
8. Inventory and transaction data remain consistent.
9. Supported offline workflows persist and synchronize reliably.
10. Critical workflows pass appropriate automated and integration tests.
11. The application remains secure, maintainable, and responsive as it evolves.

# 16. DOCUMENTATION OWNERSHIP

Use each document for its defined responsibility.

| Document | Responsibility |
|---|---|
| `AGENTS.md` | Agent instructions, available tools, plugins, and skills. |
| `AI_WORKFLOW_RULES.md` | Development workflow and collaboration rules. |
| `ARCHITECTURE_CONTEXT.md` | Architecture, system boundaries, and technical direction. |
| `CODE_STANDARDS.md` | Coding conventions and implementation quality. |
| `PROJECT_GUIDANCE.md` | Operational guidance, decisions, issues, and resolutions. |
| `PROJECT_OVERVIEW.md` | Product identity, goals, roles, workflows, and scope. |
| `PROGRESS_TRACKER.md` | Actual progress, milestones, blockers, and next actions. |
| `UI_CONTEXT.md` | Visual identity, design system, and UI/UX direction. |
| `context/specs-feature/` | Authoritative product and technical specifications. |
| `context/specification-analysis/` | Supporting analysis and validation outputs. |
| `rea-research-references/` | Curated competitor research and supporting evidence. |

The six master specifications are:

| File | Responsibility |
|---|---|
| `01_FOUNDATION_REQUIREMENTS.md` | Product foundation, scope, stakeholders, and requirements. |
| `02_DOMAIN_DATA_MODEL.md` | Domain entities, relationships, and business rules. |
| `03_DATABASE_BACKEND.md` | Database schema, RLS, backend functions, and data contracts. |
| `04_UI_UX_DESIGN_SYSTEM.md` | Design system, screens, interactions, and UI requirements. |
| `05_FEATURE_IMPLEMENTATION.md` | Feature workflows and implementation requirements. |
| `06_QUALITY_INTEGRATION_RELEASE.md` | Testing, integration, quality gates, and release requirements. |

When information conflicts:
1. Follow the latest explicit and approved project-owner decisions.
2. Follow the relevant approved master specifications.
3. Follow the established architecture and coding constraints.
4. Record unresolved conflicts in `PROJECT_GUIDANCE.md` or `PROGRESS_TRACKER.md`, according to their responsibility.

Do not duplicate detailed requirements across documents. Update the authoritative document when an approved decision changes.

Never report planned or partially implemented features as complete. Use `PROGRESS_TRACKER.md` for verified implementation status.

---

## CORE PRINCIPLE

Lokara is a local marketplace built around the needs of Buyers, Sellers, and Administrators.

Prioritize usability, local commerce requirements, secure access, reliable transactions, data consistency, and maintainable implementation.

Build only approved product capabilities. Adapt useful marketplace patterns to Lokara instead of copying competitors or introducing unnecessary complexity.
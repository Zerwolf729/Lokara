# 04 — UI/UX DESIGN SYSTEM

**Project:** Lokara — Local Marketplace Application  
**Document Type:** Master UI/UX and Frontend Experience Specification  
**Status:** Implementation Baseline  
**Primary Audience:** Flutter Engineers, UI/UX Designers, AI Coding Agents, and Review Agents  
**Framework:** Flutter / Dart  
**State Management:** Riverpod  
**Navigation:** GoRouter  
**Backend:** Supabase  
**Design Direction:** Harbor Estuary — Light Theme  
**Related Specifications:** `01_FOUNDATION_REQUIREMENTS.md`, `02_DOMAIN_DATA_MODEL.md`, `03_DATABASE_BACKEND.md`

---

# 1. PURPOSE AND AUTHORITY

## 1.1 Objective

This document defines Lokara's visual identity, design tokens, navigation structure, responsive layouts, reusable components, interaction behavior, accessibility requirements, and UI implementation standards.

The objective is to provide a consistent, responsive, accessible, and reliable marketplace experience for:

- Guest users.
- Buyers.
- Sellers.
- Administrators.

The UI must make product discovery, purchasing, store management, and transaction monitoring understandable without unnecessary interaction complexity.

## 1.2 Source-of-Truth Hierarchy

Follow this order when implementing or reviewing UI:

1. Latest explicit Product Owner decisions.
2. Approved `01_FOUNDATION_REQUIREMENTS.md`.
3. Approved `02_DOMAIN_DATA_MODEL.md`.
4. The coordinated backend contracts in `03_DATABASE_BACKEND.md`.
5. This document (`04_UI_UX_DESIGN_SYSTEM.md`).
6. Supporting UI context and REA research.
7. Agent recommendations.

Do not allow competitor research or an implementation preference to override an approved product or domain decision.

## 1.3 Specification Responsibilities

| Specification | Responsibility |
|---|---|
| 01 Foundation Requirements | Product scope, roles, features, user journeys, and business rules |
| 02 Domain Data Model | Entities, relationships, aggregate boundaries, invariants, and lifecycles |
| 03 Database Backend | PostgreSQL, Supabase, RLS, storage, migrations, and backend contracts |
| 04 UI/UX Design System | Visual language, navigation, responsive layouts, components, and interactions |
| 05 Feature Implementation | End-to-end feature implementation and orchestration |
| 06 Quality Integration Release | Testing, integration, security verification, and release |

This document must not redefine database structures, authorization rules, or domain lifecycles.

## 1.4 Phase 03 and Phase 04 Parallel Development

Phase 03 and Phase 04 may be authored and implemented in parallel after the approved Phase 01 and Phase 02 baselines.

They have separate responsibilities but must coordinate through explicit UI-to-backend contracts.

**Phase 03 owns:**
- Database and API data contracts.
- Query and mutation behavior.
- Authorization and RLS.
- Server-side validation.
- Transaction and lifecycle enforcement.
- Storage and upload contracts.
- Synchronization behavior.

**Phase 04 owns:**
- Screen structure and visual hierarchy.
- Navigation and route behavior.
- User interactions.
- Forms and client-side validation.
- Loading, empty, error, success, and offline presentation.
- Responsive and accessible layouts.
- UI state presentation.

Coordination rules:

1. Use the approved Phase 02 domain model as the shared vocabulary.
2. Do not invent database fields or backend statuses inside UI widgets.
3. When a backend contract is not yet available, define the required UI behavior and record the expected contract.
4. Coordinate unresolved contracts with Phase 03 instead of implementing speculative data structures.
5. Do not block visual development when a stable mock repository or fixture can safely represent the expected contract.
6. Replace temporary fixtures with real repository data when the backend contract is implemented.
7. Validate both phases together before declaring an end-to-end feature complete.

---

# 2. PRODUCT EXPERIENCE PRINCIPLES

## 2.1 Product Identity

Lokara is a local marketplace initially targeting Balikpapan, East Kalimantan, and Indonesia.

The product experience must support product discovery, store discovery, shopping, order management, seller operations, and marketplace administration.

The UI should communicate:

- Trust.
- Simplicity.
- Local relevance.
- Clear product information.
- Reliable transaction feedback.
- Consistent navigation.
- Accessible interactions.

## 2.2 Core UX Principles

### Clarity Before Decoration

Prioritize product identity, price, availability, store information, and transaction status over decorative elements.

### Consistent Interaction

Similar actions must behave consistently across screens and roles.

### Progressive Disclosure

Show essential information first. Place secondary details in detail pages, expandable sections, tabs, dialogs, or bottom sheets.

### Minimize Interaction Cost

Make frequent actions easy to find and complete. Avoid unnecessary steps, duplicate confirmation screens, and confusing navigation.

### Trust and Transparency

Clearly communicate prices, stock availability, seller identity, payment status, order status, and operational errors.

### Responsive by Design

Adapt layouts and navigation to the available space without removing important functionality.

### Backend-Consistent Presentation

The UI must reflect actual backend state. It must not fabricate successful transactions, stock changes, payments, or seller verification.

## 2.3 Marketplace Reference Research

REA research of Shopee Buyer, Shopee Seller, Tokopedia Buyer, and TikTok Shop Seller provides structural evidence for:

- Product discovery and search.
- Product detail and variant selection.
- Cart and checkout validation.
- Address selection.
- Payment and order flows.
- Buyer order status organization.
- Seller product management.
- Seller order management.
- Fulfillment and return-related operations.
- Notifications and account settings.

Lokara may ADOPT or ADAPT useful interaction patterns while preserving its own approved product scope.

Do not copy:
- Competitor branding, assets, or proprietary UI.
- Private endpoints or undocumented API contracts.
- Unnecessary promotional complexity.
- Live commerce or digital-product verticals excluded from Lokara's scope.
- Native framework architecture from competitor applications.

**Evidence limitations:** REA navigation and workflow findings are primarily structural/static. Tokopedia Buyer had partial runtime navigation evidence, while Shopee Buyer and seller deep workflows had runtime limitations. Static class names do not prove that every screen is reachable or that a particular layout is used. Do not treat unobserved competitor layouts as verified design requirements.

---

# 3. OFFICIAL VISUAL IDENTITY — HARBOR ESTUARY

## 3.1 Design Direction

Lokara uses the official **Harbor Estuary** visual identity.

- Theme: Light Theme.
- Primary identity: Muted Coastal Blue × Deep Jade Green.
- Accent: Restrained Warm Amber.
- Personality: Modern, trustworthy, elegant, fresh, approachable, and locally connected.
- Inspiration: Balikpapan's coastal environment, harbor atmosphere, deep water, and tropical vegetation.

Do not introduce a competing brand identity or dark-only interface.

## 3.2 Core Color Tokens

These values are the official palette and must remain consistent across Buyer, Seller, and Admin interfaces.

| Token | HEX | Usage |
|---|---|---|
| Primary | `#245B78` | Main actions, links, active navigation, brand identity |
| Primary Dark | `#16394B` | Pressed states and strong emphasis |
| Primary Light | `#DCEBF1` | Selected and informational surfaces |
| Secondary | `#287462` | Supporting actions and marketplace highlights |
| Secondary Dark | `#1B5145` | Strong green emphasis |
| Secondary Light | `#DCEFE8` | Soft supporting surfaces |
| Accent | `#D69A45` | Limited promotions and highlights |
| Background | `#F5F8F7` | Main application background |
| Surface | `#FFFFFF` | Cards, dialogs, sheets, and content surfaces |
| Text Primary | `#1E2C33` | Headings and main content |
| Text Secondary | `#61717A` | Supporting information |
| Border | `#DCE4E5` | Dividers and component outlines |

## 3.3 Semantic Colors

| Token | HEX | Usage |
|---|---|---|
| Success | `#287462` | Successful operations |
| Warning | `#A96819` | Warnings and attention-required states |
| Error | `#B94343` | Errors and destructive actions |
| Info | `#245B78` | Informational messages |

Never communicate a critical state through color alone. Include a text label, icon, or other meaningful indicator.

## 3.4 Color Usage Rules

1. Primary Blue is the dominant brand and interactive color.
2. Secondary Green supports marketplace actions and positive highlights.
3. Amber is an accent, not a competing primary color.
4. White and near-white surfaces dominate the Light Theme.
5. Keep semantic colors consistent across the application.
6. Prefer solid colors for primary actions and essential information.
7. Avoid excessive saturation and unnecessary gradients.
8. Add a new color only when it has a documented semantic purpose.
9. Recalculate contrast whenever a token changes.

Suggested visual balance for colored UI elements:

- Primary: 55%.
- Secondary: 25%.
- Neutral: 15%.
- Accent: 5%.

This is a visual guideline, not a mandatory pixel ratio.

## 3.5 Gradient System

Use gradients selectively.

| Gradient | Colors | Usage |
|---|---|---|
| Brand Gradient | `#245B78` → `#287462` | Hero banners and selected highlights |
| Deep Coastal Gradient | `#16394B` → `#245B78` → `#287462` | Special promotional areas |
| Soft Surface Gradient | `#DCEBF1` → `#DCEFE8` | Subtle supporting surfaces |

Rules:

- Keep gradients subtle.
- Do not use gradients on every card or button.
- Preserve text contrast throughout the gradient.
- Never reduce product or transaction information readability.
- Prefer solid colors for essential actions.

---

# 4. DESIGN TOKENS AND THEME IMPLEMENTATION

## 4.1 Centralized Design Tokens

All shared visual values must be centralized.

Recommended logical structure:

```text
lib/
  core/
    theme/
      app_theme.dart
      app_colors.dart
      app_typography.dart
      app_spacing.dart
      app_radii.dart
      app_components.dart
```

This is a logical reference, not permission to restructure existing code without inspection.

Required token groups:

- Color.
- Typography.
- Spacing.
- Radius.
- Elevation.
- Borders.
- Icon sizing.
- Responsive breakpoints.
- Component dimensions where consistency is required.

Avoid hardcoded HEX values and arbitrary dimensions scattered throughout feature widgets.

## 4.2 Flutter Theme

Use Flutter Material 3 where compatible with the project architecture.

Requirements:

1. Configure the official Light Theme centrally.
2. Build `ColorScheme` from Harbor Estuary tokens.
3. Customize buttons, text fields, cards, dialogs, navigation, and other Material components.
4. Use `Theme.of(context)` and shared theme extensions.
5. Avoid defining component styles independently in every screen.
6. Keep the same design language across all roles.
7. Do not introduce dark mode unless separately approved.

## 4.3 Typography

Use a clean sans-serif typeface with good Indonesian language support.

Inspect existing dependencies and assets before introducing a new font package.

| Role | Usage |
|---|---|
| Display | Major promotional headings |
| Headline | Page titles and prominent sections |
| Title | Product names, cards, dialogs |
| Body | Descriptions, forms, general content |
| Label | Buttons, filters, navigation |
| Caption | Timestamps and secondary metadata |

Rules:

- Use a clear hierarchy.
- Keep product names and prices readable.
- Avoid unnecessarily small text.
- Support system text scaling.
- Prevent clipping and overflow.
- Use consistent number alignment for prices and quantities.
- Format currency, dates, and numbers using Indonesian locale conventions.
- Externalize user-facing strings from the beginning.

## 4.4 Spacing Scale

Use a 4-point spacing system.

| Token | Value |
|---|---:|
| XXS | 4 px |
| XS | 8 px |
| SM | 12 px |
| MD | 16 px |
| LG | 24 px |
| XL | 32 px |
| XXL | 48 px |

Use these tokens consistently for screen padding, card spacing, form fields, and section separation.

## 4.5 Radius and Surface

| Component | Recommended Radius |
|---|---:|
| Small controls | 8–12 px |
| Buttons and inputs | 12 px |
| Cards and panels | 16 px |
| Dialogs and large sheets | 20–24 px |

Use subtle borders and restrained shadows.

- Standard border: `#DCE4E5`.
- Avoid heavy shadows.
- Avoid excessive outlines.
- Do not use elevation as the only hierarchy indicator.

## 4.6 Iconography

Use one consistent icon family and visual weight.

Rules:

- Use recognizable icons.
- Pair unfamiliar or important actions with text labels.
- Use consistent sizes and alignment.
- Do not use emoji as a substitute for functional icons.
- Provide tooltips or semantic labels where appropriate.
- Use the official Google branding asset only for Google authentication.

---

# 5. APPLICATION SHELL AND NAVIGATION

## 5.1 Authentication Entry

The application must respect the approved authentication decisions from Phase 01.

The expected entry behavior is:

1. Display a splash/loading state.
2. Initialize the authentication session.
3. Resolve the user's available capabilities.
4. Restore the last valid application mode where applicable.
5. Route the user to the appropriate destination.

Authentication screens must support the approved Google OAuth and Email/Password flows.

Do not add Magic Link, Email OTP, or alternative authentication methods unless approved.

## 5.2 Guest Experience

Guests may access public marketplace information permitted by the product and backend contracts.

When a guest attempts an authenticated action:

- Explain why authentication is required.
- Preserve the intended destination or action when safe.
- Navigate to the appropriate authentication flow.
- Return to the intended destination after successful authentication when supported.

Do not expose private Buyer, Seller, or Admin data to guests.

## 5.3 Buyer Navigation

Buyer navigation should prioritize discovery, shopping, and order management.

Recommended primary destinations:

1. Home.
2. Explore.
3. Orders.
4. Account.

Supporting actions:
- Cart.
- Notifications.
- Search.
- Wishlist or saved items where included in the approved requirements.

Cart and notifications may be app-bar actions rather than permanent navigation destinations.

### Home

Purpose:
- Provide a useful marketplace overview.
- Support quick product discovery.
- Show relevant categories and product highlights.
- Provide access to search and shopping actions.

### Explore

Purpose:
- Search and browse products.
- Filter and sort results.
- Explore categories.
- Open product and store details.

### Orders

Purpose:
- View order history.
- Filter orders by meaningful lifecycle status.
- Open order details.
- Access eligible order-related actions.

### Account

Purpose:
- Manage profile and personal information.
- Manage saved addresses.
- Access account settings.
- Switch between Buyer and Seller modes when the account has the required capability.
- Access help and support features within approved scope.

## 5.4 Seller Navigation

Seller navigation must prioritize store operations and order fulfillment.

Recommended primary destinations:

1. Dashboard.
2. Orders.
3. Products.
4. Store.

Supporting actions may include:
- Notifications.
- Account and mode switching.
- Store settings.
- Product creation.
- Inventory management.

Do not add every management capability as a permanent navigation item.

### Dashboard

Display useful operational summaries, such as:
- Store status.
- Product/listing summary.
- Order summary.
- Pending seller tasks.
- Quick actions.

Do not display fabricated sales, revenue, or analytics data.

### Orders

Provide:
- Order list.
- Relevant status filters.
- Order details.
- Buyer and delivery information permitted to the Seller.
- Eligible fulfillment actions.
- Relevant cancellation or return information.

### Products

Provide:
- Product listing.
- Product creation and editing.
- Variant management.
- Image management.
- Price and stock presentation.
- Publication or moderation status.

### Store

Provide:
- Store profile.
- Store information.
- Store images.
- Store status.
- Store-specific configuration permitted by the approved domain and backend contract.
- Public storefront preview where applicable.

## 5.5 Admin Navigation

Admin experience should be web-first and responsive, using the approved Flutter Web/PWA direction.

Recommended areas:

- Dashboard.
- Users and Sellers.
- Stores and Products moderation.
- Transactions and operational monitoring.
- Administrative settings where approved.

Use a sidebar or navigation rail on wider screens and a suitable compact navigation pattern on smaller screens.

Admin controls must be determined by backend authorization, not merely by frontend navigation visibility.

## 5.6 Buyer/Seller Mode Switching

One account may have Buyer and Seller capabilities.

Requirements:

1. Switching modes must not require logging out.
2. Display the current mode clearly.
3. Provide a predictable mode-switching action.
4. Preserve valid session state.
5. Restore the last valid mode where approved.
6. Resolve destination access from the authenticated capability state.
7. Do not treat a frontend mode switch as permission escalation.
8. If Seller capability is unavailable, explain the required onboarding or verification step.

The UI must never create Admin privileges or modify role assignments directly.

## 5.7 Navigation Implementation

Use GoRouter as the single navigation solution.

Recommended principles:

- Centralize route definitions.
- Use named routes where useful.
- Separate role-specific route groups.
- Use route guards for authentication and capability checks.
- Support deep links only for approved destinations.
- Preserve relevant search, filter, and navigation state.
- Handle invalid and unauthorized routes safely.
- Avoid deeply nested navigation without a clear UX reason.

A route guard improves navigation behavior but does not replace backend authorization or RLS.

---

# 6. RESPONSIVE AND ADAPTIVE DESIGN

## 6.1 Supported Layout Classes

The application must support:

- Compact mobile.
- Standard mobile.
- Large mobile.
- Tablet.
- Desktop and web.

Use responsive constraints instead of assuming one fixed screen size.

## 6.2 Initial Breakpoint Guidance

Use centralized breakpoints and validate them against actual layouts.

| Layout | Initial Width |
|---|---:|
| Compact | Below 600 px |
| Medium | 600–839 px |
| Expanded | 840 px and above |

These values are starting points, not permission to force every screen into identical layouts.

Use `LayoutBuilder` when the available component width is more important than the overall device width.

## 6.3 Mobile Layout

Requirements:

- Use compact app bars.
- Use bottom navigation for primary destinations where appropriate.
- Keep primary actions reachable.
- Use scrollable content.
- Avoid unnecessary multi-column forms.
- Use adaptive product grids.
- Keep controls usable with one hand where practical.
- Respect system insets and keyboard visibility.

## 6.4 Tablet Layout

Requirements:

- Use wider content areas.
- Increase product grid columns when appropriate.
- Consider navigation rails or drawers.
- Keep forms readable.
- Use split layouts only when they improve the task.
- Avoid stretching mobile cards to excessive widths.

## 6.5 Desktop and Web Layout

Requirements:

- Use an appropriate sidebar or navigation rail.
- Apply a maximum readable content width.
- Use multi-column layouts where they improve information scanning.
- Support mouse, keyboard, and touch interaction.
- Provide visible hover and focus states.
- Keep important actions discoverable.
- Avoid excessive empty space.
- Use denser tables and administrative views only when appropriate.

## 6.6 Adaptive Product Grid

Product grid columns must respond to available width.

Guidance:

- Compact mobile: normally 2 columns.
- Larger mobile: 2–3 columns where card width remains readable.
- Tablet: 3–4 columns.
- Desktop: use a flexible grid with a reasonable maximum card width.

Do not hardcode a column count that causes clipping or unreadable cards.

## 6.7 Responsive Acceptance

Verify every important screen at representative widths, including:

- 360 px.
- 390 px.
- 600 px.
- 768 px.
- 1024 px.
- 1280 px or wider.

Test actual layout behavior, not only widget scaling.

---

# 7. SHARED COMPONENT SYSTEM

## 7.1 Component Principles

Build reusable widgets when they represent repeated patterns or meaningful interaction behavior.

Reuse components before creating duplicates.

Do not introduce abstractions that add complexity without a clear benefit.

Shared components should be:

- Configurable.
- Accessible.
- Responsive.
- Theme-aware.
- Independent of unnecessary feature-specific business logic.
- Covered by appropriate widget tests.

## 7.2 Core Shared Components

Recommended component groups:

| Group | Examples |
|---|---|
| Buttons | Primary, secondary, outlined, text, destructive |
| Inputs | Text field, search field, quantity input, dropdown |
| Marketplace | Product card, store card, category tile |
| Product | Image gallery, variant selector, price display |
| Shopping | Cart item, quantity stepper, checkout summary |
| Transaction | Order status badge, order timeline, payment status |
| Seller | Product listing row, inventory indicator, order action panel |
| Feedback | Snackbar, banner, dialog, bottom sheet |
| Data | Skeleton, pagination control, empty state, error state |
| Navigation | App bar, bottom navigation, rail, drawer |
| Media | Image placeholder, upload preview, retry state |

## 7.3 Buttons

Every button must have:

- Clear action wording.
- Enabled and disabled states.
- Pressed feedback.
- Loading state where an asynchronous action is involved.
- Appropriate touch target.
- Accessible label.

Prevent repeated submissions while a non-idempotent operation is in progress.

Use destructive styling for irreversible actions.

## 7.4 Forms and Inputs

Forms must:

- Use clear labels.
- Explain required fields.
- Validate input before submission.
- Display field-specific errors.
- Preserve valid input after recoverable failures.
- Support keyboard navigation.
- Handle focus and keyboard visibility.
- Avoid losing unsaved data unexpectedly.

Client-side validation improves UX but does not replace server-side validation.

## 7.5 Cards

Cards must have a clear purpose and consistent interaction behavior.

Do not make an entire card clickable when it contains conflicting independent actions unless the interaction is designed carefully.

Use clear visual separation between:
- Main card navigation.
- Favorite actions.
- Overflow menus.
- Selection controls.

## 7.6 Dialogs and Bottom Sheets

Use dialogs for:
- Destructive confirmations.
- Important decisions.
- Short blocking interactions.

Use bottom sheets for:
- Filters.
- Variant selection.
- Quick actions.
- Compact supplementary information.

Do not use a dialog for every minor confirmation.

---

# 8. BUYER MARKETPLACE EXPERIENCE

## 8.1 Product Discovery

Product discovery is a central Buyer workflow.

The interface should support:

- Home discovery.
- Product search.
- Category browsing.
- Filter and sort.
- Product detail.
- Store information.
- Product variants.
- Product availability.
- Wishlist or saved products where included in the approved scope.

Keep search visible and easy to access.

## 8.2 Search

Search should provide:

- Clear search input.
- Search submission.
- Query preservation.
- Loading feedback.
- Empty-result guidance.
- Error and retry behavior.
- Relevant filters and sorting.
- Clear navigation to product details.

Where supported by the backend, search may use text matching and fuzzy matching.

Do not invent search results or silently change the user's query.

Preserve the query when users open a result and return to the search list, where practical.

## 8.3 Product Listing

Each listing should present the most useful information first:

1. Product image.
2. Product name.
3. Current price.
4. Relevant discount, if valid.
5. Store identity.
6. Availability information.
7. Rating or review summary when reliable and permitted.

Avoid excessive metadata.

Use stable image dimensions to prevent layout shifts.

## 8.4 Product Detail

The Product Detail screen should organize:

- Product image gallery.
- Product name.
- Price.
- Product description.
- Variant and option selection.
- Stock or availability information.
- Store identity.
- Relevant review summary.
- Quantity selection.
- Add-to-cart action.

Rules:

- Do not display a variant price before its selection when variants have different prices.
- Reflect selected options clearly.
- Disable unavailable selections.
- Do not allow the UI to imply that unavailable stock can be purchased.
- Revalidate price and stock through the backend before order creation.
- Keep the main purchase action accessible.

## 8.5 Product Images

Requirements:

- Preserve source aspect ratio.
- Use suitable image fitting.
- Use thumbnails for product grids.
- Load larger images on detail screens when needed.
- Cache images appropriately.
- Display placeholders while loading.
- Display a fallback after image failure.
- Avoid unnecessary large downloads.
- Prevent layout shifts.

Do not assume that a product image upload or replacement has succeeded until the storage operation is confirmed.

## 8.6 Product Variants

Variant selection must be explicit.

Display:
- Option name.
- Available values.
- Selected value.
- Price difference where applicable.
- Availability where supported.

Do not infer variant combinations that are not present in the domain model.

The selected variant must be included in cart and checkout operations using the backend contract.

## 8.7 Cart

Cart UI must support:

- Cart item listing.
- Product and variant identity.
- Quantity adjustment.
- Item removal.
- Price summary.
- Availability feedback.
- Empty state.
- Checkout entry point.

The UI must not assume that cart data guarantees stock reservation.

When price or stock changes, show the latest validated information and explain relevant changes.

Prevent duplicate quantity or checkout requests.

## 8.8 Checkout

Checkout should present a clear sequence:

1. Review selected items.
2. Select or confirm delivery address.
3. Review fulfillment option.
4. Review item subtotal and applicable charges.
5. Review total amount.
6. Confirm order submission.
7. Continue to the payment flow.

The exact fields and available fulfillment options must follow the approved Phase 01 requirements, Phase 02 domain model, and Phase 03 backend contract.

Before payment initiation, the backend must validate the authoritative cart, price, inventory, address, and applicable fulfillment rules.

The UI must display validation failures clearly and allow the user to correct the relevant information.

Do not calculate a final authoritative payable amount solely in Flutter.

## 8.9 Payment Experience

The approved payment direction is Midtrans Snap Sandbox with a MockPaymentProvider fallback for controlled development and testing.

Requirements:

- Start payment through the approved backend contract.
- Present the gateway flow using its supported integration method.
- Show a clear pending state.
- Handle success, failure, cancellation, timeout, and retry outcomes.
- Refresh the authoritative payment and order state after returning from the gateway.
- Never treat a client redirect as proof of payment.
- Do not store or display sensitive payment credentials.
- Prevent duplicate payment initiation where the backend contract requires idempotency.

The UI must not independently mark an order as paid.

## 8.10 Buyer Orders

Organize orders using the canonical domain lifecycle from Phase 02.

The UI may group orders into understandable user-facing filters, but it must not invent backend states.

Show:

- Order reference.
- Store.
- Items.
- Total.
- Current status.
- Relevant timestamps.
- Available next actions.

Order detail should provide:
- Order summary.
- Item and variant details.
- Financial summary.
- Address snapshot.
- Payment information permitted to the Buyer.
- Fulfillment information.
- Status timeline.
- Eligible cancellation, return, or review actions.

## 8.11 Order Timeline

Use a clear chronological timeline.

Each event should distinguish:
- Completed.
- Current.
- Upcoming.
- Failed or cancelled where applicable.

Use text labels and icons in addition to color.

Do not generate timeline events on the client that are not supported by backend data.

## 8.12 Reviews

Review UI must reflect the approved Review domain and eligibility rules.

Requirements:

- Show the review action only when eligible.
- Validate rating and required content.
- Display submission state.
- Prevent duplicate submissions while processing.
- Show confirmed review data after successful persistence.

Do not imply that a review is published before the backend confirms the result.

---

# 9. SELLER EXPERIENCE

## 9.1 Seller Onboarding

Seller onboarding must reflect the approved verification and capability rules.

The UI should clearly distinguish:
- Not started.
- In progress.
- Submitted.
- Under review.
- Approved.
- Rejected or action required, where supported.

Use only statuses defined by the backend contract.

Explain why a feature is unavailable when Seller verification or approval is required.

Do not allow frontend controls to grant Seller permissions.

## 9.2 Seller Dashboard

The dashboard should prioritize actionable operational information.

Recommended sections:

- Store status.
- Product/listing summary.
- Orders requiring attention.
- Recent activity.
- Quick product creation.
- Relevant operational alerts.

Do not show fabricated metrics or analytics.

When data is unavailable, show an honest empty or unavailable state.

## 9.3 Store Management

The Store screen should support approved store operations.

Depending on the approved domain and backend contract:

- View store profile.
- Create or edit store information.
- Manage logo and cover images.
- Manage description.
- Manage address and location.
- View verification or moderation status.
- Preview the public storefront.
- Manage supported operational settings.

Do not introduce fields or capabilities that are absent from the approved domain model.

## 9.4 Product Management

Product management should support:

- Product listing.
- Search and filtering.
- Product creation.
- Product editing.
- Product images.
- Category selection.
- Product options and variants.
- Price updates.
- Stock presentation.
- Publication and moderation status.

The UI must distinguish product identity from store-specific listing or offering data.

Do not assume that changing one store's offer changes another store's offer.

## 9.5 Inventory Presentation

Show inventory in understandable terms.

Provide:
- Available stock.
- Relevant low-stock warnings.
- Out-of-stock state.
- Variant-specific stock where applicable.
- Update feedback.

Stock changes must use backend-authorized operations.

Do not optimistically present an authoritative stock update before the backend confirms it.

## 9.6 Seller Orders

Seller order screens should prioritize orders requiring action.

Provide:
- Order list.
- Status filters.
- Order details.
- Buyer information permitted by policy.
- Item and variant details.
- Fulfillment information.
- Available actions.
- Relevant status history.

Do not show Buyer-only private information beyond what the Seller needs and is authorized to access.

## 9.7 Fulfillment

Fulfillment UI must follow the approved shipping and fulfillment model.

Show the relevant:
- Fulfillment option.
- Address or pickup information when applicable.
- Shipment status.
- Tracking information.
- Eligible seller actions.

Do not invent courier integrations, delivery estimates, or tracking events.

Manual tracking information must be clearly distinguished from carrier-verified tracking.

## 9.8 Seller Notifications

Seller notifications should prioritize actionable events such as:
- New orders.
- Order changes.
- Product moderation results.
- Verification updates.
- Important store-related events.

Do not display notification content that exposes unauthorized Buyer information.

---

# 10. ADMIN EXPERIENCE

## 10.1 Admin Principles

Admin screens prioritize operational clarity, data review, and controlled actions.

Use a denser information layout than Buyer screens when it improves administrative work.

Maintain the same Harbor Estuary visual identity.

## 10.2 Admin Dashboard

Display only metrics supported by actual backend data.

Possible areas:
- User and Seller overview.
- Store and product moderation queue.
- Transaction monitoring.
- Operational alerts.
- Recent administrative activity.

Clearly distinguish zero values from unavailable data.

## 10.3 Moderation

Moderation screens should provide:

- Target entity identity.
- Relevant submission information.
- Review status.
- Evidence or supporting details where permitted.
- Available moderation actions.
- Confirmation for high-impact decisions.

Every administrative action must follow backend authorization and audit requirements.

## 10.4 Transactions and Operations

Admin transaction views must use authoritative backend status.

Do not allow the UI to directly alter payment provider results or financial records.

Provide clear status, history, and permitted operational actions.

## 10.5 Responsive Admin

Desktop may use:
- Sidebar navigation.
- Tables.
- Multi-column detail views.
- Filter panels.

Mobile and tablet must retain access to essential administrative tasks without creating unusable wide tables.

---

# 11. UI STATE AND FEEDBACK STANDARD

Every data-driven screen must explicitly handle the states relevant to its operation.

## 11.1 Loading

Use:
- Skeletons for content-heavy screens.
- Small progress indicators for local actions.
- Full-screen loading only when the entire screen cannot safely be used.

Avoid layout shifts.

Disable only the controls that must not be used during the operation.

## 11.2 Empty

An empty state must explain:
- What is empty.
- Why it may be empty, when known.
- What the user can do next.

Examples:
- No products found.
- Cart is empty.
- No orders yet.
- No store created.
- No notifications.

Do not show an empty state when data loading actually failed.

## 11.3 Error

Distinguish relevant error categories:

- Network failure.
- Validation failure.
- Authentication failure.
- Authorization denial.
- Unavailable data.
- Upload failure.
- Payment failure.
- Synchronization failure.

Use understandable messages and recovery actions.

Never expose SQL errors, stack traces, internal tokens, or sensitive backend information.

## 11.4 Success

Provide clear feedback after meaningful operations.

Examples:
- Product saved.
- Address updated.
- Item added to cart.
- Store information submitted.

Only show success after the relevant operation has been confirmed.

## 11.5 Confirmation

Require confirmation for high-impact or destructive actions, such as:
- Deleting a product.
- Removing important store information.
- Cancelling an order when permitted.
- Submitting an irreversible administrative action.

Avoid unnecessary confirmation dialogs for minor reversible interactions.

## 11.6 Offline and Synchronization States

Lokara uses a hybrid offline-first architecture.

The UI must distinguish:

- Local cached data.
- Pending local changes.
- Synchronization in progress.
- Synchronization completed.
- Synchronization failed.
- Data unavailable offline.

A local change must not be presented as a confirmed remote transaction.

For sensitive operations, follow the backend's authoritative response.

Do not assume payment, authorization, order confirmation, or final inventory operations can be completed offline.

## 11.7 Stale Data

When cached data is shown:
- Preserve useful content.
- Indicate stale or last-updated information where relevant.
- Refresh when appropriate.
- Avoid presenting old prices or stock as guaranteed current values.

The exact freshness behavior must follow the data contract from Phase 03.

---

# 12. FORMS, VALIDATION, AND USER INPUT

## 12.1 Form Design

Forms must be organized around the user's task.

Use:
- Clear field labels.
- Helpful examples.
- Required-field indicators.
- Contextual validation.
- Consistent spacing.
- Logical field order.
- Clear submission feedback.

Avoid exposing internal database field names to users.

## 12.2 Validation Timing

Use appropriate validation timing:

- Validate basic input format when the user leaves a field or submits.
- Validate cross-field dependencies at form level.
- Validate authoritative business rules on the backend.
- Display server validation errors next to the relevant field or section.

Do not repeatedly show aggressive errors while the user is still typing.

## 12.3 Unsaved Changes

For forms with meaningful data:
- Track dirty state.
- Warn before discarding important unsaved changes.
- Preserve input after recoverable errors.
- Avoid duplicate submission.

## 12.4 Image Upload

For product and store media:

1. Allow the approved image selection method.
2. Display local preview.
3. Validate supported file type and size.
4. Show upload progress.
5. Handle cancellation where supported.
6. Show upload failure and retry.
7. Confirm successful storage before displaying the media as persisted.
8. Follow the storage path and authorization contract from Phase 03.

Do not expose private storage paths or bypass backend upload rules.

---

# 13. ACCESSIBILITY AND INCLUSIVE DESIGN

## 13.1 Target Standard

Target WCAG 2.2 AA where applicable to Flutter and supported platforms.

## 13.2 Contrast

| Element | Minimum Contrast |
|---|---:|
| Normal text | 4.5:1 |
| Large text | 3:1 |
| Meaningful UI boundaries and graphical indicators | 3:1 where applicable |

Known palette guidance:

| Combination | Approximate Contrast |
|---|---:|
| White text on Primary Blue | 7.39:1 |
| White text on Secondary Green | 5.58:1 |
| Dark text on Accent Amber | 5.85:1 |
| White text on Accent Amber | 2.45:1 |

Do not use white text on Accent Amber for normal-sized text.

## 13.3 Accessibility Requirements

- Provide semantic labels for interactive elements.
- Support screen readers.
- Support text scaling.
- Avoid clipped content at larger text sizes.
- Use adequate touch targets.
- Provide visible focus states.
- Do not communicate meaning through color alone.
- Maintain logical focus order.
- Respect reduced-motion preferences.
- Ensure dialogs and bottom sheets are accessible.
- Provide meaningful labels for product images when appropriate.

## 13.4 Touch and Keyboard

Mobile controls must have comfortable touch targets.

Web and desktop interfaces must support keyboard navigation and visible focus.

Do not make important actions accessible only through hover.

---

# 14. MOTION AND ANIMATION

Animations should communicate interaction and state changes, not decorate every screen.

Recommended durations:

| Interaction | Duration |
|---|---:|
| Button color transition | 180–220 ms |
| Press feedback | 100–150 ms |
| Card fade/slide | 180–240 ms |
| Highlight transition | 250–350 ms |

Rules:

- Prefer Flutter implicit animations when sufficient.
- Use explicit animation controllers only when justified.
- Avoid continuous decorative animation.
- Avoid expensive animation rebuilds.
- Maintain smooth performance on lower-end devices.
- Respect reduced-motion preferences.
- Keep similar interactions consistent.

---

# 15. UI PERFORMANCE

The UI must remain responsive on realistic mobile devices and network conditions.

Requirements:

1. Use `const` constructors where appropriate.
2. Use lazy builders for large lists and grids.
3. Avoid unnecessary widget rebuilds.
4. Keep expensive computations outside frequently rebuilt widgets.
5. Cache images appropriately.
6. Avoid unnecessarily large media downloads.
7. Use pagination or incremental loading for large datasets.
8. Prevent duplicate network requests.
9. Avoid blocking the UI thread.
10. Preserve stable placeholders during loading.
11. Use Riverpod providers at appropriate scopes.
12. Dispose controllers and resources correctly.
13. Avoid unnecessary nested scrollables.
14. Profile expensive screens before applying speculative optimizations.

Do not introduce complex caching or state-management abstractions without a demonstrated need.

---

# 16. UI AND BACKEND CONTRACT

## 16.1 Architecture Boundary

Presentation widgets must not directly access Supabase or Drift.

Use the established architecture:

**Presentation → Application → Domain → Data**

Responsibilities:

- Presentation: widgets, screens, UI state, and user interaction.
- Application: use cases and workflow orchestration.
- Domain: business concepts and rules.
- Data: repositories, remote/local data sources, and model mapping.

Riverpod should expose application state to the UI.

GoRouter handles navigation.

Repositories and services own data access.

## 16.2 Backend Contract Coordination

Every data-driven screen must know:

- Required data.
- Loading behavior.
- Empty behavior.
- Error behavior.
- User action.
- Expected mutation.
- Authorization dependency.
- Refresh or synchronization behavior.

Coordinate these contracts with Phase 03.

Do not duplicate database business rules in Flutter.

## 16.3 Authoritative Status

The UI must use the canonical states from Phase 02 and Phase 03.

Examples of presentation requirements:

- Order state must reflect the authoritative Order lifecycle.
- Payment state must reflect verified backend results.
- Fulfillment state must reflect Shipment or relevant fulfillment data.
- Store verification state must reflect backend decisions.
- Product availability must reflect validated inventory data.

Never create a second state machine solely for presentation convenience.

## 16.4 Optimistic UI

Optimistic updates may be used only when the operation is safe and the UI can reconcile failure.

Suitable examples may include:
- Temporary button feedback.
- Local selection state.
- Non-authoritative preference changes.

Use caution for:
- Inventory.
- Orders.
- Payment.
- Refunds.
- Seller verification.
- Administrative actions.

For high-impact operations, wait for authoritative confirmation or clearly distinguish pending state from confirmed state.

## 16.5 Error Mapping

Convert technical failures into user-facing messages through a consistent error-mapping layer.

Do not expose:
- Database exception text.
- Internal function names.
- RLS policy details.
- Access tokens.
- Secret keys.
- Raw stack traces.

Provide a retry action only when retrying is safe.

---

# 17. LOCALIZATION AND CONTENT

## 17.1 Language

Indonesian is the primary user-facing language.

English is the secondary supported language.

Externalize user-facing strings from the beginning using the project's approved localization approach.

Do not hardcode user-facing text throughout widgets.

## 17.2 Currency and Numbers

Use Indonesian Rupiah conventions.

Requirements:
- Consistent currency formatting.
- Clear separation between item prices and additional charges.
- Consistent decimal and thousands separators.
- No fabricated discounts or savings.
- Readable quantity and stock values.

Use `intl` or the established localization utility.

## 17.3 Date and Time

Use localized date and time formatting.

Show timestamps in a way that users can understand.

Distinguish:
- Order creation time.
- Payment confirmation time.
- Shipment update time.
- Review time.
- Last data update time.

Do not substitute one timestamp for another.

## 17.4 Content Tone

Use concise, helpful, and neutral language.

Avoid:
- Misleading promotional claims.
- Unclear technical jargon.
- Excessive exclamation marks.
- Ambiguous transaction messages.

Use consistent wording for important statuses and actions.

---

# 18. TESTING AND UI VERIFICATION

## 18.1 Widget Tests

Test reusable components and important screen states.

Minimum coverage should include:
- Enabled and disabled controls.
- Loading states.
- Empty states.
- Error states.
- Success feedback.
- Form validation.
- Text overflow.
- Accessibility semantics.
- Navigation actions.

## 18.2 Screen Tests

Test the main screens for:

- Correct content hierarchy.
- Correct route behavior.
- Correct role visibility.
- Loading and error behavior.
- Responsive layout.
- Long product names.
- Long store names.
- Large prices.
- Missing images.
- Empty datasets.
- Large text scaling.

## 18.3 Integration Tests

Verify important user journeys:

### Buyer
- Guest marketplace browsing.
- Authentication.
- Product discovery.
- Product detail and variant selection.
- Cart operations.
- Checkout validation.
- Payment handoff and return.
- Order history and detail.
- Eligible review flow.

### Seller
- Seller onboarding and access restrictions.
- Mode switching.
- Store management.
- Product creation and editing.
- Variant and inventory presentation.
- Seller order management.
- Fulfillment actions.

### Admin
- Authorized route access.
- Moderation workflows.
- Transaction monitoring.
- Administrative action feedback.

Use test data and the approved backend test environment.

## 18.4 Responsive Verification

At minimum, inspect:

- 360 px.
- 390 px.
- 600 px.
- 768 px.
- 1024 px.
- 1280 px or wider.

Check:
- Overflow.
- Clipping.
- Navigation adaptation.
- Product grid behavior.
- Form usability.
- Dialog sizing.
- Table usability.
- Text scaling.

## 18.5 Accessibility Verification

Verify:
- Contrast.
- Screen-reader labels.
- Focus order.
- Keyboard navigation.
- Touch targets.
- Text scaling.
- Reduced motion.
- Semantic status indicators.

Do not claim WCAG compliance solely because the palette has been checked.

---

# 19. IMPLEMENTATION WORKFLOW FOR AI CODING AGENTS

Before implementing a UI feature, follow this sequence.

## Step 1 — Inspect

Read:
- `PROJECT_GUIDANCE.md`.
- `PROGRESS_TRACKER.md`.
- `01_FOUNDATION_REQUIREMENTS.md`.
- `02_DOMAIN_DATA_MODEL.md`.
- `03_DATABASE_BACKEND.md`.
- This document.
- Relevant feature and architecture context.

Inspect the existing Flutter implementation before modifying files.

## Step 2 — Trace Requirements

Identify:
- Relevant requirement IDs.
- User role and capability.
- User journey.
- Domain entities.
- Lifecycle states.
- Backend contracts.
- Navigation dependencies.
- Responsive requirements.

Do not create a screen merely because a competitor application contains one.

## Step 3 — Define the Screen Contract

For each screen, record:

- Purpose.
- Entry point.
- Required data.
- User actions.
- Navigation destinations.
- Loading state.
- Empty state.
- Error state.
- Success state.
- Offline behavior.
- Authorization dependency.
- Responsive behavior.

## Step 4 — Reuse the Design System

Use existing:
- Theme.
- Color tokens.
- Typography.
- Spacing.
- Components.
- Navigation patterns.
- State presentation.

Do not introduce local styling that conflicts with Harbor Estuary.

## Step 5 — Implement by Vertical Slice

Implement a complete user-visible workflow in a controlled scope:

1. Screen and route.
2. UI state.
3. Application interaction.
4. Repository contract.
5. Loading and failure handling.
6. Responsive layout.
7. Tests.

Use mocks only when the real Phase 03 contract is not ready. Mark mock data clearly and keep it replaceable.

## Step 6 — Validate

Run relevant:
- `dart analyze`.
- Widget tests.
- Unit tests.
- Integration tests where available.
- Responsive checks.
- Accessibility checks.

Do not claim a test passed unless it was actually executed.

## Step 7 — Review and Document

Check:
- Requirement compatibility.
- Domain compatibility.
- Backend contract compatibility.
- Design consistency.
- Security and authorization assumptions.
- Responsive behavior.
- Accessibility.
- Performance.

Update the relevant progress documentation with actual changes and verification evidence.

---

# 20. UI QUALITY ACCEPTANCE CHECKLIST

A UI task is complete only when the relevant criteria pass.

## Visual System
- [ ] Uses Harbor Estuary.
- [ ] Uses the official Light Theme.
- [ ] Uses centralized design tokens.
- [ ] Maintains consistent typography and spacing.
- [ ] Uses consistent icons and component styles.

## Navigation and Interaction
- [ ] Correct role-specific navigation.
- [ ] Correct route guards and destination behavior.
- [ ] Buyer/Seller mode switching behaves correctly.
- [ ] Actions provide appropriate feedback.
- [ ] Destructive actions are handled safely.

## Data and State
- [ ] Uses the approved domain vocabulary.
- [ ] Uses the Phase 03 backend contract.
- [ ] Does not fabricate dynamic data.
- [ ] Handles loading, empty, error, and success states.
- [ ] Distinguishes pending and confirmed operations.
- [ ] Handles offline and synchronization states where applicable.

## Responsive Design
- [ ] Works on compact mobile.
- [ ] Works on standard mobile.
- [ ] Works on tablet.
- [ ] Works on desktop/web where supported.
- [ ] No unintended overflow or clipping.
- [ ] Navigation adapts appropriately.

## Accessibility
- [ ] Sufficient contrast.
- [ ] Semantic labels.
- [ ] Screen-reader support.
- [ ] Text scaling.
- [ ] Visible focus.
- [ ] Adequate touch targets.
- [ ] Reduced-motion support.

## Engineering Quality
- [ ] Reuses components appropriately.
- [ ] Avoids unnecessary dependencies.
- [ ] Avoids direct database access from widgets.
- [ ] Uses Riverpod and GoRouter consistently.
- [ ] Avoids unnecessary rebuilds and large media downloads.
- [ ] Relevant tests have been executed.
- [ ] Progress and verification evidence are recorded.

---

# 21. CHANGE MANAGEMENT

Changes to this design system must be controlled.

Before changing:
- Official colors.
- Typography.
- Navigation hierarchy.
- Role-specific access presentation.
- Responsive breakpoints.
- Shared component behavior.
- Accessibility requirements.

The agent must:

1. Identify the reason for the change.
2. Check affected approved requirements.
3. Check domain and backend dependencies.
4. Identify affected screens and roles.
5. Evaluate accessibility and responsive impact.
6. Update this specification when the change is a system-level decision.
7. Update affected implementation and tests.
8. Record the change and its verification.

Do not silently introduce new features or alter approved business behavior through UI changes.

---

# 22. FINAL DESIGN PRINCIPLES

Lokara must deliver a marketplace experience that is:

- Clear rather than visually crowded.
- Consistent rather than independently styled screen by screen.
- Responsive rather than fixed to one device size.
- Accessible rather than dependent on color or small text.
- Reliable rather than optimistic about unconfirmed operations.
- Modular rather than tightly coupled to presentation widgets.
- Locally relevant without compromising the approved product scope.

The Harbor Estuary design system is shared across Buyer, Seller, and Admin experiences. Each role may use different navigation, information density, and interaction patterns, but all must preserve the same visual identity and engineering standards.

**Core Principle:** Every UI decision must improve usability, clarity, accessibility, and trust while remaining consistent with the approved Phase 01 requirements, Phase 02 domain model, and Phase 03 backend contracts.
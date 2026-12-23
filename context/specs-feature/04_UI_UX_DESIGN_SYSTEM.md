# 04 — UI/UX DESIGN SYSTEM

**Project:** Lokara — Local Marketplace Application  
**Phase:** 04 — UI/UX Design System and Frontend Experience  
**Status:** Approved Phase 01–03 Baseline; Phase 04 Implementation Specification  
**Primary Audience:** Flutter Engineers, UI/UX Designers, AI Coding Agents, and Review Agents  
**Framework:** Flutter / Dart  
**State Management:** Riverpod  
**Navigation:** GoRouter  
**Backend:** Supabase  
**Local Persistence:** Drift / SQLite  
**Design System:** Harbor Estuary — Light Theme  
**Related Specifications:** `01_FOUNDATION_REQUIREMENTS.md`, `02_DOMAIN_DATA_MODEL.md`, `03_DATABASE_BACKEND.md`

---

# 1. PURPOSE, AUTHORITY, AND SCOPE

## 1.1 Objective

Define Lokara's frontend experience, including:

- Application shells and role-based navigation.
- Screen structure and user journeys.
- Responsive layouts.
- Shared components and interactions.
- Forms and client-side validation.
- Loading, empty, error, success, and offline states.
- Accessibility, localization, and UI performance.
- Frontend-to-backend integration requirements.
- UI verification and acceptance criteria.

The goal is a consistent, responsive, accessible, and reliable marketplace experience for Guest, Buyer, Seller, and Admin users.

## 1.2 Specification Authority

Follow this hierarchy:

1. Latest explicit Product Owner decisions.
2. `01_FOUNDATION_REQUIREMENTS.md` — approved product scope and business requirements.
3. `02_DOMAIN_DATA_MODEL.md` — approved entities, relationships, invariants, and lifecycles.
4. `03_DATABASE_BACKEND.md` — authoritative backend contracts and security behavior.
5. This document — screen, navigation, interaction, and frontend requirements.
6. `UI_CONTEXT.md` — official visual identity and shared design tokens.
7. `PROJECT_OVERVIEW.md`, `ARCHITECTURE_CONTEXT.md`, `CODE_STANDARDS.md`, `AGENTS.md`, and `AI_WORKFLOW_RULES.md`.
8. `PROJECT_GUIDANCE.md` and `PROGRESS_TRACKER.md` for current implementation status and evidence.
9. Research findings and agent recommendations.

When documents conflict, do not silently change an approved requirement. Identify the conflict, explain its impact, and request a decision where necessary.

## 1.3 Specification Boundaries

| Document | Owns |
|---|---|
| 01 Foundation | Product scope, roles, user journeys, and business rules |
| 02 Domain | Entities, relationships, invariants, and lifecycle definitions |
| 03 Backend | Database, authorization, RLS, RPCs, Storage, transactions, and synchronization contracts |
| 04 UI/UX | Screens, navigation, visual behavior, interactions, and responsive presentation |
| 05 Feature Implementation | End-to-end feature implementation and orchestration |
| 06 Quality and Release | Integration, testing, security verification, and release |

This document must not redefine database structures, backend authorization, transaction rules, or domain lifecycles.

## 1.4 Phase Dependency

**Phase 01, Phase 02, and Phase 03 are the approved project baseline. Phase 04 consumes these decisions.**

- Phase 01 defines what the product must do.
- Phase 02 defines the domain concepts and valid business lifecycles.
- Phase 03 provides the deployed backend contracts and authoritative data behavior.
- Phase 04 defines how users interact with those capabilities.

Do not reopen, redesign, or independently modify Phase 01–03 decisions during UI implementation.

If a genuine backend contract defect is discovered:
1. Record the evidence and affected UI behavior.
2. Identify the owning Phase 03 contract.
3. Report it through `PROJECT_GUIDANCE.md`.
4. Do not introduce a frontend workaround that weakens security or data integrity.
5. Obtain approval before changing an accepted backend or domain decision.

Visual development may use clearly marked mock data for isolated widget work, but mocks must never be presented as live backend verification.

---

# 2. PRODUCT EXPERIENCE PRINCIPLES

## 2.1 Product Identity

Lokara is a local marketplace initially targeting Balikpapan, East Kalimantan, and Indonesia.

The experience must support:
- Product and store discovery.
- Shopping and checkout.
- Payment and order tracking.
- Seller store and product management.
- Order fulfillment.
- Returns and simulated refunds.
- Platform administration.

The UI should communicate trust, simplicity, local relevance, clear product information, and reliable transaction feedback.

## 2.2 Core UX Principles

1. **Clarity before decoration:** Prioritize product identity, price, availability, store information, and transaction status.
2. **Consistent interaction:** Similar actions must behave consistently across screens.
3. **Progressive disclosure:** Show essential information first; place secondary details in appropriate detail views, tabs, dialogs, or sheets.
4. **Low interaction cost:** Keep frequent actions discoverable and avoid unnecessary steps.
5. **Trust and transparency:** Distinguish pending, confirmed, failed, and unavailable operations.
6. **Responsive by design:** Adapt navigation and content without removing essential functionality.
7. **Backend-consistent presentation:** Never fabricate successful transactions, stock changes, payment results, or verification states.
8. **Accessible by default:** Support text scaling, semantic controls, keyboard navigation, and screen readers.

## 2.3 Marketplace Research

Research of Shopee Buyer, Shopee Seller, Tokopedia Buyer, and TikTok Shop Seller may inform:

- Product discovery and search.
- Product details and variant selection.
- Cart and checkout.
- Address and payment flows.
- Buyer order organization.
- Seller product and order management.
- Fulfillment, returns, notifications, and account settings.

Adopt or adapt useful patterns, not competitor identity or proprietary implementation.

Do not:
- Copy competitor branding, assets, or proprietary UI.
- Treat undocumented APIs or static code findings as verified behavior.
- Add live commerce, digital products, complex promotions, or other excluded features.
- Introduce features only because competitors have them.

Research is supporting evidence, not product authority.

---

# 3. VISUAL DESIGN SYSTEM

## 3.1 Official Identity

Use **Harbor Estuary — Light Theme** across Guest, Buyer, Seller, and Admin experiences.

The official palette, semantic colors, gradients, typography, spacing, radius, and component styling are defined in:

`UI_CONTEXT.md`

That file is the single source of truth for shared visual tokens.

Requirements:
- Preserve every approved Harbor Estuary color value.
- Do not create a competing brand identity.
- Do not introduce dark mode without approval.
- Use centralized theme tokens instead of scattered HEX values.
- Keep visual treatment consistent across all application roles.
- Use gradients selectively and preserve text contrast.
- Use a consistent icon family; do not use emoji as functional icons.
- Use the official Google branding asset for Google authentication.

## 3.2 Flutter Theme

Use the existing centralized Flutter theme and Material 3 where compatible.

The theme must cover:
- ColorScheme.
- Typography.
- Buttons and form fields.
- Cards and surfaces.
- Dialogs and bottom sheets.
- Navigation components.
- Status indicators.
- Focus, disabled, pressed, and loading states.

Inspect the existing implementation before adding or replacing theme files.

Do not create a second theme system or define shared component styles independently inside feature screens.

## 3.3 Typography and Content

Follow `UI_CONTEXT.md` for typography tokens.

Requirements:
- Maintain clear display, headline, title, body, label, and caption hierarchy.
- Keep product names, prices, and transaction information readable.
- Support system text scaling.
- Prevent clipping and overflow.
- Externalize user-facing strings.
- Use Indonesian locale formatting for IDR, dates, times, and numbers.
- Keep messages concise, neutral, and understandable.

## 3.4 Shared Layout Tokens

Use the centralized spacing and radius system in `UI_CONTEXT.md`.

Do not introduce arbitrary spacing, radii, or elevation values when an existing token is suitable.

Use subtle borders and shadows. Do not use elevation or color as the only indicator of hierarchy or state.

---

# 4. APPLICATION SHELL AND USER CAPABILITIES

## 4.1 Supported Experiences

| Experience | Purpose |
|---|---|
| Guest | Public marketplace browsing and authentication entry |
| Buyer | Discovery, shopping, orders, and account management |
| Seller | Store, product, inventory, and fulfillment operations |
| Admin | Platform moderation and operational administration |

One authenticated account may have both Buyer and Seller capabilities.

Admin is a platform-level privilege and must never be self-assigned.

## 4.2 Authentication Entry

Follow the approved Phase 01 authentication scope:

- Google OAuth.
- Email and Password.

Do not add Magic Link, Email OTP, or alternative authentication methods without approval.

Expected entry flow:

1. Display a splash or initialization state.
2. Restore the authentication session.
3. Resolve available capabilities.
4. Restore the last valid application mode where appropriate.
5. Navigate to an authorized destination.

Handle expired sessions and authentication failures clearly.

## 4.3 Guest Experience

Guests may access public marketplace data permitted by backend policies.

When a guest attempts an authenticated action:
- Explain why authentication is required.
- Preserve the intended destination or action when safe.
- Navigate to the approved sign-in flow.
- Return to the intended destination after successful authentication where supported.

Never expose private Buyer, Seller, or Admin information.

## 4.4 Buyer/Seller Mode Switching

Requirements:

1. Switching modes must not require logout.
2. Display the current mode clearly.
3. Provide a predictable mode-switching action.
4. Preserve the authenticated session.
5. Restore the last valid mode where approved.
6. Resolve access from the authenticated capability state.
7. Explain onboarding or verification requirements when Seller access is unavailable.

A frontend mode switch must never grant permissions or modify role assignments.

## 4.5 Admin Access

Admin access must be determined by backend authorization.

- Do not show Admin as a normal Buyer/Seller mode.
- Do not provide self-service Admin privilege assignment.
- Protect Admin routes and data.
- Treat route guards as navigation controls, not security enforcement.
- Follow backend audit requirements for administrative actions.

Admin is web-first through responsive Flutter Web/PWA layouts.

---

# 5. NAVIGATION AND ROUTE STRUCTURE

## 5.1 Buyer Navigation

Primary destinations:

1. Home.
2. Explore.
3. Orders.
4. Account.

Supporting actions:
- Search.
- Cart.
- Notifications.
- Wishlist, where included in the approved scope.

Cart and notifications may be app-bar actions instead of permanent navigation destinations.

## 5.2 Seller Navigation

Primary destinations:

1. Dashboard.
2. Orders.
3. Products.
4. Store.

Supporting actions may include notifications, account, mode switching, and product creation.

Do not add every secondary management feature as a permanent navigation item.

## 5.3 Admin Navigation

Recommended areas:

- Dashboard.
- Users and Sellers.
- Store and Product Moderation.
- Transactions and Operations.

Use a sidebar or navigation rail on wider screens and a suitable compact navigation pattern on smaller screens.

## 5.4 GoRouter Requirements

Use GoRouter as the single navigation solution.

- Centralize route definitions.
- Use named routes where appropriate.
- Separate role-specific route groups.
- Apply authentication and capability guards.
- Handle invalid and unauthorized routes safely.
- Preserve relevant search, filter, and navigation state.
- Support deep links only for approved destinations.
- Avoid unnecessary nested navigation.

Do not access Supabase or Drift directly from route widgets.

## 5.5 Navigation State

Preserve state where it improves the user journey:

- Search query and filters when returning to results.
- Selected tab or order filter where appropriate.
- Relevant scroll position.
- Intended destination during authentication.
- Unsaved form data after recoverable errors.

Do not preserve stale or unauthorized data across account changes.

---

# 6. RESPONSIVE AND ADAPTIVE DESIGN

## 6.1 Official Breakpoints

Use the approved breakpoints:

| Layout | Width |
|---|---:|
| Compact | Below 600 px |
| Medium | 600–839 px |
| Expanded | 840 px and above |

Use centralized breakpoint constants. Do not define competing breakpoint values in individual features.

Use `LayoutBuilder` when component constraints matter more than overall device width.

## 6.2 Compact Layout

- Use compact app bars.
- Use bottom navigation where appropriate.
- Keep primary actions reachable.
- Use scrollable content.
- Avoid unnecessary multi-column forms.
- Use adaptive product grids.
- Respect system insets and keyboard visibility.
- Keep touch targets comfortable.

## 6.3 Medium Layout

- Increase content width and grid columns where appropriate.
- Consider navigation rails or drawers.
- Keep forms readable.
- Use split layouts only when they improve the task.
- Avoid stretching cards beyond their useful reading width.

## 6.4 Expanded Layout

- Use appropriate sidebars or navigation rails.
- Apply maximum readable content widths.
- Use multi-column layouts when they improve information scanning.
- Support mouse, keyboard, and touch.
- Provide visible hover and focus states.
- Avoid excessive empty space.
- Use tables and denser layouts for Admin tasks where appropriate.

## 6.5 Product Grid

Adapt columns to available width:

- Compact mobile: normally 2 columns.
- Larger mobile: 2–3 columns when card content remains readable.
- Tablet: normally 3–4 columns.
- Desktop: flexible grid with a reasonable maximum card width.

Never force a fixed column count that causes overflow or unreadable cards.

## 6.6 Responsive Verification

Inspect representative widths:

- 360 px.
- 390 px.
- 600 px.
- 768 px.
- 1024 px.
- 1280 px or wider.

Verify actual layout, not only widget scaling.

---

# 7. SCREEN AND FEATURE EXPERIENCE REQUIREMENTS

## 7.1 Guest Marketplace

Provide:
- Public Home and Explore.
- Product and Store details permitted by visibility rules.
- Search and category browsing.
- Authentication entry points.
- Clear restrictions for authenticated actions.

Do not expose unpublished products, private media, or restricted Store information.

## 7.2 Buyer Home

Purpose:
- Provide a useful marketplace overview.
- Support quick product discovery.
- Show approved categories and product highlights.
- Provide direct access to search and shopping.

Keep promotional content secondary to useful product information.

Do not fabricate recommendations, discounts, ratings, or stock.

## 7.3 Explore and Search

Support:
- Search input and submission.
- Query preservation.
- Category browsing.
- Approved filters and sorting.
- Loading, empty, error, and retry states.
- Navigation to Product and Store details.

Search results must come from the repository/backend contract.

Where supported by the backend, text and fuzzy matching may be used. Do not silently alter the user's query.

Preserve search state when returning from a Product Detail screen where practical.

## 7.4 Product Listing

Prioritize:

1. Product image.
2. Product name.
3. Current price.
4. Valid discount information.
5. Store identity.
6. Availability.
7. Rating or review summary when reliable and permitted.

Use stable image dimensions and preserve source aspect ratios.

Do not show fabricated discounts, savings, ratings, or availability.

## 7.5 Product Detail

Organize:
- Product image gallery.
- Product name and description.
- Current price.
- Variant and option selection.
- Availability and stock information.
- Store identity.
- Review summary when available.
- Quantity selection.
- Add-to-cart action.

Interaction rules:
- Clearly show selected options.
- Disable unavailable combinations.
- Do not imply unavailable stock can be purchased.
- Display the selected variant's actual price.
- Revalidate price and stock through the backend before order creation.
- Keep the primary purchase action accessible.

Do not infer variant combinations that are absent from the domain model.

## 7.6 Cart

The approved MVP Cart belongs to one Store.

Support:
- Product and variant identity.
- Quantity adjustment.
- Item removal.
- Current price summary.
- Availability feedback.
- Empty state.
- Checkout entry point.

Do not imply that Cart contents guarantee stock reservation.

When prices or stock change:
- Show validated information.
- Explain relevant changes.
- Require correction or confirmation where appropriate.

Prevent duplicate mutations and checkout submissions.

Do not silently combine different Stores into one Order.

## 7.7 Checkout

Present a clear sequence:

1. Review selected items.
2. Select or confirm the delivery address.
3. Select an eligible shipping or pickup option.
4. Review item subtotal and discounts.
5. Review delivery charges.
6. Review the final amount.
7. Confirm order submission.
8. Continue to payment.

The backend remains authoritative for:
- Product and variant availability.
- Current prices.
- Discounts.
- Inventory reservations.
- Address and fulfillment eligibility.
- Final payable amount.
- Order creation.

Never calculate or trust the final payable amount solely in Flutter.

Display validation failures clearly and preserve recoverable user input.

Checkout requires online backend confirmation.

## 7.8 Payment

Approved MVP payment direction:

- Midtrans Snap Sandbox only.
- MockPaymentProvider may be used only for controlled local development and tests.
- No production payment integration.
- No real refund settlement.

UI requirements:
- Initiate payment through the approved backend contract.
- Present the supported Midtrans Snap flow.
- Show pending state clearly.
- Handle success, failure, cancellation, expiration, timeout, and retry.
- Refresh authoritative payment and order state after returning from the gateway.
- Prevent duplicate payment initiation.
- Never store or display sensitive payment credentials.

**A gateway redirect, client callback, or success screen is not proof of payment.**

Only a verified backend result may be presented as confirmed payment.

The UI must not implement its own fraud-status or webhook settlement logic. Those decisions belong to the trusted backend.

## 7.9 Buyer Orders

Use the canonical Order lifecycle from Phase 02 and Phase 03.

| Internal State | Buyer-Facing Label |
|---|---|
| `pending_payment` | Belum Dibayar |
| `processing` | Sedang Diproses |
| `ready_to_ship` | Siap Dikirim |
| `shipped` | Dikirim |
| `delivered` | Selesai |
| `cancelled` | Dibatalkan |

These labels are presentation mappings, not new backend states.

Show:
- Order reference.
- Store.
- Items and variants.
- Historical item prices.
- Total and financial breakdown.
- Current status.
- Relevant timestamps.
- Available actions.

Order details must use historical snapshots, not current Product values, for purchased item identity, price, address, shipping, and discount information.

## 7.10 Order Timeline

Display authoritative order status events chronologically.

Distinguish:
- Completed.
- Current.
- Upcoming, only when useful and clearly predictive.
- Failed or cancelled events where supported.

Use text and icons in addition to color.

Never invent historical events or client-generated status transitions.

## 7.11 Cancellation

Show cancellation actions only when permitted by the current backend/domain state.

- Explain the cancellation consequence.
- Request confirmation for the action.
- Show pending feedback while the operation runs.
- Refresh Order, Payment, and relevant inventory presentation after the backend responds.
- Display the confirmed result only after backend confirmation.

Cancellation must not be treated as an automatic successful refund.

The UI must not directly release reservations, alter payment status, or restore stock.

## 7.12 Returns and Refunds

Keep these concepts separate:

- ReturnRequest: Buyer's return claim.
- ReturnItem: affected purchased items and quantities.
- Refund: financial reimbursement record.
- Shipment: physical fulfillment information.

Requirements:
- Show return actions only when the backend confirms eligibility.
- Follow the approved three-calendar-day return request window after delivery.
- Display request status and permitted next actions.
- Keep refund status separate from Order fulfillment status.
- Support partial refund presentation when returned by the backend.
- Explain that a return approval does not prove a refund has completed.

**MVP refunds are simulated/manual.** Never present a simulated refund as money transferred to the Buyer, and never call a real provider refund endpoint.

## 7.13 Reviews

Follow the approved Review domain:

- Authenticated eligible Buyer only.
- Verified purchase required.
- Review eligibility is based on the relevant completed/delivered purchase.
- One eligible review per Buyer/Product under the approved MVP rule.
- Validate rating and required content.
- Prevent duplicate submissions.
- Show published or saved state only after backend confirmation.

Do not allow reviews for arbitrary products without purchase eligibility.

---

# 8. SELLER EXPERIENCE

## 8.1 Seller Onboarding

Present the approved onboarding and verification process.

Possible presentation states must map to actual backend values, such as:
- Not started.
- Submitted.
- Under review.
- Approved.
- Rejected or action required.

Do not invent verification statuses.

Explain why Seller functionality is unavailable when onboarding, approval, or Store requirements are incomplete.

The UI must never grant Seller capability.

## 8.2 Store Management

MVP supports one primary active Store per Seller.

Support approved operations:
- View and edit Store profile.
- Manage Store logo and cover image.
- Manage description.
- Manage address and location.
- View Store status.
- View verification or moderation status.
- Configure approved operating information.
- Preview the public Storefront where applicable.

Do not introduce multi-Store management or unsupported fields.

Store edits must follow backend ownership and authorization rules.

## 8.3 Seller Dashboard

Prioritize actionable operational information:

- Store status.
- Product/listing summary.
- Orders requiring attention.
- Recent activity.
- Quick product creation.
- Relevant operational alerts.

Display metrics only when backed by actual data.

Distinguish zero values from unavailable or failed queries.

## 8.4 Product Management

Support:
- Product listing and search.
- Product creation and editing.
- Category selection.
- Product images.
- Product options and variants.
- Price updates.
- Stock presentation.
- Publication and moderation status.
- Product deactivation where permitted.

Product and ProductVariant are separate domain concepts.

Do not introduce fields or behavior absent from Phase 01–03.

## 8.5 Inventory

Display:
- Available stock.
- Variant-specific stock where applicable.
- Low-stock warnings where supported.
- Out-of-stock state.
- Update feedback.

Authoritative stock changes must use backend-authorized operations.

Clients must not directly modify inventory balances, reservations, or stock movement history.

Do not optimistically display an authoritative stock change before backend confirmation.

## 8.6 Seller Orders

Prioritize orders requiring Seller action.

Provide:
- Order list and meaningful filters.
- Order details.
- Permitted Buyer and delivery information.
- Item and variant details.
- Fulfillment information.
- Available actions.
- Relevant status history.

Never expose Buyer information beyond the Seller's authorized access.

## 8.7 Fulfillment

The approved MVP supports:

- Seller-defined flat-rate shipping.
- Manual tracking entry.
- Local pickup where supported.

Display:
- Selected fulfillment option.
- Delivery address or pickup information.
- Shipment status.
- Tracking information when available.
- Eligible Seller actions.

Do not add courier aggregator integrations, automatic carrier tracking, or fabricated delivery estimates.

Clearly distinguish manually entered tracking information from carrier-verified tracking.

Only show fulfillment actions allowed by the authoritative Order/Shipment state.

## 8.8 Seller Notifications

Prioritize actionable events:
- New orders.
- Order changes.
- Product moderation results.
- Verification updates.
- Store-related events.

Do not expose unauthorized Buyer information.

---

# 9. ADMIN EXPERIENCE

## 9.1 Admin Principles

Admin screens prioritize operational clarity, data review, and controlled actions.

Use denser information layouts than Buyer screens where they improve administrative work.

Preserve the Harbor Estuary identity.

## 9.2 Admin Dashboard

Show only metrics supported by actual backend data.

Possible sections:
- User and Seller overview.
- Store and Product moderation queue.
- Transaction monitoring.
- Operational alerts.
- Recent administrative activity.

Distinguish zero values from unavailable data.

## 9.3 Moderation

Provide:
- Target entity identity.
- Relevant submission details.
- Current moderation status.
- Supporting evidence where authorized.
- Available actions.
- Confirmation for high-impact decisions.
- Result feedback after backend confirmation.

Administrative actions must follow backend authorization and audit requirements.

## 9.4 Transactions and Operations

Use authoritative backend status for Orders, Payments, Returns, and Refunds.

- Do not modify provider results from the UI.
- Do not directly edit financial records.
- Display history and permitted operational actions.
- Distinguish simulated/manual refund operations from real financial settlement.
- Do not imply that a pending or failed transaction is complete.

## 9.5 Admin Responsive Layout

Desktop:
- Sidebar navigation.
- Tables and filter panels.
- Multi-column detail views.
- Operational summaries.

Mobile and tablet:
- Preserve access to essential tasks.
- Use adaptive cards or horizontally managed data views.
- Avoid unusable wide tables.
- Keep important actions accessible.

---

# 10. SHARED COMPONENTS AND INTERACTION RULES

## 10.1 Component Principles

Reuse existing components before creating new ones.

Shared components must be:
- Configurable.
- Responsive.
- Theme-aware.
- Accessible.
- Consistent with `UI_CONTEXT.md`.
- Independent of unnecessary feature-specific business logic.

Do not create abstractions without meaningful reuse.

## 10.2 Core Component Groups

| Group | Examples |
|---|---|
| Buttons | Primary, secondary, outlined, text, destructive |
| Inputs | Text field, search field, quantity input, dropdown |
| Marketplace | Product card, Store card, category tile |
| Product | Image gallery, variant selector, price display |
| Shopping | Cart item, quantity stepper, checkout summary |
| Transaction | Status badge, order timeline, payment summary |
| Seller | Product row, inventory indicator, order action panel |
| Feedback | Snackbar, banner, dialog, bottom sheet |
| Data | Skeleton, pagination, empty state, error state |
| Navigation | App bar, bottom navigation, rail, drawer |
| Media | Image placeholder, upload preview, retry state |

## 10.3 Buttons and Actions

Every button must have:
- Clear action wording.
- Enabled and disabled states.
- Pressed feedback.
- Loading state for asynchronous operations.
- Accessible label.
- Suitable touch target.

Prevent duplicate submissions while a request is in progress.

Use destructive styling for destructive actions.

Do not disable an entire screen when only one action is pending.

## 10.4 Forms and Inputs

Forms must:
- Use clear labels and required-field indicators.
- Explain expected input.
- Validate basic input format.
- Display field-specific errors.
- Preserve valid input after recoverable failures.
- Support keyboard navigation and visibility.
- Track meaningful unsaved changes.
- Warn before discarding important unsaved data.

Client-side validation improves UX but never replaces backend validation.

Avoid aggressive validation while the user is still typing.

## 10.5 Cards and Interactive Surfaces

Cards must have a clear purpose.

Avoid making an entire card clickable when it contains conflicting actions.

Separate:
- Main navigation.
- Favorite actions.
- Overflow menus.
- Selection controls.

Provide predictable focus, hover, pressed, and selected behavior.

## 10.6 Dialogs and Bottom Sheets

Use dialogs for:
- Destructive confirmations.
- Important decisions.
- Short blocking interactions.

Use bottom sheets for:
- Filters.
- Variant selection.
- Quick actions.
- Supplementary information.

Do not use a dialog for every minor action.

## 10.7 Feedback

Use consistent feedback patterns:
- Snackbar for brief non-blocking results.
- Inline messages for field and section errors.
- Banners for important persistent information.
- Dialogs for decisions requiring user attention.

Never show success before the relevant operation is confirmed.

---

# 11. UI STATES AND OFFLINE BEHAVIOR

## 11.1 Loading

- Use skeletons for content-heavy screens.
- Use local progress indicators for individual actions.
- Use full-screen loading only when the screen cannot safely be used.
- Avoid layout shifts.
- Prevent duplicate submissions.

## 11.2 Empty

Explain:
- What is empty.
- Why it may be empty, when known.
- What the user can do next.

Examples:
- No products found.
- Cart is empty.
- No orders yet.
- No Store created.
- No notifications.

Do not display an empty state when the actual problem is a failed request.

## 11.3 Error

Distinguish:
- Network failure.
- Validation failure.
- Authentication failure.
- Authorization denial.
- Unavailable data.
- Upload failure.
- Payment failure.
- Synchronization failure.

Use understandable messages and safe recovery actions.

Never expose SQL errors, stack traces, internal function names, tokens, or secrets.

Only offer retry when the operation is safe to retry.

## 11.4 Success and Confirmation

Show success only after the relevant operation is confirmed.

Require confirmation for high-impact actions, such as:
- Product deletion.
- Important Store changes.
- Eligible Order cancellation.
- Administrative decisions.

Avoid unnecessary confirmation for minor reversible actions.

## 11.5 Hybrid Offline-First Presentation

Supabase/PostgreSQL is the remote source of truth. Drift/SQLite provides local cache and explicitly permitted pending operations.

The UI must distinguish:
- Cached local data.
- Pending local changes.
- Synchronization in progress.
- Synchronization completed.
- Synchronization failed.
- Data unavailable offline.

Show stale or last-updated information when relevant.

Never present a local pending operation as a confirmed remote transaction.

## 11.6 Online-Only Operations

Require online backend confirmation for:
- Checkout and Order creation.
- Payment initiation and confirmation.
- Inventory adjustment.
- Order transitions.
- Cancellation.
- Refund simulation decisions.
- Seller verification decisions.
- Other privileged administrative actions.

Do not queue these operations as if they were completed.

## 11.7 Stale Data

When cached data is displayed:
- Preserve useful content where safe.
- Indicate staleness when relevant.
- Refresh when appropriate.
- Never present old prices or stock as guaranteed current values.

The UI must follow the freshness and synchronization contracts in Phase 03.

---

# 12. MEDIA AND STORAGE INTERACTIONS

## 12.1 Image Upload Flow

For Product and Store media:

1. Select an approved image.
2. Display a local preview.
3. Validate file type and configured size limits.
4. Show upload progress.
5. Support cancellation where implemented.
6. Handle failure and safe retry.
7. Confirm Storage success before presenting the image as persisted.
8. Refresh the relevant record after successful upload.

Use the existing Storage service and approved backend object-path contract.

## 12.2 Storage Security

Follow the deployed Phase 03 Storage configuration and policies.

- The current Storage implementation uses private image-only buckets.
- Respect configured MIME types and size limits.
- Do not assume that an object is publicly readable.
- Do not construct public URLs for private objects.
- Use authorized signed-URL or repository access where required.
- Never bypass Storage RLS or ownership checks.
- Do not treat a successful local preview as a successful upload.
- Do not expose private verification or evidence media to unauthorized users.

Do not rename buckets or change object paths through UI work.

## 12.3 Image Presentation

- Preserve source aspect ratio.
- Use `BoxFit.cover` for suitable thumbnails.
- Use appropriate image resolution for the display context.
- Cache images where supported.
- Provide loading and failure placeholders.
- Avoid unnecessarily large downloads.
- Prevent layout shifts.
- Provide semantic labels where images convey useful information.

---

# 13. BACKEND AND DOMAIN CONTRACT

## 13.1 Architecture Boundary

Use the approved architecture:

**Presentation → Application → Domain → Data**

Responsibilities:

- Presentation: screens, widgets, UI state, and interaction.
- Application: use cases and workflow orchestration.
- Domain: business concepts and rules.
- Data: repositories, remote/local data sources, and mapping.

Requirements:
- Presentation widgets must not access Supabase or Drift directly.
- Riverpod exposes application state to the UI.
- GoRouter handles navigation.
- Repositories and services own data access.
- Do not duplicate backend business rules in Flutter.

## 13.2 Authoritative Status

Use canonical statuses from Phase 02 and deployed Phase 03 contracts.

Important examples:

**Order states**
- `pending_payment`
- `processing`
- `ready_to_ship`
- `shipped`
- `delivered`
- `cancelled`

**Payment states**
- `pending`
- `processing`
- `paid`
- `failed`
- `expired`
- `cancelled`
- `partially_refunded`
- `refunded`

Payment and Order are separate state machines.

Presentation labels may be localized, but must map to the authoritative values.

Do not create a second state machine for convenience.

## 13.3 Transaction and Inventory Integrity

The backend owns:
- Checkout validation.
- Inventory reservation.
- Inventory consumption and release.
- Payment settlement.
- Order transitions.
- Cancellation.
- Refund simulation.

The UI must:
- Display pending versus confirmed operations clearly.
- Refresh authoritative data after mutations.
- Handle rejected or stale operations.
- Avoid direct stock manipulation.
- Avoid optimistic confirmation of financial or inventory changes.

The deployed payment processing path enforces atomic inventory consumption. A partial failure must not be presented as a successful payment or stock update.

## 13.4 Payment and Webhook Integrity

The deployed Midtrans webhook verifies provider authenticity and processes events idempotently.

UI rules:
- Never process webhook logic in Flutter.
- Never trust a client redirect as payment confirmation.
- Never infer `paid` from a local callback.
- Refresh the authoritative Payment and Order state.
- Handle delayed or out-of-order results without regressing the displayed state.
- Keep retry behavior consistent with the backend idempotency contract.

The UI must not implement fraud-status acceptance rules.

## 13.5 Cancellation and Reservation Integrity

Cancellation is a backend-controlled operation.

- Display cancellation only when currently eligible.
- Do not directly release reservations.
- Do not assume cancellation means a refund succeeded.
- Refresh Order, Payment, and relevant availability after the operation.
- Display the final state returned by the backend.

## 13.6 Refund Integrity

MVP refund operations are simulated/manual.

- Do not call a real Midtrans refund endpoint.
- Do not display a simulated refund as a completed transfer of funds.
- Display partial or full refund state only from backend data.
- Keep ReturnRequest, Refund, Payment, and Order information distinct.
- Do not infer stock restoration from refund status.

## 13.7 Accepted Platform Limitation

The PostGIS `public.spatial_ref_sys` RLS finding is an accepted platform-owned limitation documented in Phase 03.

It does not authorize frontend changes.

Never:
- Weaken application RLS or grants to solve UI issues.
- Expose PostGIS system tables through application screens.
- Add broad client-side database access.
- Modify PostGIS or its dependent objects as part of Phase 04.

---

# 14. LOCALIZATION AND CONTENT

## 14.1 Language

- Indonesian is the primary user-facing language.
- English is the secondary supported language.
- Externalize user-facing strings using the approved localization approach.
- Do not hardcode user-facing text throughout widgets.

## 14.2 Currency and Numbers

Use Indonesian Rupiah conventions.

Requirements:
- Consistent IDR formatting.
- Clear separation between item prices and additional charges.
- Consistent thousands and decimal separators.
- Readable quantity and stock values.
- No fabricated discounts or savings.

Use `intl` or the existing localization utility.

## 14.3 Date and Time

Use localized date and time formatting.

Distinguish:
- Order creation time.
- Payment confirmation time.
- Shipment update time.
- Return/refund update time.
- Review time.
- Last data update time.

Do not substitute one timestamp for another.

## 14.4 Content Tone

Use concise, helpful, and neutral wording.

Avoid:
- Misleading promotional claims.
- Unclear technical jargon.
- Excessive exclamation marks.
- Ambiguous payment or transaction messages.

Use consistent labels for important statuses and actions.

---

# 15. ACCESSIBILITY

## 15.1 Target Standard

Target WCAG 2.2 AA where applicable to Flutter and supported platforms.

## 15.2 Contrast

| Element | Minimum Contrast |
|---|---:|
| Normal text | 4.5:1 |
| Large text | 3:1 |
| Meaningful UI boundaries and graphical indicators | 3:1 where applicable |

Use the contrast guidance in `UI_CONTEXT.md`.

Do not use white text on Accent Amber for normal-sized text.

Recheck contrast when tokens, overlays, or gradients change.

## 15.3 Requirements

- Provide semantic labels for interactive elements.
- Support screen readers.
- Support system text scaling.
- Avoid clipped content at larger text sizes.
- Use adequate touch targets.
- Provide visible focus states.
- Maintain logical focus order.
- Do not communicate meaning through color alone.
- Support keyboard navigation on web and desktop.
- Respect reduced-motion preferences.
- Make dialogs and bottom sheets accessible.
- Provide meaningful labels for informative images.

Do not claim WCAG compliance without actual verification.

---

# 16. MOTION AND ANIMATION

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
- Avoid continuous decorative animations.
- Avoid expensive animation rebuilds.
- Maintain smooth performance on lower-end devices.
- Respect reduced-motion preferences.
- Keep similar interactions consistent.

---

# 17. UI PERFORMANCE

The UI must remain responsive on realistic devices and network conditions.

- Use `const` constructors where appropriate.
- Use lazy builders for large lists and grids.
- Avoid unnecessary widget rebuilds.
- Keep expensive computations outside frequently rebuilt widgets.
- Cache images appropriately.
- Avoid unnecessarily large media downloads.
- Use pagination or incremental loading for large datasets.
- Prevent duplicate network requests and submissions.
- Avoid blocking the UI thread.
- Preserve stable placeholders during loading.
- Dispose controllers and resources correctly.
- Avoid unnecessary nested scrollables.
- Profile expensive screens before speculative optimization.

Do not introduce complex caching or state-management abstractions without a demonstrated need.

---

# 18. UI PLUGIN AND TOOL COLLABORATION

Use the plugin inventory and availability documented in `AGENTS.md`.

Plugins support the workflow; they do not override approved specifications or the existing Flutter architecture.

| Tool / Plugin | Responsibility |
|---|---|
| Mobbin | Research real marketplace UI and interaction patterns |
| UI/UX Pro Max | Evaluate UX patterns, layout, typography, and accessibility |
| Frontend Design | Improve visual hierarchy and frontend quality |
| Impeccable | Review and refine visual consistency and usability |
| Figma | Inspect approved design files, components, variables, and design context |
| VLMKit | Assist supported screenshot-based visual inspection |
| Dart and Flutter | Apply Flutter-specific implementation practices |
| Playwright | Verify browser rendering, responsive behavior, and interactions |
| Chrome DevTools | Inspect runtime layout, console errors, and performance |
| Context7 | Verify current Flutter and package documentation |

Rules:
1. Verify a plugin, skill, MCP server, or command is available before relying on it.
2. Do not invoke every plugin for every task.
3. Use Mobbin as research, not as a replacement for Lokara's visual identity.
4. Use UI/UX Pro Max and Frontend Design to improve the approved design, not redefine it.
5. Use Impeccable for targeted critique, not uncontrolled redesign.
6. Use Figma assets and components only when they match the approved design.
7. Use VLMKit for supported visual inspection; visual analysis does not override specifications.
8. Use Playwright and Chrome DevTools for browser verification.
9. Do not let multiple plugins independently redefine the same palette, typography, or component system.
10. Record material design decisions in the appropriate project documentation.

### Figma Skill Requirements

Before using Figma MCP, follow the required skills:

- `figma-use` before every `use_figma` call.
- `figma-generate-design` alongside `figma-use` for composed screens and visible design changes.
- `figma-design-to-code` before `get_design_context` when implementing a Figma design in code.
- `figma-generate-library` with `figma-use` for reusable design-system foundations and library components.
- Load prototyping or motion skills only when the task requires them.

Inspect existing components, variables, styles, and assets before creating replacements.

Do not modify shared Figma libraries or files without authorization.

---

# 19. IMPLEMENTATION WORKFLOW

Before implementing a UI feature:

## Step 1 — Read Context

Read:
- `PROJECT_GUIDANCE.md`.
- `PROGRESS_TRACKER.md`.
- `PROJECT_OVERVIEW.md`.
- `ARCHITECTURE_CONTEXT.md`.
- `CODE_STANDARDS.md`.
- `AI_WORKFLOW_RULES.md`.
- `AGENTS.md`.
- `UI_CONTEXT.md`.
- `01_FOUNDATION_REQUIREMENTS.md`.
- `02_DOMAIN_DATA_MODEL.md`.
- `03_DATABASE_BACKEND.md`.
- This document.
- Relevant Phase 05 requirements when implementing an end-to-end feature.

Do not assume old progress notes are current. Check the latest verified status.

## Step 2 — Inspect Existing Implementation

Inspect:
- Existing routes and navigation.
- Theme and design tokens.
- Shared widgets.
- Feature screens.
- Riverpod providers.
- Application use cases.
- Repository interfaces and implementations.
- DTOs and domain models.
- Existing tests.

Reuse existing implementation where appropriate.

Do not restructure unrelated code.

## Step 3 — Trace the Requirement

Identify:
- Requirement ID.
- User role and capability.
- User journey.
- Domain entities.
- Canonical lifecycle states.
- Backend contract.
- Required data.
- User actions.
- Authorization dependency.
- Navigation destinations.
- Offline behavior.
- Responsive requirements.

Do not create a screen merely because a competitor has one.

## Step 4 — Define the Screen Contract

For each screen, document:

- Purpose.
- Entry point.
- Required data.
- User actions.
- Navigation destinations.
- Loading state.
- Empty state.
- Error state.
- Success state.
- Offline and stale-data behavior.
- Authorization dependency.
- Responsive behavior.

## Step 5 — Reuse the Design System

Use existing:
- Theme and tokens.
- Typography and spacing.
- Shared components.
- Navigation patterns.
- UI state components.
- Localization utilities.

Do not introduce local styling that conflicts with Harbor Estuary.

## Step 6 — Implement a Vertical Slice

Implement a controlled user-visible workflow:

1. Screen and route.
2. UI state.
3. Application interaction.
4. Repository integration.
5. Loading and failure handling.
6. Responsive behavior.
7. Accessibility.
8. Relevant tests.

Use mocks only for isolated development when required. Clearly identify mock data and keep it replaceable.

## Step 7 — Verify

Run relevant:
- `dart format .`
- `dart analyze`
- `flutter test`
- Widget tests.
- Integration tests where available.
- Browser verification for Flutter Web.
- Responsive and accessibility checks.

Do not claim a test passed unless it was actually executed.

## Step 8 — Review and Document

Check:
- Phase 01 requirement compatibility.
- Phase 02 domain compatibility.
- Phase 03 backend contract compatibility.
- Design consistency.
- Authorization assumptions.
- Responsive behavior.
- Accessibility.
- Performance.

Update `PROGRESS_TRACKER.md` with actual changes, test results, evidence, and remaining blockers.

Do not change Phase 01–03 documents to make a UI implementation appear compliant.

---

# 20. TESTING AND UI VERIFICATION

## 20.1 Widget Tests

Test shared components and important states:

- Enabled and disabled controls.
- Loading states.
- Empty states.
- Error states.
- Success feedback.
- Form validation.
- Text overflow.
- Accessibility semantics.
- Navigation actions.

## 20.2 Screen Tests

Verify:
- Correct content hierarchy.
- Correct route behavior.
- Correct capability visibility.
- Loading and error behavior.
- Responsive layout.
- Long Product and Store names.
- Large prices and quantities.
- Missing images.
- Empty datasets.
- Large text scaling.
- Pending versus confirmed transaction states.

## 20.3 Buyer Journey

Verify:
- Guest marketplace browsing.
- Authentication.
- Product discovery.
- Product detail and variant selection.
- Cart operations.
- Checkout validation.
- Payment handoff and return.
- Authoritative payment refresh.
- Order history and detail.
- Eligible cancellation.
- Return/refund presentation.
- Eligible review flow.

## 20.4 Seller Journey

Verify:
- Seller onboarding and access restrictions.
- Buyer/Seller mode switching.
- Store management.
- Product creation and editing.
- Image upload and failure recovery.
- Variant and inventory presentation.
- Seller order management.
- Fulfillment actions.
- Manual tracking presentation.

## 20.5 Admin Journey

Verify:
- Authorized route access.
- Moderation workflows.
- Transaction monitoring.
- Administrative action feedback.
- Unauthorized access denial.

## 20.6 Responsive Verification

At minimum inspect:
- 360 px.
- 390 px.
- 600 px.
- 768 px.
- 1024 px.
- 1280 px or wider.

Check:
- Overflow and clipping.
- Navigation adaptation.
- Product grid behavior.
- Form usability.
- Dialog sizing.
- Table usability.
- Text scaling.
- Keyboard and focus behavior.

## 20.7 Backend Integration Verification

UI tests do not replace backend security or transaction tests.

Phase 03 has deployed critical and major remediation, including payment amount validation, atomic inventory processing, payment idempotency, webhook event handling, refund consistency, and application function security.

The Phase 03 acceptance suite passed 24/24. However:

- Full Midtrans Sandbox settlement E2E remains dependent on authorized test fixtures.
- Do not claim full payment E2E verification from widget tests or gateway redirects.
- PostGIS `spatial_ref_sys` remains a documented platform-owned limitation.
- Do not weaken RLS or grants to make a UI query work.

Use the latest `PROJECT_GUIDANCE.md`, `PROGRESS_TRACKER.md`, and Phase 03 evidence for the actual verification status.

---

# 21. UI QUALITY ACCEPTANCE

A UI task is complete only when its relevant criteria pass.

## Visual System
- [ ] Uses Harbor Estuary and the official Light Theme.
- [ ] Preserves official palette and semantic tokens.
- [ ] Uses centralized typography, spacing, radius, and component styles.
- [ ] Maintains visual consistency across roles.

## Navigation and Interaction
- [ ] Uses approved role-specific navigation.
- [ ] Uses GoRouter consistently.
- [ ] Enforces correct authentication and capability navigation.
- [ ] Buyer/Seller mode switching preserves the session.
- [ ] Actions provide appropriate feedback.
- [ ] Destructive actions are handled safely.

## Data and State
- [ ] Uses approved Phase 02 domain vocabulary.
- [ ] Uses deployed Phase 03 backend contracts.
- [ ] Does not fabricate dynamic data.
- [ ] Handles loading, empty, error, and success states.
- [ ] Distinguishes pending and confirmed operations.
- [ ] Handles offline and stale data correctly.
- [ ] Does not claim unverified payment or refund success.

## Responsive Design
- [ ] Works on compact mobile.
- [ ] Works on medium layouts.
- [ ] Works on expanded layouts.
- [ ] No unintended overflow or clipping.
- [ ] Navigation and grids adapt appropriately.
- [ ] Web and desktop support keyboard interaction.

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
- [ ] Preserves the approved architecture.
- [ ] No direct Supabase/Drift access from widgets.
- [ ] Uses Riverpod and GoRouter consistently.
- [ ] Avoids unnecessary rebuilds and large media downloads.
- [ ] Relevant tests were actually executed.
- [ ] Progress and verification evidence are recorded.

---

# 22. CHANGE MANAGEMENT

Changes to this specification must be controlled.

For changes to:
- Navigation hierarchy.
- Screen responsibilities.
- Shared component behavior.
- Responsive breakpoints.
- Accessibility requirements.
- Visual identity.
- Role-specific presentation.
- Transaction interaction flows.

The agent must:

1. Identify the reason and affected requirements.
2. Check Phase 01–03 dependencies.
3. Identify affected screens and roles.
4. Evaluate responsive and accessibility impact.
5. Obtain approval for changes to established product decisions.
6. Update this specification when a system-level decision changes.
7. Update implementation and relevant tests.
8. Record evidence in `PROGRESS_TRACKER.md`.

Do not silently add product features, alter business behavior, or modify backend contracts through UI changes.

---

# 23. FINAL DESIGN PRINCIPLE

Lokara must deliver a clear, consistent, responsive, accessible, and trustworthy marketplace experience.

All Guest, Buyer, Seller, and Admin screens share the Harbor Estuary identity while adapting navigation, information density, and interaction patterns to their tasks.

**Every UI decision must improve usability and clarity while remaining fully compatible with the approved Phase 01 requirements, Phase 02 domain model, and deployed Phase 03 backend contracts.**
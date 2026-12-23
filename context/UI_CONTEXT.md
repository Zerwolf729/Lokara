# UI Context

## 1. Purpose and Design Authority

This document defines Lokara's shared visual identity, UI principles, design tokens, reusable component standards, responsive behavior, accessibility, and frontend presentation rules.

Lokara uses **Harbor Estuary — Light Theme** as its official visual identity.

- **Product:** Local marketplace initially targeting Balikpapan, East Kalimantan, and Indonesia.
- **Framework:** Flutter / Dart.
- **State Management:** Riverpod.
- **Navigation:** GoRouter.
- **Architecture:** Presentation → Application → Domain → Data.
- **Primary Language:** Indonesian.
- **Secondary Language:** English.
- **Currency:** Indonesian Rupiah (IDR).

### 1.1 Source-of-Truth Hierarchy

Follow this order when making UI decisions:

1. Latest explicit Product Owner decisions.
2. `01_FOUNDATION_REQUIREMENTS.md` — product scope, roles, features, and business rules.
3. `02_DOMAIN_DATA_MODEL.md` — domain entities, relationships, and lifecycle definitions.
4. `03_DATABASE_BACKEND.md` — authoritative backend contracts and data behavior.
5. `04_UI_UX_DESIGN_SYSTEM.md` — detailed screen, navigation, interaction, and UI specifications.
6. `UI_CONTEXT.md` — shared visual identity and frontend design principles.
7. `PROJECT_GUIDANCE.md`, `ARCHITECTURE_CONTEXT.md`, and `CODE_STANDARDS.md` — implementation guidance.
8. Research findings and agent recommendations.

This document supports the master specifications. It must not redefine product scope, domain rules, database structures, authorization, or backend status lifecycles.

Phase 01–03 are the approved foundation. Phase 04 must consume their established decisions and contracts rather than reopening or independently redefining them.

## 2. Official Visual Identity — Harbor Estuary

### 2.1 Design Direction

- **Theme:** Light Theme.
- **Primary Identity:** Muted Coastal Blue × Deep Jade Green.
- **Brand Personality:** Modern, trustworthy, elegant, fresh, approachable, and locally connected.
- **Visual Inspiration:** Balikpapan's coastal environment, harbor atmosphere, deep water, and surrounding tropical vegetation.

Blue represents trust and reliability. Green represents local economic growth and community connection. Warm amber adds a restrained human touch.

Prioritize usability, readability, consistency, responsiveness, and efficient marketplace interactions.

Do not introduce a dark-only interface or an alternative brand identity. Dark surfaces may only be used for specific components when justified by an actual design requirement.

## 3. Official Color Palette — Harbor Estuary

The following palette is the single source of truth for Lokara's brand colors. Preserve these values unless the Product Owner explicitly approves a change.

### 3.1 Core Color Tokens

| Token | HEX | Primary Usage |
|---|---|---|
| Primary | `#245B78` | Brand identity, primary buttons, active navigation, links |
| Primary Dark | `#16394B` | Pressed states, strong emphasis |
| Primary Light | `#DCEBF1` | Selected backgrounds, informational chips |
| Secondary | `#287462` | Supporting actions, category highlights |
| Secondary Dark | `#1B5145` | Strong green emphasis |
| Secondary Light | `#DCEFE8` | Soft green surfaces and supporting highlights |
| Accent | `#D69A45` | Promotions, special highlights, decorative accents |
| Background | `#F5F8F7` | Main application background |
| Surface | `#FFFFFF` | Cards, dialogs, sheets, content containers |
| Text Primary | `#1E2C33` | Headings and primary content |
| Text Secondary | `#61717A` | Supporting text and metadata |
| Border | `#DCE4E5` | Dividers, outlines, and card borders |

### 3.2 Semantic Colors

| Token | HEX | Usage |
|---|---|---|
| Success | `#287462` | Successful operations and confirmations |
| Warning | `#A96819` | Warnings and attention-required states |
| Error | `#B94343` | Errors, destructive actions, and failures |
| Info | `#245B78` | Informational messages and guidance |

Always accompany semantic colors with suitable text labels or icons. Never communicate order, payment, inventory, or transaction status through color alone.

### 3.3 Color Usage Rules

1. Primary Blue is the dominant brand and interactive color.
2. Secondary Green supports marketplace actions and relevant highlights.
3. Amber is a limited accent, not a competing primary color.
4. White and near-white surfaces dominate the Light Theme.
5. Apply semantic color roles consistently across all screens.
6. Prefer solid colors for essential actions, navigation, prices, and important information.
7. Avoid excessive saturation, unnecessary gradients, and inconsistent color combinations.
8. Do not introduce new brand colors without evaluating their purpose, harmony, and accessibility.

Suggested visual distribution within colored brand/UI elements:

- Primary: 55%.
- Secondary: 25%.
- Neutral: 15%.
- Accent: 5%.

This is a visual guideline, not a mandatory pixel ratio.

## 4. Gradient System

Use gradients selectively for visual emphasis.

| Gradient | Colors | Direction | Recommended Usage |
|---|---|---|---|
| Brand Gradient | `#245B78` → `#287462` | 115° | Hero banners, promotional sections, selected brand highlights |
| Deep Coastal Gradient | `#16394B` → `#245B78` → `#287462` | 135° | Featured campaigns and special promotional areas |
| Soft Surface Gradient | `#DCEBF1` → `#DCEFE8` | 120° | Subtle card backgrounds, category sections, decorative surfaces |

Rules:

- Keep gradients subtle and purposeful.
- Do not apply gradients to every button, card, or screen.
- Preserve sufficient text contrast across the entire gradient.
- Keep product imagery, prices, and useful content visually dominant.
- Prefer solid colors for essential actions and important information.

## 5. Design Tokens and Flutter Theme

Centralize reusable colors, typography, spacing, radii, and component styles.

Suggested logical organization:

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

This is a reference structure, not a requirement to create or move files. Inspect the existing repository first and follow its established architecture.

### 5.1 Implementation Rules

- Define official colors centrally; do not scatter HEX values throughout widgets.
- Use semantic names such as `primary`, `secondary`, `background`, `surface`, `textPrimary`, `textSecondary`, `border`, `success`, `warning`, `error`, and `info`.
- Build Flutter `ThemeData` and `ColorScheme` around Harbor Estuary.
- Use `Theme.of(context)` and centralized tokens for component styling.
- Avoid unexplained hardcoded colors and arbitrary styling.
- Add a documented semantic token only when a genuine UI requirement needs one.
- Keep styling consistent across Buyer, Seller, and Admin interfaces.
- Use Material 3 where compatible with the existing project architecture.
- Customize Material components to follow Harbor Estuary instead of relying on unmodified defaults.

The default application theme remains Light Theme. Do not introduce dark mode as an unapproved redesign.

## 6. Typography

Use a clean, modern sans-serif typeface with good Indonesian language support. Inspect the existing project before adding or replacing a font dependency.

| Role | Recommended Treatment |
|---|---|
| Display | Large promotional headings and major highlights |
| Headline | Page titles and important section headings |
| Title | Card titles, product names, and dialog headings |
| Body | Product descriptions, forms, and general content |
| Label | Buttons, navigation, filters, and compact UI |
| Caption | Timestamps, metadata, and supporting information |

Rules:

1. Maintain consistent font weights and text styles.
2. Establish a clear hierarchy between headings, body text, labels, and metadata.
3. Avoid unnecessarily small text, especially for prices, product names, and transaction information.
4. Support text scaling and accessibility settings.
5. Prevent clipping and overflow on narrow screens.
6. Use tabular or consistently aligned number formatting where useful.
7. Follow Indonesian locale conventions for currency, dates, and numbers.

## 7. Spacing, Shape, and Surface System

Use a consistent spacing scale based on 4-point increments.

### 7.1 Spacing Tokens

| Token | Value |
|---|---:|
| XXS | 4 px |
| XS | 8 px |
| SM | 12 px |
| MD | 16 px |
| LG | 24 px |
| XL | 32 px |
| XXL | 48 px |

Use these tokens consistently for screen padding, cards, form fields, navigation, and section separation.

### 7.2 Border Radius

| Context | Recommended Radius |
|---|---:|
| Small controls and inline elements | 8–12 px |
| Buttons and input fields | 12 px |
| Cards and panels | 16 px |
| Dialogs and large sheets | 20–24 px |

### 7.3 Elevation and Borders

- Prefer subtle borders and restrained shadows.
- Use `#DCE4E5` as the standard border color.
- Maintain clear separation between backgrounds, cards, dialogs, and elevated surfaces.
- Avoid excessive shadows, heavy outlines, and unnecessary decorative effects.
- Do not use elevation as the only indicator of component hierarchy.

## 8. Shared Component Principles

Build reusable Flutter widgets for repeated UI patterns, including:

- Primary, secondary, and destructive buttons.
- Text fields, search fields, and form controls.
- Product cards and product image galleries.
- Store cards and seller information sections.
- Price labels and discount indicators.
- Category chips and filter controls.
- Status badges and transaction indicators.
- Loading indicators and skeleton placeholders.
- Empty states, error states, and retry components.
- Confirmation dialogs and bottom sheets.
- Navigation and responsive navigation controls.

Rules:

1. Inspect and reuse existing components before creating new ones.
2. Keep shared components independent of unnecessary feature-specific business logic.
3. Use centralized design tokens.
4. Support relevant enabled, disabled, loading, pressed, selected, and error states.
5. Use explicit parameters for component customization.
6. Avoid duplicating visual implementations across Buyer, Seller, and Admin screens.
7. Do not create abstractions without meaningful reuse.
8. Follow the existing project structure and `CODE_STANDARDS.md`.

## 9. Marketplace UI Principles

Product discovery, product details, cart, checkout, and order management must present information clearly.

Prioritize:

- Product images and names.
- Clear and prominent prices.
- Valid discount information, when available.
- Store names and relevant store information.
- Product variants and availability.
- Stock information where applicable.
- Delivery or pickup information when relevant.

### 9.1 Product Cards

- Use consistent image proportions.
- Keep product names and prices readable.
- Avoid excessive metadata.
- Display discounts and availability accurately.
- Adapt to available screen width without overflow.
- Provide predictable interaction areas.
- Use image placeholders when media is unavailable.
- Never stretch or distort product images.

### 9.2 Price Presentation

- Make the current selling price visually prominent.
- Show original prices only when a valid discount comparison exists.
- Never fabricate discounts, savings, or price comparisons.
- Format currency consistently using Indonesian Rupiah conventions.
- Distinguish product prices from delivery fees and additional charges.
- Keep multiple prices consistently aligned.

### 9.3 Product Images

- Preserve image aspect ratios.
- Use suitable image fitting, commonly `BoxFit.cover` for thumbnails.
- Provide loading and error placeholders.
- Use appropriately compressed images and image caching where supported.
- Avoid unnecessarily large image downloads.
- Keep image backgrounds from reducing nearby text readability.

## 10. Roles, Authentication, and Navigation

Lokara supports Guest, Buyer, Seller, and Admin experiences.

The UI must reflect the approved role and capability model from Phase 01–03.

### 10.1 Authentication

- Respect the approved Google OAuth and Email/Password authentication flows.
- Do not add Magic Link, Email OTP, or alternative authentication methods without approval.
- Initialize and restore the authentication session before resolving the destination.
- Handle unauthenticated access to protected features with a clear sign-in flow.
- Preserve the intended destination after authentication where supported.
- Never expose private user, store, or administrative data to guests.

### 10.2 Buyer and Seller

One account may have both Buyer and Seller capabilities.

- Switching between Buyer and Seller modes must not require logging out.
- Display the current mode clearly.
- Provide a predictable mode-switching action.
- Preserve valid session state.
- Resolve access from authenticated capabilities.
- If Seller capability is unavailable, explain the required onboarding or verification step.

A frontend mode switch must never grant permissions or modify role assignments.

### 10.3 Admin

Admin is a platform-level privilege.

- Do not expose Admin access as a normal Buyer/Seller mode.
- Do not allow users to assign Admin privileges themselves.
- Follow backend authorization and approved Admin workflows.
- Prioritize responsive Flutter Web/PWA layouts for Admin operations.

### 10.4 Navigation Baseline

Detailed screen and route requirements are defined in `04_UI_UX_DESIGN_SYSTEM.md`.

Recommended primary destinations:

**Buyer**
- Home.
- Explore.
- Orders.
- Account.

Cart, search, and notifications may be supporting actions.

**Seller**
- Dashboard.
- Orders.
- Products.
- Store.

**Admin**
- Dashboard.
- Moderation.
- Transactions.
- Users.

Do not add permanent navigation destinations for every secondary feature.

Use GoRouter as the application's navigation solution. Centralize routes, separate role-specific route groups, and apply authentication/capability guards. Route guards do not replace backend authorization or RLS.

## 11. Responsive Design

Lokara must support compact mobile, standard mobile, large mobile, tablet, desktop, and web layouts.

### 11.1 Official Breakpoints

Use the centralized breakpoints defined in the UI specification:

| Layout | Width |
|---|---:|
| Compact | Below 600 px |
| Medium | 600–839 px |
| Expanded | 840 px and above |

Treat these as layout guidance, not fixed rules for every component. Use `LayoutBuilder` when available component width matters more than device width.

### 11.2 Responsive Rules

- Avoid fixed dimensions when flexible constraints are more appropriate.
- Use `LayoutBuilder`, `MediaQuery`, and adaptive layouts where needed.
- Adapt product grid columns to available width.
- Prevent horizontal overflow, clipping, and overlapping controls.
- Keep forms usable on narrow screens.
- Maintain readable content widths on large screens.
- Use scrollable layouts when necessary.
- Preserve image proportions and text readability.
- Keep mobile touch targets comfortable.
- Support keyboard, mouse, and touch interaction on web and desktop.
- Use bottom navigation on compact layouts where appropriate.
- Consider navigation rails, drawers, or sidebars on larger layouts.

Responsive design must preserve functionality, not merely scale visual elements.

## 12. UI States and User Feedback

Every data-driven screen must explicitly handle the states relevant to its operation.

### 12.1 Loading

- Use skeletons for content-heavy screens.
- Use local progress indicators for individual actions.
- Use full-screen loading only when the entire screen cannot safely be used.
- Avoid layout shifts and duplicate submissions.
- Disable only controls that must not be used during an operation.

### 12.2 Empty

- Explain what is empty and why, when known.
- Provide a useful next action where appropriate.
- Use concise messages and relevant visual indicators.
- Do not show an empty state when data loading actually failed.

### 12.3 Error

Distinguish relevant errors, including:

- Network failure.
- Input validation failure.
- Authentication or authorization failure.
- Unavailable data.
- Image upload failure.
- Payment failure.
- Synchronization failure.

Use understandable messages and safe recovery actions. Never expose SQL errors, stack traces, internal function names, tokens, or secrets.

### 12.4 Success and Confirmation

- Show success only after the relevant operation is confirmed.
- Use consistent success indicators and text labels.
- Require confirmation for destructive or high-impact actions.
- Avoid unnecessary confirmation dialogs for minor reversible actions.

### 12.5 Offline and Synchronization

Lokara uses a hybrid offline-first architecture.

The UI must distinguish:

- Local cached data.
- Pending local changes.
- Synchronization in progress.
- Synchronization completed.
- Synchronization failed.
- Data unavailable offline.

A local change must not be presented as a confirmed remote transaction.

Do not assume payment, authorization, order confirmation, or final inventory operations can be completed offline. Follow the authoritative behavior defined in Phase 03.

When showing cached data, indicate stale or last-updated information where relevant. Do not present old prices or stock as guaranteed current values.

## 13. Backend and Domain Consistency

UI presentation must reflect the approved domain and backend contracts.

- Use canonical domain states from Phase 02 and Phase 03.
- Do not invent database fields, backend statuses, or a separate presentation lifecycle.
- Do not hardcode dynamic marketplace data into production screens.
- Follow the Presentation → Application → Domain → Data architecture.
- Presentation widgets must not access Supabase or Drift directly.
- Use Riverpod to expose application state to the UI.
- Repositories and services own data access.
- Respect authentication and role-based authorization.
- Hidden UI controls are not security enforcement.
- Do not display fabricated stock, prices, ratings, seller information, or transaction statuses.
- Reflect local and remote state differences accurately.
- Use optimistic updates only when safe and recoverable.
- Wait for authoritative confirmation for high-impact operations.

### 13.1 Payment and Fulfillment Presentation

Follow the approved MVP decisions:

- Payment provider: Midtrans Snap Sandbox only.
- Do not present Sandbox payment as production payment.
- Do not display payment success before verified backend confirmation.
- Shipping uses Seller-defined flat-rate options.
- Shipment tracking is manual.
- Local pickup is supported.
- Do not introduce courier aggregator integrations or real refund settlement without approval.

The UI must use actual payment, order, shipment, and refund states defined by the domain and backend specifications.

## 14. Localization and Content

- Indonesian is the primary user-facing language.
- English is the secondary supported language.
- Externalize user-facing strings using the approved localization approach.
- Use Indonesian Rupiah conventions for currency.
- Use consistent localized date, time, number, and quantity formatting.
- Distinguish order creation, payment confirmation, shipment update, and last data update timestamps.
- Use concise, helpful, and neutral wording.
- Avoid technical jargon, misleading promotional claims, and ambiguous transaction messages.

Use the existing localization utilities and dependencies. Do not introduce another localization system without approval.

## 15. Accessibility

Target **WCAG 2.2 AA** where applicable to Flutter and supported platforms.

### 15.1 Minimum Contrast

| Element | Minimum Contrast |
|---|---:|
| Normal text | 4.5:1 |
| Large text | 3:1 |
| Meaningful UI boundaries and graphical indicators | 3:1 where applicable |

Reference contrast values for the official palette:

| Combination | Approximate Contrast |
|---|---:|
| White text on Primary Blue | 7.39:1 |
| White text on Secondary Green | 5.58:1 |
| Dark text on Accent Amber | 5.85:1 |
| White text on Accent Amber | 2.45:1 |

Do not use white text on Accent Amber for normal-sized text.

### 15.2 Accessibility Rules

- Provide semantic labels for interactive elements.
- Support screen readers and accessibility services.
- Support text scaling without clipping.
- Use adequate touch targets.
- Do not communicate important information through color alone.
- Provide visible focus states and logical focus order.
- Support keyboard navigation on web and desktop.
- Respect reduced-motion preferences.
- Ensure dialogs and bottom sheets are accessible.
- Recalculate contrast whenever palette tokens change.
- Check gradient overlays across their lightest and darkest regions.

Do not claim WCAG compliance without relevant verification.

## 16. Motion and Animation

Animations should communicate interaction and state changes, not decorate every screen.

| Interaction | Recommended Duration |
|---|---:|
| Button color transition | 180–220 ms |
| Press feedback | 100–150 ms |
| Card fade/slide | 180–240 ms |
| Highlight transition | 250–350 ms |
| Subtle gradient drift | 6–10 seconds |

Rules:

- Prefer Flutter implicit animations when sufficient.
- Use explicit animation controllers only when justified.
- Avoid unnecessary continuous animations.
- Maintain smooth performance on lower-end devices.
- Avoid expensive animation rebuilds.
- Respect reduced-motion preferences.
- Keep similar interactions consistent.
- Do not fabricate motion merely for decoration.

## 17. UI Performance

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
- Profile expensive screens before applying speculative optimizations.

Do not introduce complex caching or state-management abstractions without a demonstrated need.

## 18. UI Plugin and Tool Collaboration

Use the installed plugin inventory and tool availability documented in `AGENTS.md`. This document defines responsibilities and boundaries, not a second plugin inventory.

Plugins are supporting tools. Approved specifications, Product Owner decisions, and the existing Flutter architecture remain authoritative.

### 18.1 Plugin Responsibilities

| Plugin / Tool | Intended Responsibility |
|---|---|
| `mobbin` | Research real marketplace UI patterns and interaction references. |
| `ui-ux-pro-max` | Evaluate UX patterns, layout options, typography, and accessibility. |
| `frontend-design` | Improve visual composition, hierarchy, and frontend implementation quality. |
| `impeccable` | Review and refine visual quality, consistency, and usability. |
| `figma` | Inspect approved design files, components, variables, and design context. |
| `vlmkit` | Assist visual inspection or screenshot-based analysis when available. |
| `dart-and-flutter` | Apply Flutter-specific implementation practices. |
| `playwright` | Verify browser rendering, responsive behavior, and user interactions. |
| Chrome DevTools | Inspect runtime behavior, layout, console errors, and browser performance. |
| `context7` | Verify current Flutter and package documentation when needed. |

Verify that a plugin, skill, MCP server, or command is available before relying on it. An enabled plugin does not guarantee that every associated tool is available in a session.

### 18.2 Collaboration Rules

1. Read this file and the relevant master specifications before UI work.
2. Use Mobbin to gather relevant workflow references, not to copy a competitor's visual identity.
3. Use UI/UX Pro Max for design evaluation, but preserve Harbor Estuary and approved product decisions.
4. Use frontend-design for implementation quality, not to introduce an unrelated design system.
5. Use Impeccable for targeted critique and refinement, not uncontrolled redesign.
6. Use Figma as the source of approved design context when a relevant file exists.
7. Use VLMKit only for supported visual inspection tasks; visual analysis does not override product or design specifications.
8. Use Flutter-specific tools and documentation for Flutter implementation.
9. Use Playwright and Chrome DevTools for runtime and responsive verification.
10. Do not invoke every plugin for every task. Select only tools that materially help the current work.
11. Do not let multiple plugins independently redefine the same palette, typography, layout, or component system.
12. Record any material design decision and its evidence in the appropriate project documentation.

### 18.3 Figma Skill Requirements

Before using Figma MCP:

- Read the mandatory `figma-use` skill.
- For composed screens or visible design changes, also read and follow `figma-generate-design`.
- For Figma-to-code implementation, read `figma-design-to-code` before retrieving design context.
- For reusable design-system foundations or library components, read `figma-generate-library`.
- Load prototyping or motion skills only when the task requires those capabilities.
- Inspect existing variables, components, styles, and assets before creating replacements.
- Reuse approved design-system tokens instead of hardcoding new values.
- Preserve the existing Flutter architecture when translating a design into code.

Do not modify shared Figma libraries or files without the required authorization.

## 19. Implementation and Change Rules

Before implementing or modifying UI:

1. Read `PROJECT_GUIDANCE.md` and `PROGRESS_TRACKER.md`.
2. Read the relevant Phase 01–03 requirements and backend contracts.
3. Read the relevant sections of `04_UI_UX_DESIGN_SYSTEM.md`.
4. Inspect the existing Flutter screens, widgets, routes, theme, and state management.
5. Reuse existing design tokens and shared components.
6. Identify required loading, empty, error, success, offline, and synchronization states.
7. Preserve existing business logic and navigation unless an approved requirement changes them.
8. Implement the smallest consistent change that satisfies the requirement.
9. Verify layout, interaction, responsiveness, and accessibility.
10. Update relevant documentation when an established UI decision changes.

Do not:

- Introduce an unrelated visual identity.
- Change the official Harbor Estuary palette without approval.
- Scatter arbitrary HEX values throughout widgets.
- Create inconsistent component styles.
- Add unnecessary dependencies.
- Replace working layouts without understanding their behavior.
- Duplicate backend business rules in Flutter.
- Treat competitor references or plugin recommendations as approved requirements.
- Claim responsive or accessibility compliance without verification.

Any proposed change to the official palette, theme direction, or shared design system must be evaluated and approved before widespread implementation.

## 20. Final UI Quality Checklist

Before considering a UI task complete, verify the relevant items:

- [ ] Follows the Harbor Estuary visual identity.
- [ ] Preserves the official color palette and semantic tokens.
- [ ] Uses the Light Theme consistently.
- [ ] Maintains typography, spacing, radius, and surface hierarchy.
- [ ] Reuses shared components where appropriate.
- [ ] Displays accurate product images, names, prices, and availability.
- [ ] Uses approved navigation and role capabilities.
- [ ] Handles loading, empty, error, success, and confirmation states.
- [ ] Reflects actual backend and synchronization states.
- [ ] Does not claim unconfirmed payment or transaction success.
- [ ] Works across the supported responsive breakpoints.
- [ ] Has no unintended overflow or clipped content.
- [ ] Maintains sufficient contrast and accessibility semantics.
- [ ] Supports text scaling and reduced motion.
- [ ] Avoids unnecessary rendering and performance costs.
- [ ] Preserves existing business logic and architecture.
- [ ] Has been tested at relevant screen sizes and interaction states.
- [ ] Has accurate implementation and verification notes in `PROGRESS_TRACKER.md`.

---

**Core Principle:** Lokara must consistently apply the Harbor Estuary identity through a clean, responsive, accessible Light Theme. Every screen should prioritize usability, clear marketplace information, reliable interaction feedback, and consistency across Guest, Buyer, Seller, and Admin experiences.
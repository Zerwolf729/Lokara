# UI Context

## 1. UI Design Direction

Lokara uses **Harbor Estuary** as its official visual identity.

- **Theme:** Light Theme.
- **Primary Identity:** Muted Coastal Blue × Deep Jade Green.
- **Brand Personality:** Modern, trustworthy, elegant, fresh, approachable, and locally connected.
- **Visual Inspiration:** Balikpapan's coastal environment, harbor atmosphere, deep water, and surrounding tropical vegetation.

Blue represents trust, reliability, and professionalism. Green represents local economic growth, freshness, and community connection. Warm amber adds a restrained human touch.

The interface must prioritize usability, readability, consistency, responsiveness, and efficient marketplace interactions.

Do not introduce a dark-only interface or an alternative brand identity. Dark surfaces may only be used for specific components when justified by an actual design requirement.

## 2. Official Color Palette — Harbor Estuary

The following palette is the single source of truth for Lokara's brand colors.

### 2.1 Core Color Tokens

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

### 2.2 Semantic Colors

| Token | HEX | Usage |
|---|---|---|
| Success | `#287462` | Successful operations and confirmations |
| Warning | `#A96819` | Warnings and attention-required states |
| Error | `#B94343` | Errors, destructive actions, and failures |
| Info | `#245B78` | Informational messages and guidance |

Semantic colors must always be accompanied by appropriate text labels or icons. Never communicate order, payment, inventory, or transaction status through color alone.

### 2.3 Color Usage Rules

1. Primary Blue is the dominant interactive and brand color.
2. Secondary Green supports marketplace actions and relevant highlights.
3. Amber is a limited accent, not a competing primary color.
4. White and near-white surfaces dominate the Light Theme.
5. Use consistent semantic color roles across all screens.
6. Prefer solid colors for primary actions, navigation, prices, and important information.
7. Avoid excessive saturation, unnecessary gradients, and inconsistent color combinations.
8. Do not introduce new brand colors without evaluating their purpose, harmony, and accessibility.

Suggested initial distribution within colored brand/UI elements:

- Primary: 55%.
- Secondary: 25%.
- Neutral: 15%.
- Accent: 5%.

This distribution is a visual guideline, not a mandatory pixel ratio.

## 3. Gradient System

Use gradients selectively for visual emphasis.

| Gradient | Colors | Direction | Recommended Usage |
|---|---|---|---|
| Brand Gradient | `#245B78` → `#287462` | 115° | Hero banners, promotional sections, selected brand highlights |
| Deep Coastal Gradient | `#16394B` → `#245B78` → `#287462` | 135° | Featured campaigns and special promotional areas |
| Soft Surface Gradient | `#DCEBF1` → `#DCEFE8` | 120° | Subtle card backgrounds, category sections, decorative surfaces |

Implementation rules:

- Keep gradients subtle and purposeful.
- Do not apply gradients to every button, card, or screen.
- Preserve sufficient text contrast across the entire gradient.
- Product imagery, prices, and useful content must remain the visual priority.
- Prefer solid colors for essential actions and important information.

## 4. Design Tokens and Flutter Implementation

All reusable UI colors, typography, spacing, radii, and component styles should be managed through a centralized design system.

Recommended organization:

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

This is a logical reference structure. Inspect the existing repository before creating, moving, or renaming files.

### 4.1 Color Implementation

- Define official colors centrally rather than scattering HEX values throughout widgets.
- Use semantic names such as `primary`, `secondary`, `background`, `surface`, `textPrimary`, `textSecondary`, `border`, `success`, `warning`, `error`, and `info`.
- Build the Flutter `ThemeData` and `ColorScheme` around Harbor Estuary.
- Use `Theme.of(context)` and shared theme extensions or centralized tokens for component styling.
- Avoid hardcoded colors inside individual screens and reusable widgets.
- If a special color is genuinely required, add a documented semantic token instead of introducing an unexplained HEX value.
- Keep colors consistent across Buyer, Seller, and Admin interfaces.

### 4.2 Theme Configuration

Lokara's default application theme is Light Theme.

- Configure the application to use the light theme consistently.
- Do not automatically introduce dark mode or a dark-only theme.
- Use Material 3 where compatible with the existing project architecture.
- Customize Material components to follow Harbor Estuary rather than relying on unmodified default colors.
- Keep theme configuration centralized and reusable.

## 5. Typography

Typography must be readable, consistent, and suitable for marketplace content.

Use a clean, modern sans-serif typeface with good Indonesian language support. The actual font must be checked against the existing repository before adding another dependency.

Recommended typography hierarchy:

| Role | Recommended Treatment |
|---|---|
| Display | Large promotional headings and major highlights |
| Headline | Page titles and important section headings |
| Title | Card titles, product names, and dialog headings |
| Body | Product descriptions, forms, and general content |
| Label | Buttons, navigation, filters, and compact UI |
| Caption | Timestamps, metadata, and supporting information |

Rules:

1. Use consistent font weights and text styles.
2. Establish a clear hierarchy between headings, body text, labels, and metadata.
3. Avoid unnecessarily small text, especially for prices, product names, and transaction information.
4. Support text scaling and accessibility settings.
5. Prevent clipping and overflow on narrow screens.
6. Use tabular or consistently aligned number formatting where it improves price and quantity readability.
7. Use Indonesian locale conventions for currency, dates, and numbers where appropriate.

## 6. Spacing, Shape, and Surface System

Use consistent spacing and surface hierarchy across the application.

### 6.1 Spacing

Follow a consistent spacing scale based on 4-point increments.

Recommended values:

| Token | Value |
|---|---:|
| XXS | 4 px |
| XS | 8 px |
| SM | 12 px |
| MD | 16 px |
| LG | 24 px |
| XL | 32 px |
| XXL | 48 px |

Use the spacing tokens consistently for screen padding, card content, form fields, navigation, and section separation.

Do not introduce arbitrary spacing values when an existing token is suitable.

### 6.2 Border Radius

| Context | Recommended Radius |
|---|---:|
| Small controls and inline elements | 8–12 px |
| Buttons and input fields | 12 px |
| Cards and panels | 16 px |
| Dialogs and large sheets | 20–24 px |

Use consistent radii for components serving the same purpose.

### 6.3 Elevation and Borders

- Prefer subtle borders and restrained shadows.
- Use `#DCE4E5` as the standard border color.
- Maintain clear visual separation between the background, cards, dialogs, and elevated surfaces.
- Avoid excessive shadows, heavy outlines, and unnecessary decorative effects.
- Do not use elevation as the only indicator of component hierarchy.

## 7. Component Design Principles

Build reusable Flutter widgets for frequently repeated interface patterns.

Common reusable components may include:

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
- Navigation elements and responsive navigation controls.

Rules:

1. Reuse existing components before creating new ones.
2. Keep reusable components independent of unnecessary feature-specific business logic.
3. Use consistent theme tokens for component appearance.
4. Provide clear enabled, disabled, loading, pressed, selected, and error states where applicable.
5. Keep components configurable through explicit parameters.
6. Avoid duplicating the same visual implementation across Buyer, Seller, and Admin screens.
7. Do not create abstractions that add complexity without meaningful reuse.
8. Follow the existing project structure and coding conventions.

## 8. Product and Marketplace UI

Product discovery and comparison are central to Lokara's user experience.

Product-related interfaces should prioritize:

- Product images.
- Product names.
- Clear and prominent prices.
- Discount information when available.
- Store names and relevant store information.
- Product availability and stock indicators.
- Product variants when applicable.
- Location or delivery information when relevant.

### 8.1 Product Cards

Product cards should:

- Use consistent image proportions.
- Maintain readable product names and prices.
- Avoid excessive metadata.
- Display discounts and availability clearly.
- Support different screen widths without overflow.
- Provide a predictable interaction area.
- Use placeholders when product images are unavailable.
- Avoid stretching or distorting product images.

### 8.2 Price Presentation

Prices are important marketplace information.

- Make the current selling price visually prominent.
- Display original prices only when a valid discount comparison exists.
- Do not fabricate discount percentages or savings.
- Format currency consistently using Indonesian Rupiah conventions.
- Distinguish product prices from delivery fees and additional charges.
- Use consistent alignment when displaying multiple prices for comparison.

### 8.3 Images

- Preserve image aspect ratios.
- Use appropriate image fitting, usually `BoxFit.cover` for product thumbnails.
- Provide loading and error placeholders.
- Avoid unnecessary large image downloads.
- Use appropriately compressed images and cached image loading where supported.
- Ensure image backgrounds do not reduce the readability of nearby text.

## 9. Application Layout and Navigation

Lokara has three main application roles:

- Buyer.
- Seller.
- Admin.

Each role may have different navigation structures and interface requirements. Do not force all roles into one navigation layout.

### 9.1 Buyer Interface

The Buyer interface prioritizes product discovery, purchasing, and order management.

Recommended navigation baseline:

- Home.
- Explore or Categories.
- Orders.
- Account.

Cart and notifications may be provided as app-bar actions where appropriate.

### 9.2 Seller Interface

The Seller interface prioritizes store operations and order fulfillment.

Recommended navigation baseline:

- Dashboard.
- Orders.
- Products.
- Store.

Additional features such as inventory, promotions, analytics, and settings should follow the actual approved requirements.

### 9.3 Admin Interface

The Admin interface prioritizes operational monitoring and management.

Recommended navigation baseline:

- Dashboard.
- Moderation.
- Transactions.
- Users.

A sidebar or wider navigation layout may be appropriate on desktop and web screens.

These navigation structures are design baselines. Inspect the actual application and approved product requirements before treating them as finalized navigation specifications.

### 9.4 Responsive Navigation

- Use bottom navigation where appropriate on compact mobile screens.
- Use navigation rails, drawers, or sidebars when suitable for larger screens.
- Preserve navigation hierarchy across screen sizes.
- Avoid excessive navigation items.
- Ensure navigation controls have adequate touch targets.
- Do not rely on color alone to identify the active destination.

## 10. Responsive Design

Lokara must provide a consistent experience across supported screen sizes.

The interface should adapt to:

- Small mobile screens.
- Standard mobile screens.
- Large mobile screens.
- Tablets.
- Desktop and web layouts where supported.

Rules:

1. Avoid fixed dimensions when flexible constraints are more appropriate.
2. Use `LayoutBuilder`, `MediaQuery`, flexible layouts, and responsive breakpoints when needed.
3. Use adaptive grid column counts for product listings.
4. Prevent horizontal overflow, clipped content, and overlapping controls.
5. Keep forms usable on narrow screens.
6. Maintain appropriate content width on large screens.
7. Use scrollable layouts when content exceeds the available viewport.
8. Preserve image proportions and readable text across screen sizes.
9. Keep touch targets comfortable on mobile devices.
10. Test actual layouts at multiple screen widths rather than assuming they are responsive.

Responsive design must preserve functionality, not merely scale visual elements.

## 11. UI States and Feedback

Every data-driven screen should handle its relevant states explicitly.

### 11.1 Loading

- Show a loading indicator or skeleton where appropriate.
- Preserve layout stability during loading.
- Avoid unnecessary full-screen loading when only a small component is updating.
- Prevent duplicate user actions during operations that should only execute once.

### 11.2 Empty

- Explain why the content is unavailable.
- Provide a useful next action where appropriate.
- Use concise messages and relevant icons or illustrations.
- Do not display misleading empty states when data loading has failed.

### 11.3 Error

- Explain the problem in understandable language.
- Provide retry or recovery actions when appropriate.
- Avoid exposing database details, stack traces, secrets, or internal errors.
- Distinguish network errors, validation errors, authorization failures, and unavailable data where possible.

### 11.4 Success and Confirmation

- Provide clear confirmation after meaningful operations.
- Use consistent success indicators and text labels.
- Require confirmation for destructive or high-impact actions.
- Avoid unnecessary success dialogs for minor interactions.

### 11.5 Transaction and Order States

Order, payment, fulfillment, cancellation, and refund states must be presented clearly.

- Use consistent labels and semantic colors.
- Do not invent transaction states.
- Follow the actual backend status model.
- Never imply that an operation succeeded before the backend or relevant local operation confirms it.
- Keep status text understandable to ordinary users.

## 12. Accessibility

Target **WCAG 2.2 AA** where applicable to Flutter and supported platforms.

Minimum contrast requirements:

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

Additional requirements:

1. Maintain readable text sizes and sufficient contrast.
2. Provide semantic labels for interactive elements.
3. Support screen readers and accessibility services.
4. Ensure meaningful touch target sizes.
5. Do not communicate important information through color alone.
6. Support text scaling without clipping or broken layouts.
7. Provide visible focus states where applicable.
8. Respect reduced-motion accessibility preferences.
9. Recalculate contrast whenever palette tokens change.
10. Test gradient overlays against their lightest and darkest regions.

## 13. Motion and Animation

Animations should improve interaction feedback without distracting users.

Recommended durations:

| Interaction | Duration |
|---|---:|
| Button color transitions | 180–220 ms |
| Press feedback | 100–150 ms |
| Card fade/slide | 180–240 ms |
| Highlight transitions | 250–350 ms |
| Subtle gradient drift | 6–10 seconds |

Implementation rules:

- Prefer Flutter's implicit animation capabilities when sufficient.
- Use explicit animations only when they provide meaningful interaction value.
- Avoid unnecessary continuous animations.
- Prioritize smooth performance on lower-end devices.
- Avoid expensive rebuilds and unnecessary animation controllers.
- Respect reduced-motion accessibility preferences.
- Keep animations consistent across similar interactions.

## 14. UI Performance

The UI must remain responsive and efficient, especially on lower-end devices and slower networks.

Requirements:

1. Avoid unnecessary widget rebuilds.
2. Use `const` constructors where appropriate.
3. Use lazy builders for long lists and grids.
4. Load and cache images efficiently.
5. Avoid unnecessarily large images and expensive rendering operations.
6. Keep expensive computations outside frequently rebuilt widget trees.
7. Use pagination or incremental loading for large datasets where appropriate.
8. Provide stable placeholders to prevent layout shifts.
9. Handle asynchronous operations without blocking the UI thread.
10. Verify performance on realistic device and network conditions.

## 15. UI and Backend Consistency

UI presentation must accurately reflect application and backend state.

- Do not hardcode dynamic marketplace data into production screens.
- Use the established repository and state-management architecture.
- Follow Riverpod conventions defined in `CODE_STANDARDS.md`.
- Respect authentication and role-based authorization.
- Do not treat hidden UI controls as security enforcement.
- Reflect loading, success, failure, and synchronization states accurately.
- Do not display fabricated stock, prices, ratings, seller information, or transaction statuses.
- Handle unavailable network data and cached data transparently.
- Keep local and remote state differences understandable when synchronization is pending.

The UI must never claim that a transaction, upload, payment, or synchronization has completed without appropriate confirmation.

## 16. UI Consistency Across Roles

Buyer, Seller, and Admin interfaces must share the same Harbor Estuary design language while maintaining appropriate differences in information density and workflows.

Shared elements:

- Official color palette.
- Typography hierarchy.
- Spacing and radius tokens.
- Button and input styles.
- Status and feedback components.
- Icon style.
- Accessibility standards.

Role-specific elements may differ in:

- Navigation.
- Dashboard layouts.
- Data density.
- Available actions.
- Workflow complexity.
- Information hierarchy.

Do not sacrifice usability merely to make every role look identical.

## 17. Implementation and Change Rules

Before implementing or modifying UI:

1. Inspect the existing screen, widget, and theme implementation.
2. Read relevant requirements from `PROJECT_OVERVIEW.md`, `ARCHITECTURE_CONTEXT.md`, and `CODE_STANDARDS.md`.
3. Reuse existing design tokens and shared components.
4. Identify relevant responsive, loading, empty, error, and success states.
5. Preserve existing business logic and navigation behavior unless the task explicitly requires changes.
6. Implement the smallest consistent change that satisfies the requirement.
7. Verify layout, interaction, and accessibility.
8. Update relevant documentation when a UI decision changes the established design system.

Do not:

- Introduce an unrelated visual identity.
- Use arbitrary HEX colors throughout widgets.
- Create inconsistent component styles.
- Add unnecessary dependencies for simple UI requirements.
- Replace existing working layouts without understanding their behavior.
- Claim responsive or accessibility compliance without verification.
- Introduce unapproved product features merely because they appear in competitor applications.

Any proposed change to the official palette, theme direction, or shared design system must be evaluated against Harbor Estuary and documented before widespread implementation.

## 18. Final UI Quality Checklist

Before considering a UI task complete, verify the relevant items:

- [ ] Follows the Harbor Estuary visual identity.
- [ ] Uses centralized semantic design tokens.
- [ ] Uses the Light Theme consistently.
- [ ] Maintains typography and spacing hierarchy.
- [ ] Uses reusable components where appropriate.
- [ ] Displays product images, names, and prices correctly.
- [ ] Handles loading, empty, error, and success states.
- [ ] Reflects actual backend and synchronization states.
- [ ] Works across supported screen sizes.
- [ ] Has no unintended overflow or clipped content.
- [ ] Maintains sufficient text and component contrast.
- [ ] Supports accessibility semantics and text scaling.
- [ ] Uses motion only when it improves usability.
- [ ] Avoids unnecessary rendering and performance costs.
- [ ] Preserves existing navigation and business logic.
- [ ] Has been tested at relevant screen sizes.
- [ ] Has accurate implementation and verification notes in `PROGRESS_TRACKER.md`.

---

**Core Principle:** Lokara's UI must consistently apply the Harbor Estuary identity through a clean, responsive, accessible Light Theme. Every component should prioritize usability, clear marketplace information, reliable interaction feedback, and consistency across Buyer, Seller, and Admin experiences.
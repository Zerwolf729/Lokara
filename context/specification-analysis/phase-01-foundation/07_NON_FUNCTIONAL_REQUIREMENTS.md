# Non-Functional Requirements — Phase 01

**Source:** `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md` §9  
**Status:** Analyzed and structured for Product Owner review

---

## 1. Quality Attributes Baseline

| ID | Attribute | Requirement Summary |
|---|---|---|
| NFR-01 | Usability | Intuitive core workflows, actionable error messages, distinct primary actions. |
| NFR-02 | Responsiveness | Mobile-first (Buyer/Seller); desktop-friendly (Admin PWA); no fixed-width layouts. |
| NFR-03 | Performance | Paginated list loading, image optimization, backend-heavy logic, caching. |
| NFR-04 | Security | Supabase Auth/RLS, no client-side keys, backend validation, least privilege, data protection. |
| NFR-05 | Reliability | Atomic transactions, idempotent payment/webhooks, state-transition validation. |
| NFR-06 | Accessibility | WCAG 2.2 AA contrast, touch targets, screen-reader labels, no color-only status. |
| NFR-07 | Maintainability | Feature-first modularity, no global mutable state, logic-presentation separation, testability. |
| NFR-08 | Localization | Indonesian primary; locale-aware IDR, dates, addresses. |
| NFR-09 | Connectivity | Meaningful offline feedback, no duplicate submission, no offline transaction claim. |

---

## 2. Detailed Requirement Specifications

### 2.1 Usability (Spec §9.1)
- Core workflows (discovery, cart, checkout, fulfillment) understandable without manuals.
- Visual hierarchy separates primary/supporting actions.
- Full UI state support: Loading, empty, success, error.
- Error messages must explain "what happened" and "next steps".

### 2.2 Responsiveness & Accessibility (Spec §9.2, §9.6)
- **Responsive:** Mobile-first (360–430dp). Admin is web-first responsive.
- **Accessibility:** 4.5:1 contrast, 44dp+ touch targets, screen-reader labels, text scaling, no critical status by color alone (e.g., must pair icon + label).

### 2.3 Performance (Spec §9.3)
- No unnecessary network requests; pagination mandatory for products/orders.
- Optimize images at source; avoid large memory-bound decodes.
- Business logic (price calculation, stock reservation) = backend-only.
- Minimize Flutter rebuilds.

### 2.4 Security (Spec §9.4)
- **No secrets in client:** Private provider keys belong in Edge Function secrets, not `lib/`.
- **Backend authority:** Frontend cannot grant itself roles, prices, inventory adjustments, or payment success.
- **Data boundaries:** RLS enforced by `auth.uid()` / `store.owner_id`.
- **Validation:** Server-side validation for all input (forms, uploads, checkout, reviews).

### 2.5 Reliability & Data Integrity (Spec §9.5, BR-07, BR-08)
- **Inventory integrity:** No negative stock. Concurrent checkout must not oversell.
- **Transaction atomicity:** Multi-row updates (e.g., checkout/cancellation) must succeed or fail as one.
- **Idempotency:** Payment/webhook retries must not duplicate orders/payments (idempotency keys required).

### 2.6 Localization (Spec §9.8)
- Indonesian primary. English UI strings must be architecture-supported.
- Integer IDR arithmetic throughout the domain.
- Locale-aware number/date/address formats.

### 2.7 Connectivity (Spec §9.9)
- **Rule:** Transactional/sensitive ops (checkout, payment, order mutation) depend on network connectivity.
- **Constraint:** Offline transactional support is DEFERRED.
- **UX requirement:** Do not silently fail or attempt to cache an invalid state. Indicate clearly if connectivity is required to complete an operation.

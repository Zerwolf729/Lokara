# Open Questions and Assumptions — Phase 01

**Source:** `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md` §11, §6.7, §6.13, §6.9, §4.4  
**Status:** APPROVED — all OQ-01..OQ-10 decisions delegated by the Product Owner per `PROJECT_GUIDANCE.md` §7

---

## 1. Open Product Decisions (from Spec §11)

| ID | Decision | Current Recommendation | Status | Downstream Impact | Affected Requirements |
|---|---|---|---|---|---|
| OQ-01 | Payment gateway provider | Midtrans Snap Sandbox via Supabase Edge Functions; provider-neutral Payment domain with `PaymentProvider` abstraction + `MidtransPaymentProvider` sandbox adapter + `MockPaymentProvider` fallback | **APPROVED — Guidance §7.1 (delegated)** | Provider-agnostic interface designed; provider-specific implementation isolated behind the abstraction. | FR-AUTH (related), §6.7, BR-11, BR-14, F-PAY-01 |
| OQ-02 | Shipping model | Seller-defined flat-rate options + manual tracking for MVP; `ShippingOption` entity with immutable transaction snapshots | **APPROVED — Guidance §7.2 (delegated)** | Shipping fee calculation and fulfillment UX modeled per approved policy; no real-time courier API required. | §6.13, BR-18, F-PLT-03, F-PAY-01 (order total) |
| OQ-03 | Admin delivery format | Responsive Flutter Web/PWA, web-first | **APPROVED — Guidance §7.3 (delegated)** | Admin UI targets web/PWA as primary within the single Flutter codebase. | §4.4, F-ADM-01…04 |
| OQ-04 | Push notification provider | FCM behind a provider abstraction; in-app notifications are primary | **APPROVED — Guidance §7.4 (delegated)** | Notification records persisted as source of truth; FCM optional adapter; notification failure must not roll back orders/payments. | §6.14, F-PLT-01 |
| OQ-05 | Category taxonomy | Two-level category hierarchy with controlled seed data | **APPROVED — Guidance §7.5 (delegated)** | Category/Subcategory entities with stable IDs/slugs; deeper nesting prevented in MVP. | §6.2, F-CAT-03 |
| OQ-06 | Store ownership | One primary Store per Seller in MVP; enforced by backend/database constraints | **APPROVED — Guidance §7.6 (delegated)** | Seller-to-store cardinality modeled 1:1 for MVP; multi-store deferred. | §6.11, BR-02, F-SEL-01 |
| OQ-07 | Localization | Indonesian as primary, English as secondary; canonical domain values language-independent | **APPROVED — Guidance §7.7 (delegated)** | Localization resources used; no hardcoded UI strings; IDR currency; state codes unchanged across locales. | §9.8, all UX |
| OQ-08 | Local pickup | Local pickup adopted in MVP as a separate fulfillment method; not modeled as a courier Shipment | **APPROVED — Guidance §7.8 (delegated)** | Pickup modeled at checkout, order snapshot, and fulfillment lifecycle; optional Store pickup flag. | §8.3, F-PLT-03 |
| OQ-09 | Cancellation and refund policy | Simulated, explicitly simulated MVP policy; real financial refund execution excluded | **APPROVED — Guidance §7.9 (delegated)** | Cancellation, return, refund request workflows modeled with Admin review and simulated settlement; real provider endpoints not called. | §6.9, BR-19, F-ORD-03, F-ORD-04, F-ADM-03 |
| OQ-10 | Seller verification requirements | Simple Admin-managed academic verification; draft Store allowed before verification | **APPROVED — Guidance §7.10 (delegated)** | `StoreVerification` lifecycle (pending review → approve/reject → activation) modeled; unverified sellers may not publish products or receive orders. | §4.3.A, FR-AUTH-05, F-AUTH-04, F-ADM-01 |

### Additional REA-sourced decisions delegated by the Owner (Guidance §7.1–7.2)

| ID | Decision | Source | Status | Basis |
|---|---|---|---|---|
| DEC-020 | Payment vendor selection — Midtrans Snap Sandbox as first adapter | `08-lokara-product-decisions/dec-020-payment-gateway.md` | APPROVED — Guidance §7.1 (delegated) | Owner delegated DEC-020 as part of OQ-01; evidence-based recommendation confirmed as approved product direction. |
| DEC-021 | Courier scope — seller-defined flat-rate shipping for MVP | `08-lokara-product-decisions/dec-021-courier-scope.md` | APPROVED — Guidance §7.2 (delegated) | Owner delegated DEC-021 as part of OQ-02; evidence-based recommendation confirmed as approved product direction. |

**Note:** All OQ-01..OQ-10 and DEC-020/DEC-021 are now APPROVED under the Owner's explicit delegation recorded in `PROJECT_GUIDANCE.md` §7 and §8.1. Per §8.1: "Do not keep them marked OPEN merely because an older document has not yet been updated." Open OQ rows were replaced by these APPROVED rows; no product decision remains unresolved in this analysis.

---

## 2. Assumptions Made in This Analysis

These are analysis-time assumptions, not approved requirements. Each must be validated during Phase 02+/implementation.

| Assumption ID | Assumption | Basis | Risk if Wrong |
|---|---|---|---|
| ASM-01 | Checkout "single-store" constraint applies to the cart, meaning one store per cart/checkout. | Spec §5.1.C "single-store checkout in the MVP"; BR-06. | If multi-store is required earlier, checkout validation and order grouping must change. |
| ASM-02 | A "purchasable variant" is the transactional unit when variants exist; non-variant products use product-level price/stock. | Spec §6.3 "Treat a variant as the purchasable unit when variants exist." | If every product must have ≥1 variant, data model changes in Phase 02/03. |
| ASM-03 | The buyer order timeline shown is the fulfillment state machine; payment status is displayed separately. | Spec §6.8, §7.1 "Keep payment status separate from fulfillment status." | If combined, UI and order state modeling must change. |
| ASM-04 | "Delivered" requires trusted confirmation; the exact mechanism is not yet defined. | Spec §7.1 "Verified delivery or approved confirmation process." | Could affect review eligibility (BR-15), payouts, and cancellation rules. |
| ASM-05 | Admin approval/rejection of seller verification is the minimum gate for seller publication. | Spec §6.11/§8.2, BR-16. | If partial verification exists (e.g., approved for drafts only), state model must expand. |
| ASM-06 | Money is integer IDR throughout — no floating-point anywhere, including future discount math. | Spec §2.3, §7.3. | Percentage discounts need defined rounding (spec §7.3). |
| ASM-07 | "Notifications" are an outbound side-effect, never a transaction state source. | Spec §6.14 "Notifications must not be the sole source of truth." | If clients rely on notifications alone, unverified state can be displayed. |
| ASM-08 | Guest browsing is read-only and never persists cart state across sessions. | Spec §4.1 restricted capabilities. | Persisting guest carts would require a cart merger flow at login. |
| ASM-09 | The MVP has no native Admin mobile app; Admin is web/PWA. | Spec §4.4 "A separate native Admin mobile application is not required." | If mobile admin is needed, F-ADM-* UI work changes. | 
| ASM-10 | Lokara does not reuse competitor APIs/SDKs or architectures (RN/Lynx), even if they appear convenient. | Spec §5.3, §10.5. | Violating this would breach the explicit exclusion list. |

---

## 3. Conflicts and Ambiguities Found

### 3.1 Specification internal inconsistencies

| ID | Location | Issue | Recommended Resolution |
|---|---|---|---|
| CONF-01 | §1.3 (line 72) | Inline editor artifact: `\| MVP \| Required for the first usable release. \|PROJECT_GUIDANCE.md` — a file reference is embedded in the table row, likely a corrupted paste. | Resolved 2026-12-17: master spec §1.3 now contains a clean `| MVP | Required for the first usable release. |` row; stray token removed. |
| CONF-02 | §1.2 (line 63) | "Record the conflict in ``" — empty inline reference (file name missing). | Resolved 2026-12-17: master spec §1.2 now reads "Record the conflict in `PROJECT_GUIDANCE.md`". |
| CONF-03 | §6.8 / §7.1 | Order lifecycle stated as `pending_payment` in §6.8 but the trace refers to `unpaid` in REA evidence (`buyer.unpaid`). These are synonymous in intent — clarify the canonical state name. | Resolved 2026-12-17: master spec §6.8 documents `pending_payment` as canonical with `unpaid` retained only as an evidence-side alias. |
| CONF-04 | §5.1.E vs §6.9 | MVP lists "basic dispute and return/refund request foundation" but §6.9 and OQ-09 hold the policy OPEN. | Resolved 2026-12-17: master spec §5.1.E scopes MVP to the foundation with automated processing/policy enforcement deferred; OQ-09 is now APPROVED per Guidance §7.9 (simulated MVP policy, real execution excluded); §11 rewritten to record approvals. No refund policy invented. |

### 3.2 Cross-document inconsistencies (context files)

| ID | Document | Issue | Affected Specs |
|---|---|---|---|
| CONF-05 | `PROJECT_GUIDANCE.md` §7 / §2 | References `context/references/rea-research/` — actual research directory is `rea-research-references/` at repository root. RESOLVED 2026-12-17: §7 table and location listings corrected to `rea-research-references/`. | Doc reference path; Phase 01 traceability |
| CONF-06 | `PROGRESS_TRACKER.md` | Was a blank template ("Not started / To be determined") with no completed items. RESOLVED 2026-12-17: tracker now records the actual Phase 01 state. | All phases now have a tracking baseline |
| CONF-07 | `ARCHITECTURE_CONTEXT.md` §3 | Prescribes `lib/app|core|features` structure; not yet present in code. | Informational only for Phase 01; relevant to Phase 05. |
| CONF-08 | `UI_CONTEXT.md` §2 | Harbor Estuary palette mandated; app code currently uses template purple. | Phase 04/05 implementation, not Phase 01. |

---

## 4. Gaps Requiring Resolution Before Later Phases

| ID | Gap | Blocks | Required Action |
|---|---|---|---|
| GAP-01 | Specs 03–06 are empty (0 bytes) | Phase 03+ work | Owner to authorize authoring sequence. |
| GAP-02 | Phase 02 analysis deliverables | Phase 03 input | Resolved 2026-12-17: `context/specification-analysis/phase-02-domain/` 01–11 and 6 diagrams populated. |
| GAP-03 | REA runtime flows for seller/order not collected; emulator crashes documented | Identification of unexpected reference behaviors | Mark clearly NOT TESTED; do not assume reference behavior. |
| GAP-04 | Payment and shipping commercial terms not confirmed | Final policy | Owner decision on OQ-01/OQ-02. |
| GAP-05 | Seller verification information requirements undefined | Seller onboarding UI / backend validation | Owner decision on OQ-10. |
| GAP-06 | Cancellation/refund policy undefined | Return/refund workflows | Owner decision on OQ-09. |

---

## 5. Questions I Ordered Not to Fabricate

- Exact payment webhook status semantics (OQ-01).
- Exact shipping fee rules and delivery carrier list (OQ-02).
- Exact seller verification document checklist (OQ-10).
- Exact refund eligibility windows and percentages (OQ-09).
- Whether store supports multiple owners/staff in MVP (OQ-06 says one store; staff membership is deferred).

These remain open. No answer has been invented in this analysis.

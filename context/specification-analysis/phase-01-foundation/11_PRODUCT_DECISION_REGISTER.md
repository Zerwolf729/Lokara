# Product Decision Register — Phase 01

**Source:** `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md` + REA research (`feature-decision-register.md`, DEC-020, DEC-021)  
**Status:** Analyzed and structured for Product Owner review

---

## 1. Register Scope

This register consolidates **all product decisions** that affect Lokara's foundation scope — those derived from the master spec, from the REA research archive, and from the analysis conducted for Phase 01. It does **not** silently close any OPEN decision.

Decision classification: **APPROVED** / **PROPOSED** / **INVESTIGATING** / **DEFERRED** / **REJECTED** / **SUPERSEDED**.

---

## 2. Decisions from Master Spec (Phase 01)

Baseline status note: master spec 01 is a **proposed** baseline requiring Product Owner review (spec header). DS rows are therefore "IN SPEC — awaiting PO approval" rather than "approved".

| ID | Decision | Classification | Rationale | Affected Specs |
|---|---|---|---|---|
| DS-01 | Lokara is a local-first marketplace for Balikpapan + East Kalimantan, extensible nationally. | APPROVED (in spec) | Product vision §2.1. | All specs |
| DS-02 | Indonesian primary language, integer IDR money. | APPROVED (in spec) | §2.3, §9.8. | All specs |
| DS-03 | Buyer/Seller coexistence on one account. | APPROVED (in spec) | §4.3, BR-01. | 02, 03 |
| DS-04 | Guest public browsing allowed; transactional actions require auth. | APPROVED (in spec) | §4.1, FR-AUTH-06. | 03, 05 |
| DS-05 | Order lifecycle: `pending_payment → processing → ready_to_ship → shipped → delivered` (+ `cancelled`). | APPROVED (in spec) | §6.8, §7.1. | 02, 03, 05 |
| DS-06 | Payment status separate from fulfillment status. | APPROVED (in spec) | §6.7, §6.8. | 02, 03 |
| DS-07 | Stock never negative; oversell prevention via atomic server-side ops. | APPROVED (in spec) | BR-07, BR-08. | 03, 05 |
| DS-08 | Checkout totals server-calculated; client totals ignored. | APPROVED (in spec) | BR-09, §7.3. | 03, 05 |
| DS-09 | Duplicate requests prevented via idempotency. | APPROVED (in spec) | BR-10, BR-11. | 03, 05 |
| DS-10 | Live streaming, content-driven selling, missions, RN/Lynx stacks, competitor APIs excluded. | APPROVED (in spec) | §5.3. | All specs |
| DS-11 | Multi-store cart, chat, voucher engine, digital vertical, advanced analytics deferred. | APPROVED (in spec) | §5.2. | All specs |
| DS-12 | Offline transactional support deferred. | APPROVED (in spec) | §5.2, §9.9. | 03, 05, 06 |
| DS-13 | Admin is Lokara-specific (not a competitor reverse-engineered feature). | APPROVED (in spec) | §4.4. | 03, 04, 05 |

---

## 3. REA Research Decisions Adopted as Lokara Product Decisions

These are research-level decisions that align with and reinforce the Phase 01 spec. They remain subject to owner sign-off for any vendor/commercial choice.

| ID | Decision | REA Source | Phase 01 Status | Reasoning |
|---|---|---|---|---|
| PD-B01 | 5-state order lifecycle with explicit DB state machine | REA §1 | ADAPT — ADOPTED | Mirrors observed buyer states; explicit processing stage for seller ops. |
| PD-B02 | Server-side pre-checkout validation | REA §1 | ADOPT — ADOPTED | Adopt pattern; no private API reuse. |
| PD-B03 | Core cart with item counts; single-store in MVP | REA §1 | ADOPT — ADOPTED | Matches §6.5 MVP constraint. |
| PD-B04 | Single address model (avoid duplicate address systems) | REA §1 | ADAPT — ADOPTED | Reduces complexity; locale-aware. |
| PD-B05 | Digital recharge vertical | REA §1 | DEFER — DEFERRED | Out of MVP scope (§5.2). |
| PD-B06 | Simple favorites table (buyerId + productId) | REA §1 | ADAPT — ADOPTED | Matches §6.4 wishlist. |
| PD-B07 | Verified-purchase reviews with buyer-only write access | REA §1 | ADAPT — ADOPTED | Matches §6.10, BR-15. |
| PD-B08 | Full voucher/promotion engine | REA §1 | DEFER — DEFERRED | Matches §5.2. |
| PD-B09 | Buyer-seller chat | REA §1 | DEFER — DEFERRED | Matches §5.2. |
| PD-B10 | Live commerce | REA §1 | EXCLUDE — EXCLUDED | Matches §5.3. |
| PD-B11 | Deep-link shortener | REA §1 | DEFER — DEFERRED | Not in MVP scope. |
| PD-B12 | Search with pagination (contract to define) | REA §1 | ADAPT — ADOPTED | Matches §6.2. |
| PD-B13 | Order + store notifications (FCM proposed) | REA §1 | ADAPT — ADOPTED | Matches §6.14. |
| PD-S01 | Structured seller onboarding + verification | REA §2 | ADAPT — ADOPTED | Matches §4.3.A, §6.11. |
| PD-S02 | Product creation with variants and images | REA §2 | ADAPT — ADOPTED | Matches §6.12, Storage-based images. |
| PD-S03 | Inventory/stock atomic decrement on order | REA §2 | ADOPT — ADOPTED | Matches BR-07, BR-08. |
| PD-S04 | Order processing and fulfillment states | REA §2 | ADOPT — ADOPTED | Matches §6.8, §7.1. |
| PD-S05 | Delivery/shipping: flat-rate MVP + manual tracking | REA §2 | ADAPT — ADOPTED (policy APPROVED, Guidance §7.2) | Matches §6.13; OQ-02/DEC-021 approved. |
| PD-S06 | Store settings: business hours, holiday mode | REA §2 | ADAPT — ADOPTED | Matches §6.11, §8.2. |
| PD-S07 | Chat-driven order selection | REA §2 | DEFER — DEFERRED | Tied to chat (§5.2). |
| PD-S08 | Media clip / theme editors / try-on | REA §2 | EXCLUDE — EXCLUDED | Heavy media SDK surface. |
| PD-S09 | Advanced analytics dashboard | REA §2 | DEFER — DEFERRED | Basic summaries only (§4.3.E). |
| PD-S10 | Missions/rewards/content-driven selling | REA §2 | EXCLUDE — EXCLUDED | Matches §5.3. |
| PD-X01 | Admin dashboard (independent) | REA §3 | ADAPT — ADOPTED | Lokara-specific (§4.4). |
| PD-X02 | Role-based navigation | REA §3 | ADOPT — ADOPTED | Matches FR-AUTH-03/04. |
| PD-X03 | Role assignment integrity (server-only) | REA §3 | ADOPT — ADOPTED | Matches BR-21. |
| PD-X04 | Admin audit trail | REA §3 | ADOPT — ADOPTED | Matches BR-20. |
| PD-A01 | Mobile stack: Flutter + Dart | REA §4 | ADOPT — ADOPTED | Project direction. |
| PD-A02 | Backend: Supabase (Postgres, Auth, Storage, Edge Functions) | REA §4 | ADOPT — ADOPTED | Project direction. |
| PD-A03 | Authorization: PostgreSQL RLS + backend validation | REA §4 | ADOPT — ADOPTED | Security requirement. |
| PD-A04 | Order state machine DB-enforced | REA §4 | ADOPT — ADOPTED | Matches §7.1. |
| PD-A05 | Modular feature namespaces | REA §4 | ADOPT — ADOPTED | Matches §10.2 feature map. |
| PD-A06 | Payment provider integration | REA §4 | INVESTIGATE → ADOPTED (DEC-020 approved, Guidance §7.1) | Midtrans Snap Sandbox first adapter; MockPaymentProvider fallback. |
| PD-A07 | Chat and live commerce infrastructure | REA §4 | DEFER / EXCLUDE — ALIGNED | Matches §5.2/§5.3. |

---

## 4. Vendor / Commercial Decisions (APPROVED by Owner Delegation)

| ID | Decision | Recommendation | Status |
|---|---|---|---|
| DEC-020 | Payment gateway | Midtrans Snap Sandbox via Edge Functions (with provider-neutral Payment domain and MockPaymentProvider fallback) | **APPROVED — Guidance §7.1 (delegated)** |
| DEC-021 | Courier/shipping scope | Seller-defined flat-rate + manual tracking (upgrade path to aggregator) | **APPROVED — Guidance §7.2 (delegated)** |

**Approved direction:** these vendor decisions are recorded as approved product direction under the Owner's explicit delegation in `PROJECT_GUIDANCE.md` §7 and §8.1. Provider-specific implementation remains an academic/sandbox scope per §7.1 (do not implement live commercial payment processing).

---

## 5. Decisions Proposed but Not Approved (from Spec §11 / analysis)

| ID | Decision | Classification | Rationale |
|---|---|---|---|
| OQ-03 | Admin delivery format: responsive PWA | APPROVED — Delegated (Guidance §7.3) | Engineering default confirmed as approved direction. |
| OQ-04 | FCM behind provider abstraction | APPROVED — Delegated (Guidance §7.4) | In-app primary; FCM adapter. |
| OQ-05 | Two-level category taxonomy | APPROVED — Delegated (Guidance §7.5) | Controlled seed data with controlled growth. |
| OQ-06 | One primary store per seller (MVP) | APPROVED — Delegated (Guidance §7.6) | Simplifies ownership model. |
| OQ-07 | Indonesian primary + English secondary | APPROVED — Delegated (Guidance §7.7) | Market fit. |
| OQ-08 | Local pickup | APPROVED — Delegated (Guidance §7.8) | Separate fulfillment method; not a courier Shipment. |
| OQ-09 | Cancellation/refund policy | APPROVED — Delegated (Guidance §7.9) | Simulated MVP policy; real settlement excluded. |
| OQ-10 | Seller verification requirements | APPROVED — Delegated (Guidance §7.10) | Admin-managed academic verification. |

---

## 6. Decisions Made During This Phase 01 Analysis

| ID | Decision | Classification | Rationale |
|---|---|---|---|
| ADM-01 | Use canonical feature IDs (`F-AUTH-01` … `F-PLT-03`) consistent across all 12 deliverables. | ADOPTED (analysis convention) | Prevents traceability drift between documents. |
| ADM-02 | Keep spec-state name `pending_payment` as canonical; map REA `unpaid` as an evidence alias. | ADOPTED (analysis convention) | Avoids state-name ambiguity. |
| ADM-03 | §5.1.E dispute/refund MVP = foundation + simulated workflow per approved OQ-09 policy (Guidance §7.9); real financial execution excluded. | ADOPTED (analysis convention) | Prevents scope creep into real settlement. |
| ADM-04 | Register internal spec formatting defects as open questions (CONF-01…04) rather than fixing the master spec silently. | ADOPTED (analysis convention) | Spec changes require owner review. |
| ADM-05 | Maintain explicit separation between `feature-decision-register.md` (research level) and this register (product level). | ADOPTED (analysis convention) | Research recommendations must not silently become approved requirements. |

---

## 7. Change Log

| Date | Change | Author | Reason |
|---|---|---|---|
| 2026-12-17 | Initial Phase 01 product decision register created from master spec + REA research | Analysis agent | Phase 01 analysis deliverable |

---

## 8. Decision Summary

| Classification | Count |
|---|---|
| APPROVED in master spec §11 (delegated) | 10 (OQ-01…OQ-10) |
| APPROVED vendor decisions (delegated) | 2 (DEC-020, DEC-021) |
| IN SPEC, baseline direction | 13 (DS-01…DS-13) |
| REA decision rows tracked | 34 (PD-B01…B13 = 13, PD-S01…S10 = 10, PD-X01…X04 = 4, PD-A01…A07 = 7). Verdict mix: 12 ADOPT, 11 ADAPT, 7 DEFER, 3 EXCLUDE, 1 INVESTIGATE (PD-A06/DEC-020, now approved via delegation). |
| PROPOSED (non-blocking defaults) | 0 (all OQ rows moved to APPROVED) |
| Analysis conventions | 5 (ADM-01…ADM-05) |

**Note:** the "34" is the count of research-level decision rows tracked in §3. Under the Owner's explicit delegation (Guidance §7, §8.1), OQ-01..OQ-10 and DEC-020/DEC-021 are APPROVED product direction.

**Owner sign-off recorded:** OQ-01 through OQ-10 and DEC-020/DEC-021 are APPROVED under Owner delegation.

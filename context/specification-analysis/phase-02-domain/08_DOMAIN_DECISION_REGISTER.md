# 08 — Domain Decision Register

**Phase 02 — Domain and Data Model**
**Source:** `context/specs-feature/02_DOMAIN_DATA_MODEL.md` §24, §1.3; Phase 01 decision register; `context/PROJECT_GUIDANCE.md` §7
**Status:** APPROVED baseline — Owner-delegated decisions recorded per Guidance §7 and §8.1
**Date:** 2026-12-17

---

## 1. Purpose

Records domain modeling decisions with status (REQUIRED / PROPOSED / APPROVED / DEFERRED / EXCLUDED), rationale, and downstream impact. Never converts a proposed decision into a permanent assumption silently. All delegated Owner decisions are cited to their `PROJECT_GUIDANCE.md` §7 source.

## 2. Master-Spec Domain Decisions (DM-DEC-01..20)

| ID | Decision | Direction | Status | Affects |
|---|---|---|---|---|
| DM-DEC-01 | Buyer/Seller coexistence | Multiple role assignments per User | APPROVED — Guidance §7.11 (P2-DEC-01 delegated) | User, RoleAssignment |
| DM-DEC-02 | Store ownership | Owner + extensible membership | PROPOSED BASELINE | Store, StoreMember |
| DM-DEC-03 | Multi-store seller | One primary Store per Seller (MVP) | APPROVED — Guidance §7.6 (OQ-06 delegated) | Store |
| DM-DEC-04 | Purchasing unit | ProductVariant | REQUIRED | Catalog, Order |
| DM-DEC-05 | Product attributes | Structured options + limited flexible fields | PROPOSED | ProductOption/Value |
| DM-DEC-06 | Inventory consistency | Balance + reservation + movement history | REQUIRED | Inventory |
| DM-DEC-07 | Cart checkout | Single Store per Cart (MVP) | APPROVED — Guidance §7.11 constraint (one Store per Cart) | Cart, Checkout |
| DM-DEC-08 | Order lifecycle | pending_payment…delivered + cancelled | REQUIRED | Order |
| DM-DEC-09 | Payment lifecycle | Separate from Order lifecycle | REQUIRED | Payment, Order |
| DM-DEC-10 | Order snapshots | Preserve price, item, address, shipping | REQUIRED | Order, OrderItem |
| DM-DEC-11 | Shipping model | Seller-defined flat-rate + manual tracking | APPROVED — Guidance §7.2 (OQ-02/DEC-021 delegated) | ShippingOption, Shipment |
| DM-DEC-12 | Payment provider | Provider-independent Payment domain | REQUIRED; provider APPROVED — Guidance §7.1 (OQ-01/DEC-020 delegated: Midtrans Snap Sandbox first adapter, `MockPaymentProvider` fallback) | Payment |
| DM-DEC-13 | Reviews | Verified purchase; one per Buyer/Product MVP | APPROVED — Guidance §7.11 (P2-DEC-07 delegated) | Review |
| DM-DEC-14 | Returns/refunds | Separate ReturnRequest and Refund | REQUIRED | Return, Refund |
| DM-DEC-15 | Promotions | Simple Store-level discount | PROPOSED; engine DEFERRED | Discount |
| DM-DEC-16 | Chat | Separate future domain | DEFERRED | — |
| DM-DEC-17 | Live commerce | No domain implementation | EXCLUDED | — |
| DM-DEC-18 | Digital products | Separate future vertical | DEFERRED | — |
| DM-DEC-19 | Offline sync | Separate persistence metadata from domain truth | PROPOSED | All (Drift mapping) |
| DM-DEC-20 | Split shipments | Extensible; MVP one shipment/order | APPROVED — Guidance §7.11 constraint (one Shipment per Order in MVP) | Shipment |

## 3. Phase 02 Analysis Decisions (this pass)

All eight Phase 02 analysis decisions are **APPROVED** under the Owner's explicit delegation recorded in `PROJECT_GUIDANCE.md` §7.11.

| ID | Decision | Status | Rationale | Reversible? |
|---|---|---|---|---|
| P2-DEC-01 | RoleAssignment modeled as separate authorization record, not embedded in User aggregate | APPROVED — Guidance §7.11 (delegated) | Admin must be granted by trusted ops; avoids treating roles as user-editable fields | Yes |
| P2-DEC-02 | Inventory aggregate anchored on ProductVariant | APPROVED — Guidance §7.11 (delegated, mirrors DM-DEC-06) | Stock is per purchasable unit; balance 1:1 with variant | Yes |
| P2-DEC-03 | CheckoutSession may be logical-only; no dedicated table required | APPROVED — Guidance §7.11 (delegated; spec §9.3) | Preserves the explicit checkout boundary without forcing a table | Yes |
| P2-DEC-04 | AddressSnapshot/ShippingSnapshot are immutable value objects inside Order/Shipment, not independent aggregates | APPROVED — Guidance §7.11 (delegated) | Historical copies, not live entities | Yes |
| P2-DEC-05 | Refund references Payment and optionally ReturnRequest; not strictly one-to-one with ReturnRequest | APPROVED — Guidance §7.11 (delegated) | Policy allows refund without physical return per approved OQ-09 policy | Yes |
| P2-DEC-06 | AdminAuditLog is an append-only cross-cutting record, not a full aggregate of audited state | APPROVED — Guidance §7.11 (delegated) | Audit integrity without coupling to every aggregate | Yes |
| P2-DEC-07 | Review uniqueness is per (Buyer, Product) | APPROVED — Guidance §7.11 (delegated) | Matches DM-DEC-13; OQ mapping confirmed | Yes |
| P2-DEC-08 | Domain state names are canonical internals; localized labels live outside domain | APPROVED — Guidance §7.11 (delegated; spec §20.6) | Prevents synonym states | No |

## 4. Update Rules

- A decision change must update affected entities, relationships, invariants, and downstream specs (spec §26).
- Do not silently convert a proposed decision into a permanent schema restriction.
- Product behavior changes require Product Owner approval.

## 5. Counts

DM-DEC rows: 20 (7 APPROVED via Guidance §7 delegation, 7 REQUIRED, 4 PROPOSED, 2 DEFERRED, 1 EXCLUDED — note DM-DEC-01/07/13/20 carry APPROVED, leaving PROPOSED rows DM-DEC-02, DM-DEC-05, DM-DEC-15, DM-DEC-19). Phase 02 analysis decisions: 8 (all APPROVED under Guidance §7.11 delegation). All Phase 01 OQ items and DEC-020/DEC-021 are also APPROVED per Guidance §7. No delegated product decision remains OPEN in the Phase 02 analysis.

# 10 — Open Questions and Assumptions

**Phase 02 — Domain and Data Model**
**Source:** `context/specs-feature/02_DOMAIN_DATA_MODEL.md`, Phase 01 OQ items, `context/PROJECT_GUIDANCE.md` §7
**Status:** APPROVED — Owner-delegated decisions recorded in Guidance §7
**Date:** 2026-12-17

---

## 1. Open Domain Questions (OQ Mapping)

| ID | Domain Question | Phase 01 Link | Impact on Phase 02 / 03 | Status |
|---|---|---|---|---|
| DOM-OQ-01 | Payment gateway selection and webhook payload mapping | OQ-01 / DEC-020 | Payment domain is provider-neutral; `PaymentProvider` abstraction with `MidtransPaymentProvider` sandbox adapter and `MockPaymentProvider` fallback; webhook payload mapping per provider in Phase 03 | **APPROVED — Guidance §7.1 (delegated)** |
| DOM-OQ-02 | Shipping model and fee structure | OQ-02 / DEC-021 | `ShippingOption` entity with seller-defined flat-rate + manual tracking; immutable transaction snapshots; aggregator logic deferred | **APPROVED — Guidance §7.2 (delegated)** |
| DOM-OQ-03 | Local pickup inclusion in MVP | OQ-08 | Local pickup adopted as separate fulfillment method; `store_pickup` included in ShippingMethod; Store pickup flag and confirmation lifecycle; not modeled as courier Shipment | **APPROVED — Guidance §7.8 (delegated)** |
| DOM-OQ-04 | Cancellation and refund policy details | OQ-09 | Simulated MVP policy: cancellation of unpaid/paid orders, return window (3 days), Admin review, simulated refund states (requested, approved, rejected, processing, refunded); real financial execution excluded | **APPROVED — Guidance §7.9 (delegated)** |
| DOM-OQ-05 | Seller verification minimum documents | OQ-10 | Simple Admin-managed academic verification; draft Store allowed before verification; `StoreVerification` lifecycle (pending review → approve/reject → activation) | **APPROVED — Guidance §7.10 (delegated)** |
| DOM-OQ-06 | Review uniqueness: per (Buyer, Product) or per OrderItem? | Spec §14.1 / DM-DEC-13 | Review unique constraint = per (Buyer, Product); verified-purchase reviews with buyer-only write access | **APPROVED — Guidance §7.11 P2-DEC-07 (delegated)** |
| DOM-OQ-07 | Multi-store seller support post-MVP vs MVP single store | DM-DEC-03 / OQ-06 | Store ownership extensible (StoreMember future); MVP restricts to one primary Store per Seller; enforced by backend constraints | **APPROVED — Guidance §7.6 (delegated)** |
| DOM-OQ-08 | Split shipment support in initial release vs MVP one shipment | DM-DEC-20 | Shipment model supports 1:many; MVP uses 1:1 | **APPROVED — Guidance §7.11 (delegated)** |

## 2. Analysis Assumptions (ASM Mapping)

| ID | Assumption | Basis | Risk if Wrong |
|---|---|---|---|
| DOM-ASM-01 | Single-store cart constraint (one store per cart) remains in MVP | Spec §5.1.C / BR-06 | Cart and checkout must support multi-store splitting |
| DOM-ASM-02 | Variant is purchasable unit when variants exist; product-level otherwise | Spec §6.3 | Data model must enforce ≥1 variant per product always |
| DOM-ASM-03 | Payment status and order fulfillment status are completely independent | Spec §6.8 / DM-15 | Coupled status machine would break payment retries |
| DOM-ASM-04 | Delivered status requires trusted confirmation | Spec §7.1 | Review eligibility and payouts could trigger prematurely |
| DOM-ASM-05 | Money uses integer IDR exclusively | Spec §2.3 / §7.3 | Floating point rounding errors |
| DOM-ASM-06 | Notifications are outbound side-effects, not state sources | Spec §6.14 | Clients relying on push payload for state |
| DOM-ASM-07 | Guest browsing is read-only; no guest carts | Spec §4.1 / ASM-08 | Cart persistence for unauthenticated users |

## 3. Owner-Delegated Decisions Recorded

All previously-open Phase 01 OQ items (OQ-01..OQ-10) and DEC-020/DEC-021 are now **APPROVED** under the Owner's explicit delegation recorded in `PROJECT_GUIDANCE.md` §7 and §8.1:

> "The Project Owner explicitly delegated the pending product decisions to the AI reviewer. The following choices are therefore the approved product direction for Lokara." — §7
> "Do not keep them marked OPEN merely because an older document has not yet been updated." — §8.1

No product decision remains unresolved in this analysis. All P2-DEC-01..08 domain decisions are also approved per Guidance §7.11.

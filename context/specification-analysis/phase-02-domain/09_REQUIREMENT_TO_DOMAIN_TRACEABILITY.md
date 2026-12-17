# 09 — Requirement to Domain Traceability

**Phase 02 — Domain and Data Model**
**Source:** `context/specs-feature/01_FOUNDATION_REQUIREMENTS.md` (§6, §7, §8), `02_DOMAIN_DATA_MODEL.md`
**Status:** Approved baseline (Owner delegation per Guidance §7/§8.1); technical review complete; formal Owner acceptance is an owner-side item
**Date:** 2026-12-17

---

## 1. Purpose

Maps Phase 01 Functional Requirements (FR-*), Business Rules (BR-*), and Objectives (OBJ-*) to Phase 02 Domain Entities and Aggregates.

## 2. Traceability Table

| Phase 01 Requirement / Rule | Phase 02 Domain Concept / Aggregate | Domain Mapping Notes |
|---|---|---|
| FR-AUTH-01..02 | User, UserProfile | Identity and session backing |
| FR-AUTH-03 | User, RoleAssignment | Buyer + Seller capability coexistence (DM-01) |
| FR-AUTH-04 | RoleAssignment, User | Trusted backend role grant (DM-02) |
| FR-AUTH-05 | Store, StoreVerification, StoreMember | Seller access depends on store verification/state (DM-03..04) |
| FR-AUTH-06 | Product, Category, Store | Public discovery for unauthenticated users |
| FR-CAT-01..03 | Category, Product | Discovery and search |
| FR-CAT-04..06 | Product, ProductVariant, Store | Product details, variants, price, store ref |
| FR-CAT-07 | Product, Store | Unpublished/suspended blocked from purchase |
| FR-CAT-08 | Product (query) | Pagination / incremental loading |
| BR-01 | User, RoleAssignment | Buyer/Seller coexistence (DM-01) |
| BR-02 | Store, StoreMember | Authorized store management |
| BR-03 | Product, Store | Store product ownership |
| BR-04 | Product, ProductVariant, Store | Eligible published products only |
| BR-05 | ProductVariant | Active price at checkout |
| BR-06 | OrderItem | Historical price snapshots (DM-13) |
| BR-07 | InventoryBalance, StockMovement | Stock never negative; atomic update (DM-08) |
| BR-08 | InventoryReservation, InventoryBalance | Concurrent checkout stock protection (DM-09) |
| BR-09 | CheckoutSession, Order | Server-calculated/verified totals (DM-11) |
| BR-10 | CheckoutSession, Order, Payment | Idempotency (DM-16) |
| BR-11 | Payment, PaymentEvent | Trusted payment confirmation (DM-15) |
| BR-12 | Order, OrderStatusEvent | Approved lifecycle transition (DM-14) |
| BR-13 | Order, Store | Store isolation |
| BR-14 | Payment | Trusted payment boundary |
| BR-15 | Review, OrderItem | Verified completed purchase (DM-20) |
| BR-16 | Store, Product | Unverified/suspended store restriction |
| BR-17 | StoreOperatingSchedule | Holiday mode / hours check |
| BR-18 | ShippingOption, Shipment | Shipping option fee calculation |
| BR-19 | ReturnRequest, ReturnItem, Refund | Transaction history preservation |
| BR-20 | AdminAuditLog, ModerationCase | Audit records (DM-22) |
| BR-21 | RoleAssignment | No client-driven privilege escalation |
| BR-22 | All entities + RLS | Data isolation and privacy (DM-21) |
| OBJ-01..08 | Various aggregates | Overall product objectives mapped |

## 3. Coverage Assessment

- Every Phase 01 FR (FR-AUTH-01..06, FR-CAT-01..08) maps to domain entities.
- Every Phase 01 BR (BR-01..22) maps to domain rules/invariants (DM-01..22).
- No major requirement is orphaned.
- Phase 02 domain model fully supports Phase 01 scope.

## 4. Resolution Status

- OQ-01 (payment provider) resolved: abstract Payment/PaymentEvent with `PaymentProvider`; Midtrans Snap Sandbox first adapter, MockPaymentProvider fallback (Guidance §7.1).
- OQ-02 (shipping) resolved: ShippingOption/Shipment with seller-defined flat-rate; aggregator deferred (Guidance §7.2).
- OQ-09 (cancellation/refund) resolved: ReturnRequest/Refund per approved simulated policy (Guidance §7.9).
- OQ-10 (seller verification) resolved: StoreVerification per approved academic verification requirements (Guidance §7.10).
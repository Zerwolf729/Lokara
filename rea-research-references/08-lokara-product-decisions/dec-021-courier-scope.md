# DEC-021 — Courier & Shipping Scope Decision

**Phase:** PHASE-09 (Lokara Product Decisions)  
**Date:** 2026-12-17  
**Status:** EVIDENCE-BASED RECOMMENDATION (Pending Owner Sign-Off)  
**Related Requirements:** PD-S05, OQ-02, Technical Specification §E (`shipments`)  

---

## 1. Problem Statement

Lokara sellers must fulfil physical orders. Reference applications integrate directly with major Indonesian couriers (JNE, J&T Express, SiCepat, AnterAja, GoSend, GrabExpress) via third-party aggregators (Biteship, Shipper, RajaOngkir). Direct courier API integration requires separate merchant contracts, API credentials, and complex multi-courier logic. Lokara MVP must select the simplest reliable scope that supports core order fulfilment.

---

## 2. Evaluation Criteria

1. **Implementation Effort for MVP:** Minimal backend complexity and no requirement for individual seller courier contracts at launch.
2. **Geographic Suitability (Balikpapan + National):** Coverage by major national couriers.
3. **Cost Transparency:** Predictable shipping fees for buyers and sellers.
4. **Tracking:** Minimum capability to record courier name + tracking number manually or via provider.
5. **Future Scalability:** Clear upgrade path to full aggregator integration.

---

## 3. Candidate Comparison

| Option | Description | Pros | Cons |
|---|---|---|---|
| **Option A: Flat-Rate / Seller-Defined Shipping (MVP)** | Seller configures shipping options (e.g. "JNE REG flat Rp 15,000", "J&T flat Rp 18,000") and inputs tracking number manually after dispatch. | Zero integration backend cost. Ships in MVP immediately. Fully aligns with `shipments` schema (`courier`, `tracking_no`). | No real-time rates. Manual tracking entry. |
| **Option B: Shipping Aggregator (Biteship / Shipper)** | Integrate a third-party aggregator API for rates and booking. | Real-time rates, label generation, end-to-end tracking. | Contractual onboarding, per-request billing, higher initial complexity. |
| **Option C: Direct Courier API (JNE / J&T)** | Integrate directly with selected courier APIs. | Direct relationship with courier. | One contract per courier; varying API quality and XML/REST standards; heavy maintenance. |

---

## 4. Recommendation for Lokara MVP

**Adopt Option A: Seller-Defined Flat-Rate Shipping Options for MVP.**

### Implementation Requirements
1. **Seller Settings:** `stores` table extended with a `shipping_options` JSONB column (array of `{courier, service, flat_fee}`).
2. **Store Onboarding:** Seller configures at least one shipping option during store activation.
3. **Checkout (Flutter):** Buyer selects an active shipping option from the seller's store, and the `flat_fee` is added to the order total.
4. **Fulfillment:** When the seller marks order as `shipped`, they input `courier` and `tracking_no`, stored in the `shipments` table.
5. **Buyer Tracking:** Order Detail screen displays the courier and tracking number, with an optional deep link to the courier's public tracking page.

---

## 5. Future Scalability

If real-time rates are required post-MVP, the `shipments` schema and checkout abstraction already isolate shipping option selection. Lokara can later replace flat options with an aggregator (e.g., Biteship) by adding a backend `shipping.rates` Edge Function without changing the Flutter checkout flow.

---

## 6. Action Required

Project Owner review and approval to adopt **Seller-Defined Flat-Rate Shipping** for Lokara MVP.

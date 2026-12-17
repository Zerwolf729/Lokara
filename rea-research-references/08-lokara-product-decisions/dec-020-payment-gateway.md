# DEC-020 — Payment Gateway Provider Decision & Integration Architecture

**Phase:** PHASE-09 (Lokara Product Decisions)  
**Date:** 2026-12-17  
**Status:** EVIDENCE-BASED RECOMMENDATION (Pending Owner Sign-Off)  
**Related Requirements:** PD-A06, OQ-01, Technical Specification §D.5 (`payment.initiate`)  

---

## 1. Problem Statement

Lokara requires a secure, reliable, and legally compliant payment processing mechanism for the Indonesian market (Balikpapan / national scale). Reference applications (Shopee, Tokopedia, TikTok Shop) rely on closed-loop proprietary wallets (ShopeePay, Tokopedia Pay, GoPay) or embedded third-party payment proxies. Lokara, as an independent Flutter + Supabase marketplace, cannot use proprietary marketplace wallets without complex financial licensing. An open third-party payment gateway is required.

---

## 2. Evaluation Criteria

1. **Indonesian Regulatory Compliance:** BI (Bank Indonesia) licensing (PBI/ASPI compliance for QRIS, Virtual Accounts, and E-Wallets).
2. **Supported Payment Methods:** Virtual Account (BCA, Mandiri, BRI, BNI, Permata), QRIS (instant universal QR), E-Wallets (GoPay, OVO, DANA, ShopeePay), Credit/Debit Cards.
3. **Developer Experience & Documentation:** REST API, SDK compatibility with Deno / Supabase Edge Functions (TypeScript), and robust webhook reliability.
4. **Settlement & Fees:** Transparent fee structure (MDR per channel), reliable T+1 to T+3 settlement cycles.
5. **Sandbox & Testing:** Free, instant sandbox environment with test card/VA/QRIS generators.

---

## 3. Candidate Comparison

| Criteria | Midtrans (Snap/Core) | Xendit (Invoice/Disbursements) | DOKO / Faspay |
|---|---|---|---|
| **Market Maturity** | High (Industry standard in ID, acquired by Gojek) | High (Modern API, strong regional presence) | High (Traditional enterprise gateways) |
| **API Architecture** | REST API / Snap UI / Core API | REST API / Invoice / Checkout UI | Traditional XML/SOAP & REST |
| **Edge Function (Deno) Compatibility** | Excellent (Standard HTTPS fetch / HMAC signature validation) | Excellent (Standard HTTPS fetch / HMAC signature validation) | Moderate (Older SOAP/XML endpoints in places) |
| **QRIS & VA Support** | Native, comprehensive | Native, comprehensive | Native |
| **E-Wallet Support** | GoPay, ShopeePay, QRIS, etc. | GoPay, OVO, DANA, ShopeePay, QRIS | Standard E-Wallets |
| **Sandbox Environment** | Instant dashboard & test keys | Instant dashboard & test keys | Requires onboarding |
| **Indonesian Compliance** | Bank Indonesia licensed | Bank Indonesia licensed | Bank Indonesia licensed |

---

## 4. Recommendation for Lokara MVP

**Adopt Midtrans Snap API (or Xendit Invoice API) integrated via Supabase Edge Functions.**

### Integration Architecture
1. **Client (Flutter):** User checks out in app → Flutter calls Supabase Edge Function `payment.initiate` with `order_id` and `amount`.
2. **Edge Function (Supabase / Deno):** Authenticates user, locks stock (`variants FOR UPDATE`), creates `orders` and `payments` rows in PostgreSQL, then calls Midtrans/Xendit Server API using server-side keys (`SERVER_KEY`).
3. **Gateway Response:** Returns transaction token / redirect URL / QRIS string to Flutter client.
4. **Client Presentation:** Flutter displays Snap UI / QRIS code / VA number.
5. **Webhook Verification:** When customer pays, Midtrans/Xendit sends POST request to Supabase Edge Function `payment.webhook`.
6. **State Transition:** Edge Function verifies HMAC signature, updates `payments.status = 'success'`, and triggers order state transition `pending_payment → processing` via database trigger/function.

---

## 5. Security & Risk Mitigations

- **Secret Key Protection:** Midtrans/Xendit Server Keys reside exclusively in Supabase Edge Function environment secrets (`MIDTRANS_SERVER_KEY`), never in client Flutter code.
- **Webhook Signature Verification:** Every incoming webhook is cryptographically verified using the gateway signature header before modifying order state.
- **Idempotency:** `idempotency_key` stored on `orders` and `payments` tables prevents duplicate order creation on network retries.

---

## 6. Action Required

Project Owner review and approval to designate **Midtrans** (or **Xendit**) as the official Lokara MVP payment gateway.

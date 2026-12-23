import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.3";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

// Sandbox-only endpoint. Production host is intentionally unavailable:
// PROJECT_GUIDANCE.md §9 forbids any runtime production switch.
const MIDTRANS_HOST = "https://app.sandbox.midtrans.com/snap/v1/transactions";

function json(status: number, body: unknown) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return json(401, { error: "Missing Authorization header" });
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const supabaseAnonKey = Deno.env.get("SUPABASE_PUBLISHABLE_KEY") ?? Deno.env.get("SUPABASE_ANON_KEY") ?? "";
    const serverKey = Deno.env.get("MIDTRANS_SERVER_KEY");

    if (!serverKey) {
      // Fail closed: never initiate a payment session without server key.
      return json(500, { error: "Payment provider is not configured" });
    }

    const supabase = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });

    const { data: { user }, error: userError } = await supabase.auth.getUser();
    if (userError || !user) {
      return json(401, { error: "Unauthorized user" });
    }

    const body = await req.json().catch(() => null);
    if (!body || typeof body !== "object") {
      return json(400, { error: "Invalid JSON body" });
    }
    const orderId = body.orderId;
    if (!orderId || typeof orderId !== "string") {
      return json(400, { error: "orderId is required" });
    }
    // Stable client-provided idempotency key; retries reuse the same attempt.
    const idempotencyKey =
      typeof body.idempotencyKey === "string" && body.idempotencyKey.length > 0
        ? body.idempotencyKey
        : `order-${orderId}-${user.id}`;

    // 1. Ensure a pending payment exists for this order (trusted RPC).
    const { data: payResult, error: payRpcErr } = await supabase.rpc(
      "initiate_payment",
      {
        p_order_id: orderId,
        p_provider: "midtrans",
        p_idempotency_key: idempotencyKey,
      }
    );

    if (payRpcErr || !payResult || payResult.length === 0) {
      return json(409, {
        error: "Failed to initiate payment",
        detail: payRpcErr?.message ?? "unknown error",
      });
    }

    const payment = payResult[0];
    const paymentId = payment.payment_id;
    const paymentRef = payment.payment_reference;
    // Integer IDR: no floating point. Amount arrives from Postgres BIGINT;
    // reject anything that is not a finite, safe, positive integer.
    const amount = Number(payment.amount);
    if (!Number.isSafeInteger(amount) || amount <= 0) {
      return json(500, { error: "Invalid payment amount" });
    }

    const admin = createClient(
      supabaseUrl,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? ""
    );

    // 2. Reserve the attempt atomically BEFORE the external provider call.
    let { data: reservation, error: reserveErr } = await supabase.rpc(
      "reserve_payment_attempt",
      {
        p_payment_id: paymentId,
        p_provider: "midtrans",
        p_request_idempotency_key: idempotencyKey,
      }
    );

    if (reserveErr || !reservation || typeof reservation !== "object") {
      return json(500, { error: "Failed to reserve payment attempt" });
    }

    // Idempotent replay: previous attempt was reserved by this key.
    if (reservation.duplicate === true) {
      const dupToken = (reservation.provider_reference as string | null) ?? null;
      if (dupToken) {
        return json(200, {
          paymentId,
          paymentReference: paymentRef,
          snapToken: dupToken,
          redirectUrl: (reservation.request_reference as string | null) ?? null,
          attemptNumber: reservation.attempt_number,
          duplicate: true,
        });
      }

      // Recovery path: a prior attempt never persisted its provider token
      // (provider succeeded but the database update failed). Only terminal
      // or broken states are recoverable; never re-issue for a succeeded one.
      const dupStatus = String(reservation.attempt_status ?? "");
      if (dupStatus === "succeeded") {
        return json(409, {
          error: "Payment already succeeded; no new token issued",
          attemptNumber: reservation.attempt_number,
        });
      }

      const recoveryKey = `${idempotencyKey}-r${reservation.attempt_number ?? 1}`;
      const { data: reRes, error: reErr } = await supabase.rpc(
        "reserve_payment_attempt",
        {
          p_payment_id: paymentId,
          p_provider: "midtrans",
          p_request_idempotency_key: recoveryKey,
        }
      );
      if (reErr || !reRes || typeof reRes !== "object" || reRes.duplicate === true) {
        // Attempt cap reached or recovery key already reserved: buyer must
        // wait for webhook resolution or start a fresh payment flow.
        return json(409, {
          error: "Pending payment unrecovered; retry limited",
          detail: reErr?.message ?? "recovery attempt cap reached",
        });
      }
      reservation = reRes;
    }

    // Mark the reserved attempt in-flight so a crashed request is
    // distinguishable from a fresh reservation.
    const updateProcessing = await admin
      .from("payment_attempts")
      .update({ attempt_status: "processing", updated_at: new Date().toISOString() })
      .eq("id", reservation.attempt_id)
      .eq("attempt_status", "pending");

    if (updateProcessing.error) {
      // Reservation exists; do not create a second attempt. Return a retryable
      // state so the buyer can re-issue with the same idempotency key.
      return json(409, { error: "Attempt state not updated; retry with same idempotency key" });
    }

    // 3. Call Midtrans Snap API (Sandbox only).
    const payload = {
      transaction_details: {
        order_id: paymentRef,
        gross_amount: amount,
      },
      customer_details: {
        email: user.email,
      },
    };

    const authString = btoa(`${serverKey}:`);
    const midtransRes = await fetch(MIDTRANS_HOST, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Accept: "application/json",
        Authorization: `Basic ${authString}`,
      },
      body: JSON.stringify(payload),
      signal: AbortSignal.timeout(20_000),
    });

    const midtransData = await midtransRes.json().catch(() => null);
    if (!midtransRes.ok) {
      // Provider failure: mark this attempt failed so the buyer can retry
      // within the attempt cap. No new attempt row is created here.
      await admin
        .from("payment_attempts")
        .update({ attempt_status: "failed", updated_at: new Date().toISOString() })
        .eq("id", reservation.attempt_id)
        .eq("attempt_status", "processing");
      return json(502, { error: "Payment provider request failed" });
    }

    const snapToken = midtransData?.token as string | undefined;
    const redirectUrl = midtransData?.redirect_url as string | undefined;
    if (!snapToken) {
      // Provider succeeded with no token: record the failure marker so a
      // later retry enters the recovery path instead of an empty replay.
      await admin
        .from("payment_attempts")
        .update({
          attempt_status: "failed",
          request_reference: "provider_returned_no_token",
          updated_at: new Date().toISOString(),
        })
        .eq("id", reservation.attempt_id)
        .eq("attempt_status", "processing");
      return json(502, { error: "Payment provider returned no token" });
    }

    // 4. Persist the provider reference on the reserved attempt.
    const { error: updateErr } = await admin
      .from("payment_attempts")
      .update({
        provider_reference: snapToken,
        request_reference: redirectUrl ?? null,
        attempt_status: "pending",
        updated_at: new Date().toISOString(),
      })
      .eq("id", reservation.attempt_id);

    if (updateErr) {
      // Provider success + DB failure: the attempt stays unrecoverable here,
      // so mark it failed; the next duplicate call takes the recovery path
      // and issues a fresh attempt under the recovery key.
      await admin
        .from("payment_attempts")
        .update({ attempt_status: "failed", updated_at: new Date().toISOString() })
        .eq("id", reservation.attempt_id)
        .eq("attempt_status", "processing");
      return json(500, { error: "Failed to record payment attempt; retry to recover" });
    }

    return json(200, {
      paymentId,
      paymentReference: paymentRef,
      snapToken,
      redirectUrl: redirectUrl ?? null,
      attemptNumber: reservation.attempt_number,
      duplicate: false,
    });
  } catch (error) {
    return json(400, { error: error?.message ?? "Request failed" });
  }
});

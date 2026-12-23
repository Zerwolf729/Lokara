import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.3";
import { crypto } from "https://deno.land/std@0.168.0/crypto/mod.ts";
import { encode as hexEncode } from "https://deno.land/std@0.168.0/encoding/hex.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

function json(status: number, body: unknown) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function mapEventType(
  transactionStatus: string,
  fraudStatus: string | null
): string | null {
  const fraud = (fraudStatus ?? "").toLowerCase();
  const s = transactionStatus.toLowerCase();

  if (fraud === "reject" || fraud === "deny" || s === "deny") {
    return "deny";
  }

  switch (s) {
    case "settlement":
    case "settle":
    case "setttled":
      // If fraud_status is present on a settlement, it must be accept;
      // deny/challenge/unknown values are rejected (MAJ-01).
      if (fraud !== "" && fraud !== "accept") return "deny";
      return "settlement";
    case "capture":
      // Fraud status determines the outcome.
      if (fraud === "accept" || fraud === "") return "settlement";
      // deny/challenge/unknown: do not auto-settle (MAJ-01).
      return "deny";
    case "authorize":
      // Authorization is not capture/settlement. Even with fraud 'accept'
      // this must never mark the order paid; stay pending until a later
      // settlement/capture notification arrives (PHASE_3_ISSUES__SOLUTIONS.md §2.7).
      return "pending";
    case "pending":
    case "challenge":
      return "pending";
    case "cancel":
      return "cancel";
    case "expire":
      return "expire";
    case "refund":
      return "refund";
    default:
      return null;
  }
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const signatureSecretKey = Deno.env.get("MIDTRANS_SIGNATURE_KEY");
    if (!signatureSecretKey) {
      return json(500, { error: "Webhook signature key is not configured" });
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
    const supabase = createClient(supabaseUrl, serviceRoleKey);

    const rawBody = await req.text();
    let body: Record<string, unknown>;
    try {
      body = JSON.parse(rawBody);
    } catch {
      return json(400, { error: "Invalid JSON body" });
    }

    // 1. Signature verification: use raw gross_amount string (PROJECT_GUIDANCE.md §9.4).
    const orderId = String(body.order_id ?? "");
    const statusCode = String(body.status_code ?? "");
    const grossAmountRaw = body.gross_amount;
    const receivedSignature = String(body.signature_key ?? "");

    if (!orderId || !statusCode || grossAmountRaw === undefined || !receivedSignature) {
      return json(400, { error: "Missing required webhook fields" });
    }

    const grossAmountStr = String(grossAmountRaw);
    const signatureInput = `${orderId}${statusCode}${grossAmountStr}${signatureSecretKey}`;
    const signatureBytes = await crypto.subtle.digest(
      "SHA-512",
      new TextEncoder().encode(signatureInput)
    );
    const calculatedSignature = hexEncode(new Uint8Array(signatureBytes));

    if (!constantTimeEqual(calculatedSignature, receivedSignature)) {
      return json(403, { error: "Invalid signature" });
    }

    // 2. Deterministic provider event identity.
    const transactionStatus = String(body.transaction_status ?? "");
    if (!transactionStatus) {
      return json(400, { error: "Missing transaction_status" });
    }

    const transactionId = body.transaction_id ? String(body.transaction_id) : "na";
    const providerEventId =
      `midtrans:${orderId}:${statusCode}:${transactionStatus}:${transactionId}`;

    const fraudStatus = body.fraud_status ? String(body.fraud_status) : null;
    const eventType = mapEventType(transactionStatus, fraudStatus);

    // 2b. Positive outcomes require status_code 200 (Midtrans contract).
    //     Never settle/capture on any other status code.
    if (eventType === "settlement" && statusCode !== "200") {
      return json(400, { error: "Settlement event requires status_code 200" });
    }

    // 3. Sanitize payload before persistence.
    const payload: Record<string, unknown> = { ...body };
    delete payload.signature_key;

    const rpcArgs = {
      p_provider: "midtrans",
      p_provider_event_id: providerEventId,
      p_payment_reference: orderId,
      p_event_type: eventType ?? "unknown",
      p_payload: payload,
    };

    const { data: processResult, error: processErr } = await supabase.rpc(
      "process_payment_event",
      rpcArgs
    );

    if (processErr) {
      return json(500, { error: "Failed to process payment event" });
    }

    return json(200, {
      message: "Webhook processed",
      event_id: providerEventId,
      event_type: eventType ?? "unknown",
      result: processResult,
    });
  } catch (error) {
    return json(500, { error: error?.message ?? "Webhook handler failed" });
  }
});

function constantTimeEqual(a: unknown, b: unknown): boolean {
  const sa = typeof a === "string" ? a : String(a ?? "");
  const sb = typeof b === "string" ? b : String(b ?? "");
  const ba = new TextEncoder().encode(sa.toLowerCase());
  const bb = new TextEncoder().encode(sb.toLowerCase());
  if (ba.length !== bb.length) return false;
  let diff = 0;
  for (let i = 0; i < ba.length; i++) {
    diff |= ba[i] ^ bb[i];
  }
  return diff === 0;
}

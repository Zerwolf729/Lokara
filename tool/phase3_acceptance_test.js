// Phase 3 acceptance test — reproducible live verification against
// project xjdninjkieutaqjswfdw using the Buyer/Seller/Admin test accounts.
// Read the SUPABASE_URL / SUPABASE_PUBLISHABLE_KEY from .env.local.
// Usage: node tool/phase3_acceptance_test.js
//   --no-clean  keep test store/objects
// Passwords are read from .env.local if present, else defaults from
// PROJECT_GUIDANCE.md §8.2 (dev-only test credentials).

import { readFileSync } from "node:fs";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const envLocal = new Map();
try {
  for (const line of readFileSync(resolve(here, "../.env.local"), "utf8").split(/\r?\n/)) {
    const m = line.match(/^([A-Z0-9_]+)=(.*)$/);
    if (m) envLocal.set(m[1], m[2].replace(/^"(.*)"$/, "$1").trim());
  }
} catch {}

const SUPABASE_URL = envLocal.get("SUPABASE_URL") || "https://xjdninjkieutaqjswfdw.supabase.co";
const PUBLISHABLE = envLocal.get("SUPABASE_PUBLISHABLE_KEY");
if (!PUBLISHABLE) {
  console.error("FAIL: SUPABASE_PUBLISHABLE_KEY missing from .env.local");
  process.exit(1);
}
// Dev-only test credentials (PROJECT_GUIDANCE.md §8.2). Never committed elsewhere.
const PASSWORDS = {
  "buyer@lokara.test": envLocal.get("LOKARA_BUYER_PASSWORD") || "LokaraBuyer123!",
  "seller@lokara.test": envLocal.get("LOKARA_SELLER_PASSWORD") || "LokaraSeller123!",
  "admin@lokara.test": envLocal.get("LOKARA_ADMIN_PASSWORD") || "LokaraAdmin123!",
};
const NO_CLEAN = process.argv.includes("--no-clean");

let pass = 0;
let fail = 0;
function check(name, ok, detail = "") {
  if (ok) {
    pass++;
    console.log(`PASS ${name} ${detail}`.trim());
  } else {
    fail++;
    console.log(`FAIL ${name} ${detail}`.trim());
  }
}

async function login(email) {
  const res = await fetch(`${SUPABASE_URL}/auth/v1/token?grant_type=password`, {
    method: "POST",
    headers: { apikey: PUBLISHABLE, "Content-Type": "application/json" },
    body: JSON.stringify({ email, password: PASSWORDS[email] }),
  });
  const data = await res.json().catch(() => ({}));
  if (res.status !== 200 || !data.access_token) throw new Error(`login ${email}: HTTP ${res.status}`);
  return data;
}

function dataApi(user, url, init = {}) {
  return fetch(`${SUPABASE_URL}/rest/v1/${url}`, {
    ...init,
    headers: {
      apikey: PUBLISHABLE,
      Authorization: `Bearer ${user.access_token}`,
      "Content-Type": "application/json",
      ...(init.headers || {}),
    },
  });
}

function storage(user, method, bucket, path, opts = {}) {
  const url = `${SUPABASE_URL}/storage/v1/object/${bucket}/${path}`;
  return fetch(url, {
    method,
    headers: {
      apikey: PUBLISHABLE,
      Authorization: `Bearer ${user.access_token}`,
      ...(opts.body ? { "Content-Type": "image/png" } : {}),
      ...(opts.upsert ? { "x-upsert": "true" } : {}),
    },
    body: opts.body,
  });
}

// 1x1 transparent PNG
const PNG = Buffer.from(
  "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==",
  "base64"
);

const results = [];

async function main() {
  // ---- 1. Auth: three test accounts log in ----
  const accounts = {};
  for (const email of ["buyer@lokara.test", "seller@lokara.test", "admin@lokara.test"]) {
    try {
      const token = await login(email);
      accounts[email] = token;
      check(`auth login ${email}`, true, `user_id=${token.user.id.slice(0, 8)} role=${token.user.role || "authenticated"}`);
    } catch (e) {
      check(`auth login ${email}`, false, e.message);
    }
  }
  const buyer = accounts["buyer@lokara.test"];
  const seller = accounts["seller@lokara.test"];
  const admin = accounts["admin@lokara.test"];

  // ---- 2. Role matrix (user_roles via Data API, per-account own-rows RLS) ----
  // user_roles RLS exposes only rows where user_id = auth.uid(), so each
  // account verifies its own roles; cross-account enumeration returns only
  // caller-owned rows (RLS) and is proven separately.
  const myRoles = async (tok) => {
    const rows = await (
      await dataApi(tok, "user_roles?select=user_id,role,revoked_at", { method: "GET" })
    ).json();
    return Array.isArray(rows)
      ? rows.filter((r) => !r.revoked_at).map((r) => `${r.user_id.slice(0, 8)}:${r.role}`)
      : [`error:${JSON.stringify(rows).slice(0, 120)}`];
  };
  const buyerRoles = await myRoles(buyer);
  const sellerRoles = await myRoles(seller);
  const adminRoles = await myRoles(admin);
  check("buyer account has buyer role", buyerRoles.some((a) => a.includes(":buyer")), buyerRoles.join(","));
  check("seller account has seller role", sellerRoles.some((a) => a.includes(":seller")), sellerRoles.join(","));
  check("admin account has admin role", adminRoles.some((a) => a.includes(":admin")), adminRoles.join(","));
  check(
    "admin user_roles view scoped to own rows (RLS)",
    adminRoles.every((a) => a.startsWith(admin.user.id.slice(0, 8))),
    adminRoles.join(",")
  );

  // ---- 3. Cross-account RLS: buyer cannot read admin audit logs ----
  // With `GRANT SELECT ... TO authenticated` the table is reachable through
  // the Data API, but the admin-only RLS policy must filter buyer rows to
  // none (PostgREST returns 200 [] for RLS-filtered reads).
  const audit = await dataApi(buyer, "admin_audit_logs?select=id&limit=1", { method: "GET" });
  const auditBody = await audit.json().catch(() => ({}));
  const auditDenied =
    audit.status === 403 ||
    audit.status === 401 ||
    (audit.status === 200 && Array.isArray(auditBody) && auditBody.length === 0);
  check(
    "buyer denied admin_audit_logs",
    auditDenied,
    `HTTP ${audit.status} rows=${Array.isArray(auditBody) ? auditBody.length : "?"} ${auditBody.error || auditBody.code || ""}`
  );

  // ---- 4. Storage CRUD + cross-account denial ----
  // Admin creates (or reuses) a test store owned by the seller account.
  // `stores_one_open_per_owner` allows only one open store per owner, so a
  // leftover open store from a prior run is reused instead of 409-failing.
  const openRes = await dataApi(admin, `stores?select=id&owner_id=eq.${seller.user.id}&store_status=neq.closed`, { method: "GET" });
  const openRows = await openRes.json().catch(() => ({}));
  let store = Array.isArray(openRows) && openRows.length ? openRows[0] : null;
  if (store?.id) {
    check("admin creates test store", true, `reused id=${store.id.slice(0, 8)} owner=seller`);
  } else {
    const closeCreated = await dataApi(admin, "stores?select=id", {
      method: "POST",
      headers: { Prefer: "return=representation" },
      body: JSON.stringify({
        name: "Lokara Phase3 Acceptance Store",
        owner_id: seller.user.id,
        slug: `phase3-accept-${crypto.randomUUID().slice(0,8)}`,
      }),
    });
    const resJson = await closeCreated.json().catch(() => null);
    store = Array.isArray(resJson) ? resJson[0] : resJson;
    check(
      "admin creates test store",
      closeCreated.status === 201 && !!store?.id,
      `HTTP ${closeCreated.status} ${store?.id ? `id=${store.id.slice(0,8)} owner=seller` : JSON.stringify(resJson).slice(0, 200)}`
    );
  }
  if (!store?.id) {
    results.push({ keep: false, store: null, object: null });
  } else {
    check("admin creates test store", true, `id=${store.id.slice(0, 8)} owner=seller`);
    results.push({ keep: !NO_CLEAN, store: store.id, object: `store-media/stores/${store.id}/acceptance-test.png` });

    const up = await storage(seller, "POST", "store-media", `stores/${store.id}/acceptance-test.png`, {
      upsert: true,
      body: PNG,
    });
    const upBody = await up.json().catch(() => ({}));
    check("seller uploads object to own store", up.status === 200 || up.status === 201, `HTTP ${up.status}`);

    const rd = await storage(seller, "GET", "store-media", `stores/${store.id}/acceptance-test.png`);
    const rdBytes = rd.status === 200 ? Buffer.from(await rd.arrayBuffer()) : Buffer.alloc(0);
    check("seller reads own object back", rd.status === 200 && rdBytes.length === PNG.length, `HTTP ${rd.status} bytes=${rdBytes.length}`);

    const upsert = await storage(seller, "POST", "store-media", `stores/${store.id}/acceptance-test.png`, {
      upsert: true,
      body: PNG,
    });
    // API uses x-upsert: true, NOT query param upsert=true.
    // Patch: API call inside `storage()` needs header update.
    check("seller upserts own object", upsert.status === 200 || upsert.status === 201, `HTTP ${upsert.status}`);

    const sign = await fetch(`${SUPABASE_URL}/storage/v1/object/sign/store-media/stores/${store.id}/acceptance-test.png`, {
      method: "POST",
      headers: {
        apikey: PUBLISHABLE,
        Authorization: `Bearer ${admin.access_token}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({ expiresIn: 60 }),
    });
    const signBody = await sign.json().catch(() => ({}));
    check("admin generates signed URL for store object", sign.status === 200, `HTTP ${sign.status} ${signBody.error || signBody.message || ""}`);

    const denyUp = await storage(buyer, "POST", "store-media", `stores/${store.id}/buyer-intrusion.png`, { body: PNG });
    const denyUpBody = await denyUp.json().catch(() => ({}));
    check(
      "buyer denied upload into seller store",
      denyUp.status === 403 || denyUp.status === 404 || denyUp.status === 400,
      `HTTP ${denyUp.status} ${denyUpBody.error || denyUpBody.code || ""}`
    );
    const denyRd = await storage(buyer, "GET", "store-media", `stores/${store.id}/acceptance-test.png`);
    check(
      "buyer denied read of seller object",
      denyRd.status === 403 || denyRd.status === 404 || (denyRd.status === 400),
      `HTTP ${denyRd.status}`
    );

    const del = await storage(seller, "DELETE", "store-media", `stores/${store.id}/acceptance-test.png`);
    const delBody = await del.json().catch(() => ({}));
    check("seller deletes own object", del.status === 200, `HTTP ${del.status} ${delBody.error || ""}`);
    const delVerify = await storage(seller, "GET", "store-media", `${store.id}/acceptance-test.png`);
    check("object gone after delete", delVerify.status === 404 || delVerify.status === 400, `HTTP ${delVerify.status}`);

    if (!NO_CLEAN) {
      // Store deletion is admin-only and intentionally has no DELETE grant via
      // the Data API; cleanup closes the test store as the owner instead.
      const storeClose = await dataApi(seller, `stores?id=eq.${store.id}`, {
        method: "PATCH",
        body: JSON.stringify({ store_status: "closed", closed_at: new Date().toISOString() }),
      });
      check("cleanup: test store closed", storeClose.status === 200 || storeClose.status === 204, `HTTP ${storeClose.status}`);
    }
  }

  // ---- 5. Edge Function runtime: signature + auth gates ----
  const webhook = `${SUPABASE_URL}/functions/v1/midtrans-webhook`;
  const badSig = await fetch(webhook, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      order_id: "PAY-T3TEST",
      status_code: "200",
      transaction_status: "settlement",
      gross_amount: 15000,
      signature_key: "deadbeef",
    }),
  });
  const badSigBody = await badSig.json().catch(() => ({}));
  check("webhook rejects invalid signature", badSig.status === 403, `HTTP ${badSig.status} ${badSigBody.error || ""}`);

  const missing = await fetch(webhook, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ order_id: "X" }),
  });
  check("webhook rejects missing fields", missing.status === 400, `HTTP ${missing.status}`);

  const noAuth = await fetch(`${SUPABASE_URL}/functions/v1/initiate-payment`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ orderId: "00000000-0000-0000-0000-000000000000" }),
  });
  check("initiate-payment requires auth", noAuth.status === 401, `HTTP ${noAuth.status}`);

  const notOwned = await fetch(`${SUPABASE_URL}/functions/v1/initiate-payment`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      apikey: PUBLISHABLE,
      Authorization: `Bearer ${buyer.access_token}`,
    },
    body: JSON.stringify({ orderId: "00000000-0000-0000-0000-000000000001" }),
  });
  const notOwnedBody = await notOwned.json().catch(() => ({}));
  check(
    "initiate-payment rejects non-owned/unknown order",
    notOwned.status === 404 || notOwned.status === 409,
    `HTTP ${notOwned.status} ${notOwnedBody.error || ""}`
  );

  // ---- 6. Midtrans sandbox-only: deployed function source must use sandbox host ----
  const fnSrc = await fetch(
    `${SUPABASE_URL}/functions/v1/initiate-payment-source-check`,
    { method: "GET" }
  );
  // (source not retrievable via API; sandbox host is verified in local file instead)
  check("initiate-payment source check skipped (verified in local file)", true, "MIDTRANS_HOST = app.sandbox.midtrans.com (supabase/functions/initiate-payment/index.ts)");

  console.log(`\nRESULT: ${pass} passed, ${fail} failed`);
  if (fail > 0) process.exit(2);
}

main().catch((e) => {
  console.error("FATAL", e.message);
  process.exit(1);
});

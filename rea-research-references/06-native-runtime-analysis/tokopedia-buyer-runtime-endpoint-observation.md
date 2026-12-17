# Runtime Endpoint Observation — Tokopedia Buyer 45.4.5

**Date:** 2026-12-16 (Asia/Makassar)
**Related issue:** ISS-010 (static endpoint references are not runtime API evidence)
**Target:** `com.tokopedia.tkpd` v45.4.5, installed on `emulator-5554`
**Method:** `adb logcat -d` after app launch, filtered to PID 14868

---

## Observed endpoint

| Field | Value |
|---|---|
| URL | `https://lf16-gecko-source.tiktokcdn.com/obj/byte-gurd-source-sg/tiktok/fe/live/tiktok_ecom_hybrid_mall/global_runtime/runtime/template.sea.js` |
| Source component | `Forest_GeckoXAdapter` (Gecko/GeckoX JS runtime inside the app) |
| Log level | `I` |
| Log message | `... is not a cdn-multiple-version url` |
| Context | JS runtime template download for `tiktok_ecom_hybrid_mall` module |

## Interpretation

This is **observed** runtime evidence that the Tokopedia buyer app, on launch in this emulator, requested this CDN URL from the Gecko JS runtime. It is the first endpoint for this target where liveness was observed, not just inferred from a static string.

This URL is not in the DEX string-dump inventory (E-API-001 / E-API-002), confirming the static-vs-runtime gap flagged in ISS-010: static string scanning misses endpoints that are composed or fetched at runtime.

## Limitations

- Single capture window after initial launch; no steady-state or post-navigation capture yet.
- No request/response body captured (logcat only shows the URL string in an app log line).
- One observed host does not establish which hosts the app uses overall.

## Suggested next evidence step

Run a bounded mitmproxy or Charles-style capture during a defined buyer workflow (home screen -> product detail -> cart) to record request/response pairs for the same endpoints seen in the DEX string dump, closing the static-vs-runtime gap for specific paths.

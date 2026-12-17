# Runtime API and Network Observation Baseline

**Date:** 2026-12-16
**Status:** ESTABLISHED FOR PASSIVE LOGCAT OBSERVATION
**Related:** R-04 in `RESEARCH_ISSUES_AND_SOLUTIONS.md`, `05-data-api-analysis/api-static-strings.md`

---

## 1. Scope

Summarize the state of runtime API and network evidence across the four reference
applications on `emulator-5554` (Android 17, 16 KB page size).

---

## 2. Findings

### 2.1 Static Endpoint Inventory (Previously Established)

Static string extraction over all DEX files (`E-API-001`, `E-API-002`, `E-API-003`)
yielded the following path-like and host inventories:

| Target | DEX string hosts | Static endpoint paths |
|---|---:|---:|
| Shopee Buyer | 3,575 | 818 |
| Shopee Seller | 3,289 | 705 |
| Tokopedia Buyer | 11,827 | 1,263 |
| Tokopedia Seller (TikTok Shop) | 2,205 | 707 |

These are static strings, not observed network requests.

### 2.4 Runtime-Observed Endpoints

| Application | Host | Path / Nature | Class | Evidence |
|---|---|---|---|---|
| Shopee Seller | `play-aka.vod.shopee.com` | Live player CDN endpoint, returned inside a decoded `mms_vod` player config (`ver=1`, codec H264, `V720P`) | Live-observed config body | `E-RUN-016`, `09-evidence/runtime-logs/shopee-seller-network-20261216.log` line 1225 |
| Tokopedia Buyer | `lf16-gecko-source.tiktokcdn.com` | `.../template.sea.js` — Lynx/Gecko hybrid template asset | CDN asset, not a business API | `E-RUN-006` |
| Shopee Seller | `play.googleapis.com/play/log` | Google Play logging | Third-party telemetry | logcat |
| Shopee Seller | `android.googleapis.com/auth/devicekey` | Google account/device-key auth | Third-party auth infra | logcat |
| Tokopedia Seller (TikTok Shop) | `seller-us.tiktok.com/university/...` and `shop-academy-us.tiktok.com/university/...` | University/academy help links embedded in the app's local settings repository | Regional help/education endpoints | `E-RUN-017`, logcat line 1717 (`Keva` `__local_settings_data.sp`) |

### 2.5 Adaptive Bitrate Profile (Shopee Seller)

Observed in the same config body:

| Resolution band (max px) | Max bitrate (bps) | Min px |
|---:|---:|---:|
| 2,999 | 550,000 | 0 |
| 4,999 | 650,000 | 3,000 |
| 9,999,999 | 1,000,000 | 5,000 |

Codec: H264 (both H264 and H265 HD enabled). Resolution cap: V720P.
This is the configuration the running process actually uses, not a static string.

During isolated launch and first-screen observation windows:

- **Tokopedia Buyer (`E-RUN-006`):** Observed one live request to
  `https://lf16-gecko-source.tiktokcdn.com/obj/byte-gurd-source-sg/tiktok/fe/live/tiktok_ecom_hybrid_mall/global_runtime/runtime/template.sea.js`
  via `Forest_GeckoXAdapter`. This CDN URL was absent from the static DEX string
  table, proving that hybrid/dynamic template loading fetches infrastructure assets
  not visible statically.
- **Shopee Seller (`E-RUN-016`):** Observed a decoded live-player configuration
  emitted by the app's `mmslivelog` logger:

  ```json
  {
    "data": {
      "mms_vod": {
        "status": 0,
        "data": {
          "bandwidth_threshold": [
            { "max": 2999,    "max_bitrate": 550000, "min": 0 },
            { "max": 4999,    "max_bitrate": 650000, "min": 3000 },
            { "max": 9999999, "max_bitrate": 1000000, "min": 5000 }
          ],
          "decode_method": 0,
          "endpoint": "https://play-aka.vod.shopee.com",
          "ver": 1,
          "video_codec": "H264",
          "video_codec_max_defn": "V720P"
        }
      },
      "core_player": { "status": 0, "data": { "hd_enable": { "H264": 1, "H265": 1, "default": 1 } } }
    }
  }
  ```

  This is direct runtime evidence of a Shopee-owned endpoint
  (`play-aka.vod.shopee.com`) and of a remotely delivered player configuration
  (codec, resolution cap, three adaptive bitrate bands). It appears before any
  user interaction, on the login screen.
- **Shopee Buyer:** Standard passive logcat capture did not record application-level
  HTTP request URLs before the `E-RUN-012` abort.
- **TikTok Shop Seller:** Standard passive logcat capture recorded only
  `android.googleapis.com/auth/devicekey` and `play.googleapis.com/play/log`
  (Google infrastructure), no application-level endpoints during the login window.

### 2.3 Why the Seller Endpoint Appeared

Shopee's `mmslivelog` component logs its own decoded configuration body at INFO
level. That is a logging artifact, not a network capture: it proves the
configuration exists and came from remote delivery, but it does not capture the
surrounding HTTP exchange. It is still stronger evidence than a DEX string
because the values are the ones the running process actually holds.

---

## 3. Limitations

1. **No active proxy inspection:** Because no mitmproxy/Burp interception was
   configured in this session (to avoid trust-store configuration variables and
   certificate pinning complications), no full HTTP request/response payloads
   were captured.
2. **CDN versus API distinction:** The single observed runtime URL is a CDN asset,
   not a business transaction API. Core marketplace API calls (cart, checkout,
   orders) remain classified as `STATIC_HINT` from DEX strings, pending an
   authorized proxy or Frida inspection session.
3. **App-specific certificate pinning:** All four applications implement certificate
   pinning or network security configurations (`network_security_config.xml` in
   base manifests), which blocks simple uncalibrated proxying.

---

## 4. Next Steps

1. If active API observation is required, establish an authorized test proxy
   with appropriate pinning bypass (e.g., via Frida script or customized APK trust
   path) in a dedicated sandbox.
2. Rely on static DEX extraction (`endpoints-*.txt`) for Lokara API contract
   requirements until dynamic capture is specifically prioritized.

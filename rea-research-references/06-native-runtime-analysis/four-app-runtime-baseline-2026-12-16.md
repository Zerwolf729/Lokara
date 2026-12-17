# Runtime Observation — Four Reference Applications on `emulator-5554`

**Date:** 2026-12-16 (Asia/Makassar)
**Emulator:** `emulator-5554`, Android 17, `sdk_gphone16k_x86_64`, `abilist = x86_64,arm64-v8a`, `libndk_translation.so` (Berberis 16.0.0)
**Purpose:** Establish which reference applications install and render on this emulator image, and record the exact failure mode where they do not.

---

## Summary table

| Application | Package | Install | Launch | Render | Outcome |
|---|---|---|---|---|---|
| Tokopedia Buyer 45.4.5 | `com.tokopedia.tkpd` | Success | Yes | Yes (skeleton) | Aborts after JS JIT threshold (ISS-012) |
| TikTok Shop Seller 11.3.1 | `com.tiktokshop.seller` | Success | Yes | Yes (login screen) | Stable at capture time |
| Shopee Buyer 3.87.12 | `com.shopee.id` | Success | Yes | Black frame, then ANR dialog | Unstable under translation |
| Shopee Seller 3.62.74 | `com.shopee.shopeeseller` | Success | Not yet launched | — | — |

---

## 1. Install requirement — identical across all four

Every base APK declares:

```
android:requiredSplitTypes="base__abi,base__density"
```

Installing base + ABI only fails:

```
Failure [INSTALL_FAILED_MISSING_SPLIT: Missing split for <package>]
```

A density split is mandatory. The working remote/install command shape for this emulator:

```bash
adb install-multiple -g <base>.apk <config>.arm64_v8a.apk <config>.<density>.apk
```

**Observed fact:** for all four applications, base APK plus arm64 ABI split plus one density split installs successfully.

---

## 2. Tokopedia Buyer 45.4.5 — renders, then aborts

Screenshot: `09-evidence/screenshots/tokopedia/runtime-launch-2026-12-16.png`

Rendered bottom navigation, read from the screenshot:

1. Home
2. Feed
3. Transaction
4. Account

Content areas were in skeleton-placeholder state.

Launcher: `com.ss.android.ugc.aweme.splash.SplashActivity`.

Termination: `SIGABRT` in `libndk_translation.so` on `VMSDK_JS_THREAD`. Full backtrace and analysis in `tokopedia-buyer-runtime-launch-2026-12-16.md`, tracked as ISS-012.

---

## 3. TikTok Shop Seller 11.3.1 — renders a login screen

Screenshot: `09-evidence/screenshots/tiktokshop-seller-launch-2026-12-16.png`

Resumed activity at capture:

```
topResumedActivity=ActivityRecord{267261286 u0 com.tiktokshop.seller/.business.account.impl.business.AccountLoginRegisterActivity t11}
```

Screen content read from the screenshot:

- Heading: "Start selling with TikTok Shop"
- Region line: "United States Shop" with a "Change" control
- Actions: "Sign up with TikTok account", "Continue with Google", "Sign up with email/phone"
- Footer: "Already have an account? Log in"

**Observed fact:** on this emulator, with no locale override applied, the app presents a **United States** shop region, not Indonesia. This is a region-selection default in the running app, not a property of the reference-labelling in this repository.

### Interpretation boundary

This matters for the project's premise. The repository labels this target `TKP-SELLER` / Tokopedia Seller. The running app identifies itself as TikTok Shop, defaults to the United States region, and offers TikTok-account, Google, and email/phone sign-up. The application never presents a Tokopedia-branded surface in this observation.

The observed package identity is `com.tiktokshop.seller`, version 11.3.1. The project's own reconnaissance already recorded it as "TikTok Shop code base". The runtime observation is consistent with that, and does not support treating this binary as a Tokopedia-operated seller application without further evidence.

**This is a research-premise issue, not a tooling issue, and it needs a project decision.** It is recorded here as an observation with its evidence, not as a conclusion about what the project should do.

---

## 4. Shopee Buyer 3.87.12 — installs, ANRs

Launcher resolved from the decoded manifest (`shopee-buyer/decoded/base/AndroidManifest.xml`, line 176):

```
com.shopee.app.biz.home.ui.home.HomeActivity
```

The activity name recorded in earlier reconnaissance (`com.shopee.app.ui.home.HomeActivity`) does **not** exist in this version's manifest; that is an activity-alias (`com.shopee.app.ui.home.HomeActivity_`), not the launcher.

Launch:

```bash
adb shell am start -n com.shopee.id/com.shopee.app.biz.home.ui.home.HomeActivity
```

Process started (PID 17248, later 17634). Screenshot: `09-evidence/screenshots/shopee-buyer-ui-2026-12-16.png` shows the Android ANR dialog:

```
Shopee isn't responding
  Close app
  Wait
```

Resumed activity at that moment was `com.shopee.app.biz.home.ui.tutorial.TutorialActivity` — the onboarding tutorial, not the home feed.

Berberis-level aborts also appear in this process:

```
F berberis: frameworks/libs/binary_translation/base/exec_region.cc:30: CHECK failed: 0x0 != 0x0
F berberis: frameworks/libs/binary_translation/guest_os_primitives/guest_thread_map.cc:54: CHECK failed: it != map_.end()
```

**Observed fact:** Shopee Buyer installs and starts its tutorial activity on this emulator, then becomes unresponsive.

**Unknown:** whether the ANR is caused by the same translation layer, by network-first startup against unreachable Indonesia endpoints from a US-region emulator, or by both.

---

## 5. Shopee Seller 3.62.74 — installed, not launched

Install with base + `config.arm64_v8a` + `config.mdpi`: `Success`.

Launch not yet performed at end of this session.

---

## 6. Conclusions that the evidence supports

- All four reference applications install from their own split sets on this emulator image.
- Split-base-only installation is impossible for all four; the `base__density` requirement is uniform.
- The emulator's ARM translation layer is the binding constraint on runtime work for the ByteDance-derived applications, and is implicated in the Shopee Buyer ANR.
- The seller target labelled "Tokopedia Seller" runs as TikTok Shop with a United States region default. This conflicts with the project premise and needs a decision.

## 7. Unknowns

- Whether any of the four applications can complete a full buyer or seller workflow on this emulator image.
- Whether a physical arm64 device would remove the translation failure.
- Whether Shopee Seller launches and renders.
- Whether Shopee Buyer's ANR is translation-caused or network-caused.

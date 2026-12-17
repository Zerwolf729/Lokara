# Shopee Seller 16 KB Page-Size Compatibility Dialog

**Date:** 2026-12-16 (Asia/Makassar)
**Target:** `com.shopee.shopeeseller` 3.62.74
**Emulator:** `emulator-5554`, Android 17, `sdk_gphone16k_x86_64`

## Observed

On first launch after install, the system displayed an "Android App Compatibility" dialog:

> This app isn't 16 KB compatible. RELRO alignment check failed. This app will be run using page size compatible mode. For best compatibility, please recompile the application with 16 KB support.

Dialog enumerated arm64-v8a shared libraries that are not 16 KB aligned (all `Unknown error` except `libtoolChecker.so: RELRO segment not aligned`), including `libmmessageigestwrapper.so`, `libreact_render_mounting.so`, `libmmcafx.so`, `libnative-aurora.so`, `libreact_render_core.so`, `libfd-native-lib.so`, and others.

The dialog had `OK` and `Don't Show Again` buttons.

## Observed consequence

Process 19267 (`com.shopee.shopeeseller`) terminated (`has died: fg TOP`), then restarted into `com.shopee.app.ui.auth2.seller.signuplogin.SellerSignUpLoginActivity_`. The emulator reports `Unexpected CPU variant for x86: x86_64` from the app's own logcat, indicating it was not built for the x86 host and is running under translation.

## Interpretation

- This is an app compatibility condition, not a crash. The app was recompiled without 16 KB page support and runs in `page size compatible mode` on an emulator that reports 16 KB page size (16384-byte pages observed in the native crash report: `Page size: 16384 bytes`).
- Shopee Seller is a React Native app (from the native library names `libreact_render_*`).
- The CPU-variant log message is not an error; it is a warning that the app's JIT/variant dispatch table does not include `x86_64`.

## Screenshot

`09-evidence/screenshots/shopee-seller-launch-2026-12-16.png`

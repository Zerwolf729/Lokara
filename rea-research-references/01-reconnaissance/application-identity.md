# Application Identity and Package Inventory

**Research Phase:** PHASE-02 — Application Reconnaissance  
**Date:** 2026-12-15  
**Evidence:** E-APK-001 through E-APK-004, E-MAN-001 through E-MAN-004

This document records the verified identity, structure, and integrity of the four reference applications. All findings are from static inspection of the extracted APK splits and the XAPK container manifests. The APKs were never executed during this stage.

---

## 1. Summary Table

| Reference ID | Application | Package | Version | Version Code | Min SDK | Target SDK | Classes (DEX) | Resources | APK Size (base) |
|---|---|---|---|---|---|---|---|---|---|
| SHP-BUYER | Shopee | `com.shopee.id` | 3.87.12 | 38712 | 23 | 36 | 64,079 | 6,778 | 77.3 MB |
| SHP-SELLER | Shopee Seller Center | `com.shopee.shopeeseller` | 3.62.74 | 36274 | 21 | 36 | 55,805 | 6,091 | 75.9 MB |
| TKP-BUYER | Tokopedia | `com.tokopedia.tkpd` | 45.4.5 | 320450405 | 23 | 36 | 255,903 | 13,822 | 95.1 MB |
| TKP-SELLER | TikTok Shop Seller Center | `com.tiktokshop.seller` | 11.3.1 | 110301 | 23 | 35 | 31,201 | 4,113 | 66.2 MB |

All four package identifiers match the expected identifiers documented in `RESEARCH_MASTER_GUIDE.md` §3.2. No package substitution was needed.

**Observation:** The TKP-SELLER sample is distributed as "TikTok Shop Seller Center" (`com.tiktokshop.seller`). Its identity is the integrated TikTok Shop seller application, which the README identifies as the reference for the Tokopedia/TikTok Shop seller ecosystem. Any Tokopedia-specific seller workflow found in it must be distinguished from TikTok Shop workflows (§3.3 of the Master Guide).

---

## 2. Original File Integrity

Original XAPK files are preserved unchanged under `00-reference-apks/<role>/original/`.

| Reference ID | Original Filename | Size (bytes) | SHA-256 |
|---|---|---|---|
| SHP-BUYER | Shopee+Indonesia_3.87.12_APKPure.xapk | 116,396,275 | `3011f1bc2e95e029651f19ad4ca83c8dc02da7412480ce7ce746c48077a55141` |
| SHP-SELLER | Shopee+Seller+Center_3.62.74_APKPure.xapk | 107,024,891 | `69b56541bc04478fc3fc41c272b596677c9d4300972997d8b6d12e4d45ebc625` |
| TKP-BUYER | Tokopedia_45.4.5_APKPure.xapk | 180,524,699 | `8e00b4d66a8b50c5c2d29e6a3562f9a0a6d424b0db677303e9cfc2dfac9d23fa` |
| TKP-SELLER | TikTok+Shop+Seller+Center_11.3.1_APKPure.xapk | 154,750,128 | `0dc0bdd8c810c62506aca2655d18b7243edb34fc4bf400279f013a1099c3bfc4` |

Hashes were calculated with `Get-FileHash -Algorithm SHA256`. The full record is also in `09-evidence/sha256-original-xapk.txt`.

**Confidence:** VERIFIED for file presence, size, and checksum.  
**Limitation:** Publisher authenticity was not independently confirmed. Signing certificate verification (`signature_verification: "not_performed"` in REA output) remains UNKNOWN. The acquisition source is APKPure; no trusted-source comparison was performed.

---

## 3. Archive Structure

Each XAPK is a ZIP container with a bundled `manifest.json` metadata file and one or more split APK members. All members were extracted into `00-reference-apks/<role>/extracted/<version>/apk-splits/`.

### SHP-BUYER (3 members)
- Base: `com.shopee.id.apk`
- ABI: `config.arm64_v8a.apk`
- Density: `config.mdpi.apk`

### SHP-SELLER (3 members)
- Base: `com.shopee.shopeeseller.apk`
- ABI: `config.arm64_v8a.apk`
- Density: `config.mdpi.apk`

### TKP-BUYER (32 members)
- Base: `com.tokopedia.tkpd.apk`
- 20 locale/density configs (`config.ar` … `config.zh`, `config.xxhdpi`)
- ABI: `config.arm64_v8a.apk`
- 10 dynamic-feature splits: `df_a_dex`, `df_kakao`, `df_line`, `df_line_nonus`, `df_location`, `df_oppo_hyperboost`, `df_pns_biz`, plus `config.arm64_v8a` companions for the Kakao, LINE, location, and OPPO modules

### TKP-SELLER (9 members)
- Base: `com.tiktokshop.seller.apk`
- ABIs: `config.arm64_v8a.apk`, `config.armeabi_v7a.apk`
- Densities: `config.ldpi`, `config.mdpi`, `config.tvdpi`, `config.xhdpi`, `config.xxhdpi`, `config.xxxhdpi`

**Observation:** Only `config.arm64_v8a` splits were inspected for native library inventory. The density and locale splits were not opened in this stage. TKP-BUYER includes the `df_*` dynamic-feature APKs, which means the base APK alone does not contain every component of that application.

---

## 4. Inspection Method

| Step | Tool | Command / Operation |
|---|---|---|
| Archive inventory | PowerShell `System.IO.Compression` | Enumerate XAPK entries |
| Extraction | `09-evidence/tools/extract-xapk.ps1` | Extract into `extracted/<version>/apk-splits/` |
| SHA-256 | PowerShell `Get-FileHash` | Per original XAPK |
| Manifest and DEX analysis | REA CLI 7.1.0 → JADX headless 0.8.0 | `rea inspect-android-package <base.apk> --detail complete --format json` |
| Raw output | `09-evidence/raw/<ref-id>/android-package.json` | Full Evidence records |
| Summaries | `09-evidence/tools/summarize-android-package.mjs` | Derived summaries in `09-evidence/recon-<ref-id>.txt` |

### Environment notes

- `JAVA_HOME` was set to `C:\Program Files\Java\jdk-25`, which does not exist. The JADX bridge failed with a `java_runtime` / `runtime_missing` error.
- Fixed by setting `JAVA_HOME=C:\Program Files\Java\jdk-26.0.1` (contains `jdk.compiler`) for the inspection process only. No system configuration was changed.
- JADX default heap (3,042 MiB) was insufficient for TKP-BUYER's base APK (`Java heap space` during `load_apk`). Fixed per-process with `REA_JADX_HEAP_MIB=6144`.
- JADX default operation deadline is 120,000 ms. Raised to 600,000 ms per process with `REA_JADX_OPERATION_TIMEOUT_MS=600000`.

These are environment constraints, not limitations of the reference applications. They are recorded so the analysis is reproducible.

---

## 5. Android Manifest Summary per Application

### SHP-BUYER — `com.shopee.id` 3.87.12
- Launcher: `com.shopee.app.biz.home.ui.home.HomeActivity`
- Components: 512 (activity 269, activity-alias 165, provider 10, receiver 35, service 33); component inventory status `partial` (capacity limit reached)
- Exported components: 39
- Activities with deep-link intent filters: 6
- Permissions: 66
- Noteworthy permissions: `QUERY_ALL_PACKAGES`, `SYSTEM_ALERT_WINDOW`, `SCHEDULE_EXACT_ALARM`, `NFC`, `READ_CONTACTS`, `FOREGROUND_SERVICE_PHONE_CALL`, `MANAGE_OWN_CALLS`, `USE_BIOMETRIC`, `USE_FINGERPRINT`, `DETECT_SCREEN_RECORDING`, `DETECT_SCREEN_CAPTURE`

### SHP-SELLER — `com.shopee.shopeeseller` 3.62.74
- Launcher: `com.shopee.app.ui.home.HomeActivity_`
- Components: 395 (activity 314, provider 9, receiver 29, service 43); status `complete`
- Exported components: 28
- Activities with deep-link intent filters: 3
- Permissions: 64
- Noteworthy permissions: same broad set as buyer minus `MANAGE_OWN_CALLS`-adjacent services; includes `SYSTEM_ALERT_WINDOW`, `NFC`, `READ_CONTACTS`, biometrics

### TKP-BUYER — `com.tokopedia.tkpd` 45.4.5
- Launcher: `com.ss.android.ugc.aweme.splash.SplashActivity`
- Components: 512 (activity 420, activity-alias 1, provider 12, receiver 32, service 47); status `partial` (capacity limit)
- Exported components: 45
- Activities with deep-link intent filters: 32
- Permissions: 48
- Noteworthy permissions: `ACCESS_LOCAL_NETWORK`, `CALL_PHONE`, `SET_WALLPAPER`, `com.tiktok.preload.permission.IDENTIFY`, `com.tiktok.manager.SYS_START_PERMISSION`, Amazon ADM and Huawei push permissions

### TKP-SELLER — `com.tiktokshop.seller` 11.3.1
- Launcher: `com.tiktokshop.seller.AppLauncher` plus aliases `AppLauncher.ID` and `AppLauncher.Default`
- Components: 192 (activity 141, activity-alias 3, provider 13, receiver 9, service 26); status `complete`
- Exported components: 15
- Activities with deep-link intent filters: 5
- Permissions: 22 (smallest of the four)
- Noteworthy permissions: `POST_NOTIFICATIONS`, `READ_MEDIA_IMAGES/VIDEO`, `CAMERA`, `AD_ID`, FCM/Huawei push

---

## 6. Duplicate and Capacity Findings

- REA reports component inventory for SHP-BUYER and TKP-BUYER as `partial` because the inventory reached its declaration capacity limit (512 declarations). Therefore the exported-component counts for those two applications are lower bounds, not totals.
- SHP-BUYER's component list contains 165 `activity-alias` entries. These are alias declarations, not separate activities. Activity counts in the table include aliases; treat "269 activities" as "104 direct activity declarations plus 165 aliases".
- SHP-SELLER and TKP-SELLER have `complete` component inventories.

---

## 7. Verification Status

| Check | SHP-BUYER | SHP-SELLER | TKP-BUYER | TKP-SELLER |
|---|---|---|---|---|
| File exists, readable | VERIFIED | VERIFIED | VERIFIED | VERIFIED |
| SHA-256 recorded | VERIFIED | VERIFIED | VERIFIED | VERIFIED |
| Archive structure recorded | VERIFIED | VERIFIED | VERIFIED | VERIFIED |
| Split APKs extracted | VERIFIED | VERIFIED | VERIFIED | VERIFIED |
| Package name from manifest | VERIFIED | VERIFIED | VERIFIED | VERIFIED |
| Version name and code | VERIFIED | VERIFIED | VERIFIED | VERIFIED |
| Manifest parsed | VERIFIED | VERIFIED | VERIFIED | VERIFIED |
| Component inventory complete | PARTIAL (512 cap) | COMPLETE | PARTIAL (512 cap) | COMPLETE |
| Signing certificate | NOT_TESTED | NOT_TESTED | NOT_TESTED | NOT_TESTED |
| Publisher authenticity | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |
| Runtime behavior | NOT_TESTED | NOT_TESTED | NOT_TESTED | NOT_TESTED |

---

## 8. Limitations

1. REA's Android inspection summarizes the root `AndroidManifest.xml` and DEX metadata. It does not verify APK signatures, resolve split APK resources, or establish runtime behavior.
2. TKP-BUYER has dynamic-feature APKs (`df_*`) that were inventoried but not decompiled. Its component picture from the base APK is incomplete by design.
3. Density and locale splits were not decompiled. Resource resolution may depend on them.
4. The XAPK-level `manifest.json` permissions list and the REA-parsed manifest permission list are not guaranteed identical (the XAPK list is the publisher's declaration; the REA list is the parsed `uses-permission` set). Both were captured; discrepancies were not investigated.
5. Component capacity limits mean exported-component counts are not exhaustive for the two buyer applications.

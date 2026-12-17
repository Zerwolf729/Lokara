# Native Libraries and Runtime Environment — Static Inventory (PHASE-07)

**Research Phase:** PHASE-07 (starting) — Android Runtime and Native Analysis  
**Date:** 2026-12-15  
**Evidence:** native library inventories derived from `config.arm64_v8a` / `config.armeabi_v7a` split APK ZIP entries; `09-evidence/raw/dex-strings/` for framework markers

No native binary was opened in Ghidra. No runtime was observed. This is a filename-level inventory plus environment readiness recording.

---

## 1. Environment Readiness (verified this session)

| Component | Verified state | Evidence |
|---|---|---|
| REA CLI | 7.1.0 installed (`C:/Users/Lenovo/AppData/Roaming/npm/rea`) | `rea --version` |
| Node.js | v26.15.0 | `node -v` |
| Java | JDK 25/26 present; **`JAVA_HOME` pointed at missing `C:\Program Files\Java\jdk-25`** | JADX `java_runtime` failure, fixed per-process |
| JADX headless bridge | 0.8.0 working via REA | `inspect-android-package` succeeded |
| apktool | **NOT installed** | REA `capability_unavailable` on `decode-android-resources` |
| Ghidra | **NOT confirmed installed** | `analyzeHeadless` not on PATH |
| ADB | **NOT on PATH** | `adb` not found |
| Physical device/emulator | **NOT observed in session** | No ADB target |

**Blockers:** BLK-007 (Ghidra/ADB unavailable) and BLK-006 (publisher authenticity) remain open as described in the tracker.

---

## 2. Native Library Inventory (filenames only)

Counts derived from split-APK ZIP entries matching `lib/<abi>/*.so`.

| App | ABI(s) | Library count |
|---|---|---|
| SHP-BUYER | arm64-v8a | 168 |
| SHP-SELLER | arm64-v8a | 158 |
| TKP-BUYER | arm64-v8a | 191 (+ 1–2 per dynamic-feature module) |
| TKP-SELLER | arm64-v8a, armeabi-v7a | 115 / 114 |

### 2.1 Shopee (Buyer and Seller)

Shared libraries include:
- React Native runtime: `libhermes.so`, `libhermes-executor-release.so`, `libhermes_executor_v2.so`, `libhermesinstancejni.so`, `libfb*.so`, `libfbjni*.so`, `libfolly_*.so`, `libfastjsstack.so`
- Networking: `libcronet.102.0.5005.61.so`
- Media: `libffmpegsz*.so`, `libalc_minimp4_muxer.so`, `libavif_android.so`
- Protection/anti-tamper (Shopee-specific names): `libSargeras.so`, `libSulfuras.so`, `libNornTarget.so`, `libPNCT.so`, `libHashSecurity.so`, `libGXAnalyzeDREAndroid.so`
- Hooking/instrumentation related: `libbytehook.so`, `libbinder_call.so`, `libart_sym` (in some variants)

### 2.2 Tokopedia Buyer / TikTok Shop Seller

Shared ByteDance-platform libraries:
- Security: `libavocadoguard.so`, `libbdsword.so`, `libartshadowhook.so`, `libEncryptor.so`
- Media/video editing: `libAGFX.so`, `libByteVC1_dec.so`, `libByteVC2dec.so`, `libNLE*.so` (editor/media NLE modules), `libanimax*.so`
- Service/config: `libTTMachineCore.so`, `libTTMStrategyCenter.so`, `libconfigcenter.so`, `libcybertron_base.so`, `libdelta.so`
- Analytics/logging: `libapplog_rust.so`, `libalog.so`, `libbytenn.so`
- Camera/AR (seller only): `libfastcv.so`, `libeffect.so`

---

## 3. Interpretation

- Native code is primarily **framework/SDK support** (React Native, media, networking, protection), not marketplace business logic. Business logic lives in DEX.
- Shopee's protection libraries and ByteDance's guard libraries indicate anti-tamper investment. Lokara does not need equivalents for a first-party Flutter app.
- **NOT_TESTED:** JNI bindings, symbol exports, function behavior. Any claim about specific native functionality would require `open_binary` + Ghidra analysis or `inspect-android-jni-bindings`.

---

## 4. Next Steps (if approved tooling becomes available)

1. Run `rea inspect-android-jni-bindings` on the base APKs to link DEX native declarations to JNI exports (static, no execution).
2. If a concrete native question arises (e.g., an integrity-check or media pipeline), open the specific library with Ghidra via `open_binary` with `provider_id` after confirming Ghidra is installed.
3. If a device becomes available, use REA ADB tools for runtime launch, screenshots, and logcat — with authorization.

---

## 5. Credential-Like String Review (Static, Read-Only, 2026-12-15)

A scan of `09-evidence/raw/dex-strings/tokopedia-seller.txt` for credential-like identifiers found 17 matching lines: `access_key`, `access_key_id`, `app_key`, `client_key`, `client_key_config`, `client_key_sign_enabled`, `secret_key`, and `CLIENT_KEY`.

**Interpretation:** these are identifier names present in DEX string tables, not values. No secrets were printed or stored. Whether any actual credential value is embedded (e.g., in BuildConfig or a hardcoded resource) is NOT_TESTED.

**Policy:** do not copy or store any credential-looking value. If a later step needs to inspect one, do so on a redacted basis and record only that the identifier exists.

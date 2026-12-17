# PHASE-07 — Native Library, ABI, and JNI Survey

**Date:** 2026-12-16
**Status:** COMPLETED (static) — runtime lifecycle PARTIAL, Ghidra function bodies NOT_TESTED
**Primary Folder:** `06-native-runtime-analysis`
**Tool:** `09-evidence/tools/native-symbol-survey.mjs` (Node v26.15.0, `llvm-readelf` NDK 28.2.13676358)

---

## 1. Method

For every arm64-v8a library in each application's `config.arm64_v8a` split:

1. `llvm-readelf -h` for ELF class, machine, and type (AND-002).
2. `llvm-readelf --dyn-syms -W` for dynamic symbol counts and JNI entry points (AND-003, AND-004).

A `Java_*` export proves a JNI entry point exists in that binary. It does **not**
prove the entry point is reachable or that it was ever invoked. Runtime linkage
evidence is separate and is recorded in section 5.

No function bodies were disassembled. Ghidra was used only to test whether the
two non-ELF containers were loadable (they are not; see `E-NAT-018`).

Raw output: `09-evidence/raw/native-symbols/<ref>.json` and `<ref>.md`.

---

## 2. Results Summary

| Application | Entries in `lib/arm64-v8a` | ELF libraries | Non-ELF entries | Libraries exporting JNI | Total JNI exports | Total exported functions |
|---|---:|---:|---:|---:|---:|---:|
| Shopee Buyer 3.87.12 | 169 | 169 | 0 | 106 | 880 | — |
| Shopee Seller 3.62.74 | 159 | 159 | 0 | 95 | 834 | — |
| Tokopedia Buyer 45.4.5 | 192 | 187 | 5 | 141 | 8,564 | — |
| Tokopedia Seller 11.3.1 | 116 | 116 | 0 | 79 | 5,836 | — |

Architecture: all ELF libraries report `ELF64` / `AArch64` / `DYN (Shared object file)`.

The 5 non-ELF Tokopedia Buyer entries are the ZIP-wrapped DEX and `\x7fKOM`
containers documented in `E-NAT-014`, `E-NAT-017`, `E-NAT-018`.

**Observation:** the ByteDance/TikTok stack carries roughly 7–10× more JNI entry
points than the Shopee stack. The NLE (video editing) family alone accounts for
most of it. This is consistent with the Tokopedia/TikTok apps shipping a full
media-editing SDK, which the Shopee apps do not.

---

## 3. Highest-JNI Libraries Per Application

### Shopee Buyer

| Library | JNI exports | Sample JNI entry points | Interpretation |
|---|---:|---|---|
| `libzstd-jni-1.5.7-6.so` | 148 | `Java_com_github_luben_zstd_*` | Third-party zstd compression binding |
| `librtc_voice_engine.so` | 130 | `Java_com_rtc_voiceengine_api_setUserRole`, `..._NativeEngine_setServerMode` | Voice/video RTC engine |
| `libsszrtmp.so` | 74 | `Java_com_shopee_sz_yasea_szlibrtmp_SSZRtmpClient_nativeClose` | Shopee RTMP streaming client |
| `libzbar.so` | 48 | `Java_com_yanzhenjie_zbar_Symbol_getType` | QR/barcode scanning |
| `libmedia_sdk.so` | 42 | `Java_com_shopee_sz_mediasdk_medianative_sdk_gif_GifInfoHandle_openDirectByteBuffer` | Shopee media pipeline |

### Shopee Seller

| Library | JNI exports | Sample JNI entry points | Interpretation |
|---|---:|---|---|
| `libzstd-jni-1.5.7-4.so` | 148 | `Java_com_github_luben_zstd_*` | Third-party zstd compression binding |
| `librtc_voice_engine.so` | 130 | `Java_com_rtc_voiceengine_api_setUserRole` | Voice/video RTC engine |
| `libsszrtmp.so` | 112 | `Java_com_shopee_sz_yasea_szlibrtmp_SZRtmpFlvMuxerV2_writeVideoWithSei2` | RTMP muxer, seller live-selling surface |
| `libzbar.so` | 48 | `Java_com_yanzhenjie_zbar_Symbol_getType` | QR/barcode scanning |
| `libmedia_sdk.so` | 42 | `Java_com_shopee_sz_mediasdk_medianative_sdk_gif_GifInfoHandle_restoreSavedState` | Shopee media pipeline |

### Tokopedia Buyer

| Library | JNI exports | Sample JNI entry points | Interpretation |
|---|---:|---|---|
| `libNLEEditorJni.so` | 3,319 | `Java_com_bytedance_ies_nle_editor_1jni_NLEEditorJniJNI_NLEStyText_1setFloatFontSize` | ByteDance NLE video-editor core |
| `libvolcenginertc.so` | 1,426 | `Java_com_ss_pusher_core_base_TEBundle_nativeRemove`, `..._EffectWrapper_native*` | Volcengine RTC + effect pipeline |
| `libNLEMediaJni.so` | 871 | `..._NLEVideoSWEncodeSettings_1mGop_1set` | NLE media encode settings |
| `libNLEMediaPublicJni.so` | 518 | `..._NLEMediaSettingsController_1setForceDetectForFirst` | NLE public media settings |
| `libEffectEditorJni.so` | 404 | `Java_com_bytedance_ies_effecteditor_swig_EffectEditorJniJNI_UIAnnotationOptionItem_1iconPath_1set` | Visual effect editor |

### Tokopedia Seller (TikTok Shop)

| Library | JNI exports | Sample JNI entry points | Interpretation |
|---|---:|---|---|
| `libNLEEditorJni.so` | 3,233 | `..._NLETimeSpaceNode_1getRelativeHeight` | NLE video-editor core |
| `libNLEMediaJni.so` | 816 | `..._NLEVideoSWEncodeSettings_1mGop_1set` | NLE media encode settings |
| `libNLEMediaPublicJni.so` | 475 | `..._NLEMediaSettingsController_1setForceDetectForFirst` | NLE public media settings |
| `libNLETemplateModelJni.so` | 312 | `..._NLETemplateJNI_INLETemplateMattingService_1change_1ownership` | Template/matting model |
| `libjato.so` | 164 | `Java_com_bytedance_common_jato_gfx_GLBoost_nativePromote` | ByteDance JATO runtime (GC/GL boost) |

The `_1` in these names is the JNI mangling of `_`. `NLEEditorJniJNI_NLEStyText_1setFloatFontSize`
is really `NLEEditorJniJNI.NLEStyText.setFloatFontSize`.

---

## 4. Findings

| ID | Finding | Confidence |
|---|---|---|
| F-07-01 | All arm64-v8a libraries in all four applications are `ELF64` / `AArch64` / `DYN`. No 32-bit ELF library is present in the arm64 split; Tokopedia Seller's `armeabi-v7a` split was not surveyed. | VERIFIED |
| F-07-02 | Shopee Buyer exports 880 JNI entry points across 106 libraries; Shopee Seller 834 across 95. | VERIFIED |
| F-07-03 | Tokopedia Buyer exports 8,564 JNI entry points across 141 libraries; Tokopedia Seller 5,836 across 79. | VERIFIED |
| F-07-04 | The dominant JNI surface in both ByteDance apps is the NLE video-editor family (`libNLEEditorJni.so` 3,319 / 3,233 exports). No marketplace business logic appears in that family. | VERIFIED |
| F-07-05 | Shopee's largest JNI surfaces are third-party bindings (zstd, zbar) plus Shopee's own RTMP/media SDK (`libsszrtmp.so`, `libmedia_sdk.so`) and an RTC voice engine. | VERIFIED |
| F-07-06 | Shopee Seller's RTMP muxer exports exceed Shopee Buyer's (112 vs 74), consistent with the seller app being the live-selling client. | VERIFIED (count) / INFERRED (purpose) |
| F-07-07 | JNI entry points are structural. None of them are proven invoked at runtime by this survey alone. | NOT_TESTED |

---

## 5. Runtime Cross-Check (partial)

Runtime library-load evidence already collected in this project overlaps this
survey. Where a JNI-exporting library was also observed loading at runtime, the
structural finding is upgraded:

| Application | Runtime evidence | Observation |
|---|---|---|
| Shopee Seller | `E-RUN-011`, `E-NAT-015` | 17 app libraries loaded on startup/login out of 159 shipped. |
| Tokopedia Seller | `E-RUN-015` | 56 app libraries loaded on startup/login out of 116 shipped. |
| Shopee Buyer | `E-NAT-016` | 18 app libraries loaded before the `E-RUN-012` abort. |
| Tokopedia Buyer | `E-RUN-003` | `libttmverify.so`, `liblynx.so`, `liblynxtrace.so`, `libsysoptimizer.so`, `libres_memory.so`, `libicu.so`, `libwasm.so` loaded. |

The NLE/JNI-heavy libraries were **not** observed loading during login screens,
which matches the expectation that a video editor initializes only when the user
opens the corresponding flow.

---

## 6. Task Status

| Task | Status | Basis |
|---|---|---|
| AND-001 Identify native library inventory | COMPLETED | `E-NAT-001`, this survey |
| AND-002 Record ABI and ELF architecture | COMPLETED | `ELF64/AArch64/DYN` for all libraries |
| AND-003 Identify relevant native exports/imports | COMPLETED | dynamic symbol survey, all four apps |
| AND-004 Investigate JNI references where relevant | COMPLETED (static) | JNI export inventory; runtime call tracing NOT_TESTED |
| AND-005 Investigate runtime lifecycle behavior | PARTIAL | launch/login windows captured for all four; deeper flows blocked (see Phase 7 note) |
| AND-006 Investigate relevant permission behavior | PARTIAL | permissions counted from manifest; per-permission runtime prompts NOT_TESTED |
| AND-007 Identify Flutter-specific indicators | COMPLETED | no `libflutter.so`/`libapp.so` in any of the four; none of the targets is Flutter (see section 7) |
| AND-008 Investigate platform-channel indicators | NOT APPLICABLE | no Flutter targets; React Native bridge documented for Shopee |
| AND-009 Use Ghidra only for justified native tasks | COMPLETED (minimal) | used once to test the two `\x7fKOM` containers; declined to load them |
| AND-010 Record limitations and unresolved native findings | COMPLETED | section 8 |

---

## 7. Framework Indicators

| Application | Flutter (`libflutter.so`, `libapp.so`) | React Native (Hermes) | Evidence |
|---|---|---|---|
| Shopee Buyer | Absent | Present (`libhermes.so`, `libhermes-executor-release.so`) | `E-RUN-012`, `E-RUN-013` |
| Shopee Seller | Absent | Present (`libhermes*`, `libreact_render_*`) | `06-native-runtime-analysis/shopee-seller-16kb-page-size-2026-12-16.md` |
| Tokopedia Buyer | Absent | Absent (ByteDance shell) | this survey |
| Tokopedia Seller | Absent | Absent (ByteDance shell) | this survey |

None of the four reference applications is a Flutter application. Lokara is
planned as Flutter; that is an independent choice, not a pattern copied from the
references.

---

## 8. Limitations

1. No function bodies were disassembled. Exported symbol names are the only
   native-semantics evidence in this report.
2. A JNI export is a structural fact, not proof of use. Only four launch/login
   windows were captured, and only a small fraction of shipped libraries load in
   those windows.
3. The `armeabi-v7a` split of Tokopedia Seller was not surveyed. The arm64 split
   is the relevant one for modern devices.
4. Ghidra was not used for function analysis. The two `\x7fKOM` containers are
   not loadable by Ghidra 12.2 (`E-NAT-018`).
5. JNI parameter types were not enumerated; only entry-point names were counted.

---

## 9. Evidence

- `E-NAT-001` (class inventory), `E-NAT-010`…`E-NAT-013` (ELF audits),
  `E-NAT-014` (non-ELF probe), `E-NAT-017`, `E-NAT-018` (Ghidra format test)
- `E-RUN-003`, `E-RUN-011`, `E-RUN-012`, `E-RUN-013`, `E-RUN-015`, `E-NAT-015`, `E-NAT-016`
- Raw: `09-evidence/raw/native-symbols/{shopee-buyer,shopee-seller,tokopedia-buyer,tokopedia-seller}.json|.md`
- Tool: `09-evidence/tools/native-symbol-survey.mjs`

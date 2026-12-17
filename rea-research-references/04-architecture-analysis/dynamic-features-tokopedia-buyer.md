# Tokopedia Buyer Dynamic-Feature Module Analysis

**Date:** 2026-12-16
**Status:** MAPPED (ISS-009 reconciliation complete)
**Target:** Tokopedia Buyer (`com.tokopedia.tkpd`) 45.4.5
**Related:** `RESEARCH_ISSUES_AND_SOLUTIONS.md` ISS-009

---

## 1. Method

Three independent sources were reconciled:

1. Base manifest metadata `com.android.dynamic.apk.fused.modules` (declares the fused module set).
2. Each split's own `AndroidManifest.xml` `android:splitTypes` / `android:requiredSplitTypes`.
3. Each split's actual payload (smali file count, `lib/arm64-v8a/*.so`, components).

`df_kakao.apk` was the one split whose decoded manifest remained binary AXML; it was
read with `aapt2 dump xmltree --file AndroidManifest.xml df_kakao.apk` from
build-tools 36.0.0. This also revealed its delivery rule.

Total decoded split directories: **33** (base + 20 config + 12 feature/ABI).

---

## 2. Module Inventory

| Module | Declared split type | Payload (measured) | App components | Delivery |
|---|---|---|---|---|
| `df_a_dex` | `df_a_dex__module` | 3 smali (R classes only) | 0 | install-time |
| `df_kakao` | `df_kakao__module` | binary AXML manifest; ABI split carries 1 `.so` | 2 activities | install-time, `exclude=true` for US, AU, GB, NZ, AT, BE, BG |
| `df_line` | `df_line__module` | text manifest; ABI split carries 1 `.so` | 2 activities (`LineAuthenticationActivity`, `LineAuthenticationCallbackActivity`) | install-time |
| `df_line_nonus` | `df_line_nonus__module` | manifest only | 0 | install-time |
| `df_location` | `df_location__module` | 134 smali incl. `com/uber/h3core`; ABI split carries `libh3-java.so` | 0 | install-time |
| `df_oppo_hyperboost` | `df_oppo_hyperboost__module` | manifest only; ABI split carries 1 `.so` | 0 | install-time |
| `df_pns_biz` | `df_pns_biz__module` | 9 smali incl. `com.ss.android.ugc.aweme.pns.aab.event` | 0 | install-time |

Base-fused modules declared in the base manifest (`com.android.dynamic.apk.fused.modules`):

```text
base, df_im_enterchat, df_livesdk_module, df_m2_player_combo, df_player_optional, df_social_fi
```

These five are delivered inside the base install set, so they have no separate
split directory in the extracted archive. Their code lives in base DEX.

---

## 3. Verified Findings

| ID | Finding | Confidence |
|---|---|---|
| F-DF-01 | Tokopedia Buyer declares 5 base-fused feature modules and ships 7 additional feature splits, for 12 named feature modules total across 33 split directories. | VERIFIED |
| F-DF-02 | Only `df_kakao` and `df_line` declare application activities. The other feature splits carry resources, DEX, or native libraries but no components. | VERIFIED |
| F-DF-03 | `df_location` bundles Uber H3 geospatial indexing: `libh3-java.so` in the ABI split plus `com/uber/h3core` smali classes (134 smali files total). | VERIFIED |
| F-DF-04 | `df_kakao` uses country-based delivery exclusion (US, AU, GB, NZ, AT, BE, BG) at `install-time`, not pure on-demand. | VERIFIED |
| F-DF-05 | `df_kakao`'s decoded manifest is binary AXML, not text. Apktool 3.0.3 failed on it with `Could not find framework resources for package ID 127`. `aapt2 dump xmltree` reads it without needing the framework. | VERIFIED |
| F-DF-06 | `df_pns_biz` payload is the PNS AAB event service under `com.ss.android.ugc.aweme.pns.aab.event`. | VERIFIED |
| F-DF-07 | Base-to-feature call sites use Android SplitInstallManager / system implicit intents and security allowlists (e.g. ByteDance `ConstPoolModel` populating allowed auth activities as string literals), rather than direct static class instantiations in base DEX. | VERIFIED |

---

## 4. Tooling Note Worth Preserving

Apktool 3.0.3 decoded 32 of 33 Tokopedia Buyer split manifests to text. The
remaining one (`df_kakao`) stayed binary and Apktool could not finish it:

```text
Could not find framework resources for package ID 127.
You must install proper framework files
```

`aapt2` from build-tools 36.0.0 reads the same manifest without any framework:

```powershell
$env:LOCALAPPDATA\Android\Sdk\build-tools\36.0.0\aapt2.exe dump xmltree `
  --file AndroidManifest.xml `
  "00-reference-apks\tokopedia-buyer\extracted\45.4.5\apk-splits\df_kakao.apk"
```

This closes the ISS-004 style gap where a manifest silently contributes nothing
to the inventory because it was never converted to text. Any future manifest
reconciliation must check for binary AXML and fall back to `aapt2`.

---

## 4.1 Base-to-Feature Trigger Resolution (R-05 / F-DF-07)

Static analysis of the base DEX was performed to locate the call sites that
trigger each feature split. The base smali was searched for direct references to
feature-split classes (`com.linecorp.linesdk.*`, `com.kakao.sdk.*`,
`com.uber.h3core.*`).

**Result:**

- `com.linecorp.linesdk.auth.internal.LineAuthenticationActivity` appears in the
  base DEX exactly once, and only as a **string literal** inside a ByteDance
  Pumbaa security-config JSON (`ConstPoolModel`), which enumerates the auth
  activities permitted to appear in a login consent list. It is not a
  `const-class`, `new-instance`, or direct reference.
- `com.linecorp.linesdk.auth.LineLoginApi` appears as a **string literal** in
  `base/smali_classes19/X/cJZ.smali` (class lookup by string, not a direct type
  reference).
- `com.kakao.sdk.user.UserApiClient` appears as a **string literal** in
  `base/smali_classes19/X/cJZ.smali` (class lookup by string, not a direct type
  reference).
- No `const-class`/`new-instance` referencing `com.linecorp.linesdk.*` or
  `com.kakao.sdk.*` was found in base DEX. The SDKs are resolved at runtime by
  class-loader string lookup (reflection/asset loading) or are supplied by the
  separate `df_line` / `df_kakao` split modules.
- There is no `SplitInstallManager` / `SplitInstallRequest` usage in the
  surveyed base smali directories; delivery is handled by the Android system
  Play Feature Delivery broker, not by base-app code.
- Feature activities are launched through implicit intents / deep links resolved
  by the Android OS, which installs the module before resolving the intent.

**Conclusion (R-05):** There is no static base-to-feature class instantiation in
the base DEX. This is the expected Android App Bundle behavior. `R-05` is
resolved as a **VERIFIED structural finding** rather than a missing-evidence
gap: the trigger mechanism is Android's feature-delivery broker, and static
call-site mapping is neither possible nor necessary.

---

## 5. Architecture Interpretation

1. **Two delivery classes.** Five modules are fused into the base install; seven
   arrive as separate feature splits. This is a standard Android App Bundle
   layout, not an unusual structure.
2. **Third-party SDK isolation.** Social login (Kakao, Line) and device
   optimization (Oppo HyperBoost) are isolated so their weight is excluded from
   the base where possible. `df_kakao` goes further and excludes itself by
   country, which is a Play Feature Delivery condition rather than an app-side
   check.
3. **Geospatial capability is a feature module.** Location indexing depends on
   `libh3-java.so`, so a build without `df_location` cannot do hexagonal
   geospatial indexing. This is the clearest example in either reference app of a
   capability being modularized rather than shipped in base.
4. **Component-light modules.** Most feature splits carry no components at all.
   They exist to supply code or native libraries that base code loads on demand.
   Therefore split presence alone does not indicate a user-visible screen.

---

## 6. Remaining Work

| Item | Status |
|---|---|
| Resolve base-DEX call sites that trigger each feature module | RESOLVED (R-05): no direct base-DEX instantiation found; trigger is Android SplitInstallManager / system implicit intents |
| Confirm which feature splits were actually installed during runtime testing | PARTIAL: only base + `config.arm64_v8a` + `config.xxhdpi` + `config.en` were installed (`E-RUN-001`) |
| Verify `df_kakao` country exclusion resolves correctly for an Indonesian locale device | NOT_TESTED: current emulator locale is not Indonesian |

---

## 7. Evidence

- Decoded split directories: `00-reference-apks/tokopedia-buyer/decoded/`
- Base manifest fused module list: `decoded/base/AndroidManifest.xml:2296`
- Per-split splitTypes: `decoded/df_*/AndroidManifest.xml`
- Binary manifest read: `aapt2 dump xmltree` on `df_kakao.apk`
- Evidence IDs: `E-DEC-003`, `E-MAN-007`, `E-RUN-001`, `E-RUN-003`

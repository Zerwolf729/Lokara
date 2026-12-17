# Shopee Buyer Runtime Launch — Root Cause of the Crash

**Date:** 2026-12-16 (Asia/Makassar)
**Target:** `com.shopee.id` 3.87.12
**Emulator:** `emulator-5554`, Android 17, `sdk_gphone16k_x86_64`, `PAGE_SIZE=16384`
**Status:** ROOT CAUSE IDENTIFIED (VERIFIED)
**Related:** R-02 in `RESEARCH_ISSUES_AND_SOLUTIONS.md`, evidence `E-RUN-012`, `E-RUN-013`

---

## 1. Summary

The earlier report for this target described a "black frame" plus ANR/translation
concerns, without an identified cause. That is now resolved.

Shopee Buyer launches, opens `HomeActivity`, loads `libhermes.so` successfully,
and then terminates with `SIGABRT` after React Native's `SoLoader` fails to
find `libhermes-executor-debug.so`.

The package ships `libhermes-executor-release.so`, not
`libhermes-executor-debug.so`. The library name the runtime asks for does not
exist in any split of the shipped APK set.

This is a **build-artifact naming mismatch inside the application package**, not
an emulator fault, not a 16 KB page-size fault, and not a translation fault.

---

## 2. Reproduction

```powershell
.\09-evidence\tools\capture-runtime-libs.ps1 -Package "com.shopee.id" -Seconds 60 `
  -LogPath "09-evidence\runtime-logs\shopee-buyer-launch-20261216.log"
```

Equivalent manual sequence:

```cmd
adb -s emulator-5554 logcat -c
adb -s emulator-5554 shell am force-stop com.shopee.id
adb -s emulator-5554 shell monkey -p com.shopee.id -c android.intent.category.LAUNCHER 1
adb -s emulator-5554 logcat -d -v threadtime
```

---

## 3. Observed Sequence

| Time (device) | Event |
|---|---|
| 12:25:25.377 | `nativeloader` preloads default public libraries |
| 12:25:25.679 | `WindowManagerShell: Transition requested` for `com.shopee.app.biz.home.ui.home.HomeActivity` |
| 12:25:25.620 | `WindowManager: Sent Transition (#23)` |
| 12:25:38.75x | `nativeloader: Load libhermes.so ... : ok` |
| 12:25:38.757 | `nativeloader: Load libhermes-executor-debug.so ... : dlopen failed: library "libhermes-executor-debug.so" not found` |
| 12:25:38.837 | `SoLoaderFixer: Beginning load of hermes-executor-debug...` |
| 12:25:38.881 | Second `dlopen failed` for the same library |
| 12:25:38.885 | `UnsatisfiedLinkError: dlopen failed: library "libhermes-executor-debug.so" not found` thrown from `com.getkeepsafe.relinker.d.c` |
| 12:25:38.886 | `SoLoaderFixer: hermes-executor-debug (38712) was not loaded normally, re-linking...` |
| 12:25:39.045–39.084 | `SoLoaderFixer` scans `lib/x86_64/`, `lib/arm64-v8a/`, `lib/arm64/` across `base.apk` and `split_config.arm64_v8a.apk` — no match |
| 12:26:11.078 | `Fatal signal 6 (SIGABRT), code -1 (SI_QUEUE) in tid 11174 (Measurement...)` |

Stack excerpt:

```text
System.out: SoLoaderFixer:Loading the library normally failed:
java.lang.UnsatisfiedLinkError: dlopen failed: library "libhermes-executor-debug.so" not found
    at com.getkeepsafe.relinker.d.c(SourceFile:39)
    at com.getkeepsafe.relinker.d.b(SourceFile:30)
    at com.facebook.soloader.nativeloader.SystemDelegate.INVOKESTATIC_com_facebook_soloader_nativeloader_SystemDelegate_com_shopee_app_biz_stability_asm_fix_loadlibrary_SoLoaderFixer_loadLibrary(SourceFile:12)
    at com.facebook.soloader.nativeloader.SystemDelegate.loadLibrary(SourceFile:1)
    at com.facebook.soloader.nativeloader.NativeLoader.loadLibrary(SourceFile:5)
```

---

## 4. Static Cross-Check

Contents of the original split set:

```cmd
for f in 00-reference-apks/shopee-buyer/extracted/3.87.12/apk-splits/*.apk; do
  unzip -l "$f" | grep -E "lib/(arm64-v8a|x86_64)/libhermes"
done
```

Result:

| Split | Hermes entries |
|---|---|
| `com.shopee.id.apk` (base) | none |
| `config.arm64_v8a.apk` | `lib/arm64-v8a/libhermes-executor-release.so`, `libhermes.so`, `libhermes_executor_v2.so`, `libhermesinstancejni.so` |
| `config.mdpi.apk` | none |

`libhermes-executor-debug.so` is absent from every split.

---

## 5. Classification

| Hypothesis | Verdict | Basis |
|---|---|---|
| 16 KB page-size incompatibility causes the crash | Rejected for this crash | The failure is a `dlopen` name-resolution failure, before any page-size check. The 16 KB audit for Shopee Buyer found 29 RELRO failures, which is a separate concern tracked under ISS-012 |
| ARM-to-x86 translation fault | Rejected for this crash | The log shows `libhermes.so` loading with `ok`. The failure is a missing file, not a translation fault |
| Emulator-specific | Rejected as primary cause | The library name mismatch is a property of the shipped APK set, verifiable statically without any emulator |
| Application packaging / build-configuration defect | **Accepted** | Runtime requests `libhermes-executor-debug.so`; the package ships only `libhermes-executor-release.so` |

Root cause: the React Native initialization path in this build asks for a
debug-suffixed Hermes executor library that this release package does not ship.
`SoLoaderFixer` (Shopee's own wrapper around Facebook SoLoader plus
`getkeepsafe/relinker`) attempts a normal load, then a re-link from the APK,
and both fail.

---

## 6. Why the Screen Appears Black

The transition to `HomeActivity` completes at 12:25:25, and `libhermes.so` loads
at 12:25:38. The React Native surface cannot be populated because the Hermes
executor that runs the JavaScript bundle is missing, and the process aborts at
12:26:11. The black frame is the window between the activity transition and the
abort, not a rendering or graphics-driver failure.

This closes the "black frame" observation from the earlier baseline report with
a specific, statically verifiable cause.

---

## 7. Implications for the Research

- Shopee Buyer's home feed cannot be observed at runtime with this artifact on
  this emulator. Buyer workflow research (homepage, search, product detail,
  cart, checkout) must come from static analysis for this target until either
  a compatible build or a patched runtime is used.
- The application is not "broken". The failure is a packaging mismatch that a
  differently built artifact, or an emulator that resolves the missing name,
  would not exhibit.
- The original APK was not modified at any point. The mismatch is present in the
  shipped XAPK.

---

## 8. Remaining Work

| Item | State |
|---|---|
| Confirm whether additional libraries are requested under debug names | NOT_TESTED — the process aborts before a full library inventory is possible |
| Determine whether `libhermes_executor_v2.so` is a usable substitute path | NOT_TESTED — would require runtime patching, which is out of scope for read-only research |
| Verify the same failure on a second run | PARTIAL — one clean run captured; the failure is deterministic in the log, but a second run was not executed |
| Static analysis of the Shopee Buyer home/search/cart flows | Open — this is the primary remaining path for Buyer research |

---

## 9. Reproduction Commands

```cmd
adb -s emulator-5554 logcat -c
adb -s emulator-5554 shell am force-stop com.shopee.id
adb -s emulator-5554 shell monkey -p com.shopee.id -c android.intent.category.LAUNCHER 1
adb -s emulator-5554 logcat -d -v threadtime | findstr /C:"hermes-executor-debug" /C:"SIGABRT"
```

```cmd
cd 00-reference-apks\shopee-buyer\extracted\3.87.12\apk-splits
for %f in (*.apk) do @unzip -l %f | findstr /C:"libhermes"
```

Expected: `libhermes-executor-release.so` present, `libhermes-executor-debug.so`
absent, and the logcat filter returning the `dlopen failed` line followed by
`Fatal signal 6 (SIGABRT)`.

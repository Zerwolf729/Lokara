# Runtime Observation — Tokopedia Buyer 45.4.5 on Android 17 Emulator

**Date:** 2026-12-16 (Asia/Makassar)
**Target:** `com.tokopedia.tkpd` version 45.4.5 (versionCode 320450405)
**Environment:** Android Emulator `emulator-5554`, Android 17, `sdk_gphone16k_x86_64`, ABI list `x86_64,arm64-v8a` with `libndk_translation.so`
**Status:** OBSERVED — app launches and renders UI

---

## 1. Installation

```bash
adb install-multiple -g \
  00-reference-apks/tokopedia-buyer/extracted/45.4.5/apk-splits/com.tokopedia.tkpd.apk \
  00-reference-apks/tokopedia-buyer/extracted/45.4.5/apk-splits/config.arm64_v8a.apk \
  00-reference-apks/tokopedia-buyer/extracted/45.4.5/apk-splits/config.xxhdpi.apk \
  00-reference-apks/tokopedia-buyer/extracted/45.4.5/apk-splits/config.en.apk
```

Result: `Success`

### Required split set

The base manifest declares `android:requiredSplitTypes="base__abi,base__density"`. Installing base + ABI alone failed with:

```
adb: failed to finalize session
Failure [INSTALL_FAILED_MISSING_SPLIT: Missing split for com.tokopedia.tkpd]
```

Adding `config.xxhdpi.apk` satisfied the density requirement. `config.en.apk` supplied the default language resources.

**Observed fact:** the base APK alone is not installable. At minimum, ABI and density splits are mandatory.

---

## 2. Package verification

```
package:com.tokopedia.tkpd
Launcher: com.tokopedia.tkpd/com.ss.android.ugc.aweme.splash.SplashActivity
```

The launcher activity namespace `com.ss.android.ugc.aweme.*` is the ByteDance/TikTok app framework namespace, observed in a package whose manifest declares `package="com.tokopedia.tkpd"`. This is an observed structural fact, not an interpretation of ownership.

---

## 3. Launch

```bash
adb shell am start -n com.tokopedia.tkpd/com.ss.android.ugc.aweme.splash.SplashActivity
```

Result: process started, PID 14868.

```
topResumedActivity=ActivityRecord{260846318 u0 com.tokopedia.tkpd/com.ss.android.ugc.aweme.splash.SplashActivity t8}
```

### AppCompatDelegate night-mode exception

`logcat` shows an `IllegalStateException` from `AppCompatDelegateImpl$AppCompatWindowCallback.getWrapped` (UI thread). The application remained running and rendered UI after the exception; it is not a fatal crash for the process.

---

## 4. Native library loading

`libndk_translation.so` is present and `ro.product.cpu.abilist` is `x86_64,arm64-v8a`. Arm64 libraries load successfully under the translation bridge:

```
D nativeloader: Load .../lib/arm64/libttmverify.so ... ok
D nativeloader: Load .../lib/arm64/liblynx.so ... ok
D nativeloader: Load .../lib/arm64/liblynxtrace.so ... ok
D nativeloader: Load .../lib/arm64/libsysoptimizer.so ... ok
D nativeloader: Load .../lib/arm64/libres_memory.so ... ok
D nativeloader: Load .../lib/arm64/libicu.so ... ok
D nativeloader: Load .../lib/arm64/libwasm.so ... ok
```

**Observed fact:** arm64-only native libraries execute on this x86_64 emulator through NDK translation. This resolves the ABI-mismatch blocker for runtime work on this emulator image.

---

## 5. Observed UI

Screenshot: `09-evidence/screenshots/tokopedia/runtime-launch-2026-12-16.png`

Launcher surfaces four bottom navigation entries, read from rendered labels:

1. Home
2. Feed
3. Transaction
4. Account

Content areas were in skeleton-placeholder state at capture time.

**Observed fact:** the bottom navigation bar carries four destinations with those labels.

**Unknown:** whether additional destinations exist that are not rendered on the bottom bar, and which activity each tab resolves to.

---

## 6. Network

Emulator connectivity is validated on Wi-Fi (`10.0.2.16/24`, DNS `10.0.2.3`, `VALIDATED` capability set) and on emulated cellular (`eth0`, `10.0.2.15/24`).

No HTTP host strings appeared in the captured logcat window. Log level and app logging configuration may exclude them; absence in this window is not evidence of absence.

---

## 7. Process termination — arm64 translation failure, not an application defect

Two launch attempts produced the same termination pattern. Both ends are recorded because the second attempt captured a complete backtrace; the first attempt's `DEBUG` buffer had rotated.

### Attempt 1 (PID 14868)

```
12-16 06:12:43.989  9956 15408 E ActivityManager: ANR in com.tokopedia.tkpd
12-16 06:12:47.509 14868 15136 F libc    : Fatal signal 6 (SIGABRT), code -1 (SI_QUEUE) in tid 15136 (Lynx_JS), pid 14868 (.tokopedia.tkpd)
```

### Attempt 2 (PID 16089, clean buffer, log: `09-evidence/runtime-logs/tokopedia-launch2-later-2026-12-16.log`)

```
12-16 06:26:58.229 16089 16302 F libc : Fatal signal 6 (SIGABRT), code -1 (SI_QUEUE) in tid 16302 (VMSDK_JS_THREAD), pid 16089 (.tokopedia.tkpd)
12-16 06:27:01.437 16457 16457 F DEBUG : Abort message: 'frameworks/libs/binary_translation/cpu_emulation/backend/common/reg_alloc.cc:113: CHECK failed: 3452 <= 3404'
```

Backtrace frames:

```
#04  libndk_translation.so  berberis::HardRegAllocation::TryAssign(berberis::VRegLifetime*)+440
#05  libndk_translation.so  berberis::VRegLifetimeAllocator::AllocateLifetime(...)+100
#06  libndk_translation.so  berberis::AllocRegs(berberis::MachineIR*)+149
#07  libndk_translation.so  berberis::x86_64::GenCode(...)+412
#08  libndk_translation.so  berberis::HeavyOptimizeRegion(unsigned long, ...)+3008
#09  libndk_translation.so  berberis::HeavyOptimizeRegion(unsigned long)+379
#10  libndk_translation.so  berberis_HandleLiteCounterThresholdReached+386
```

Emulator translation properties at capture time:

```
[ro.berberis.flags]: [accurate-sigsegv]
[ro.berberis.version]: [16.0.0]
[ro.dalvik.vm.native.bridge]: [libndk_translation.so]
[ro.enable.native.bridge.exec]: [1]
```

### Root cause

The abort happens inside Google's NDK translation layer (`libndk_translation.so`, Berberis), in its register allocator, while translating an arm64 JIT-generated region into x86_64. The failing component is the emulator's binary translator, not the application's Java/Kotlin code.

Both crashes occur on a JavaScript runtime thread: `Lynx_JS` (attempt 1) and `VMSDK_JS_THREAD` (attempt 2). Both names refer to ByteDance's Lynx JS engine. The JS engine generates hot code through the arm64 JIT, the translator then re-compiles that code, and the register allocator fails its capacity check.

**Observed fact:** the application launches, renders UI, and loads arm64 native libraries successfully, then terminates after the Lynx JS engine begins JIT compilation.

**Inference (not observation):** this is an emulator translation limitation, not evidence that the app cannot run. Running the same split set on a physical arm64 device or on an emulator image with a different translation backend would test this.

**Unknown:** whether `HeavyOptimizeRegion` can be disabled through an emulator flag to keep the app alive longer, and whether a steady-state workflow can be captured before the threshold is reached.

### Practical consequence

Runtime analysis on this emulator image is limited to the window before Lynx JS JIT compilation crosses the translation threshold. Static analysis and bounded early-launch observation remain usable; sustained workflow capture needs either:

1. A physical arm64 Android device, or
2. An emulator image with a different or more permissive translation backend, or
3. A translation configuration that avoids the failing optimizer path.

---

## 8. Limitations

- Only the `config.en` language split was installed. Other language splits were not exercised.
- Dynamic-feature splits (`df_*`) were not installed. Features delivered through those modules were not exercised.
- No account was signed in.
- Content feeds had not loaded at screenshot time.
- Screenshot observation does not establish which remote endpoints were contacted.
- The process does not survive past Lynx JS JIT compilation on this emulator image (section 7). Sustained workflow capture is blocked by that translation failure.

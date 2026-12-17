$ledgerPath = "09-evidence/evidence-ledger.md"
$ledger = Get-Content -LiteralPath $ledgerPath -Raw
$rows = @(
"| E-RUN-001 | Tokopedia Buyer | buyer | 45.4.5 | 8e00b4d66a8b50c5 | Runtime | ADB | 1.0.41 / 37.0.1 | install-multiple + am start | 2026-12-16 | emulator-5554 (Android 17, sdk_gphone16k_x86_64) | Install Success with base+config.arm64_v8a+config.xxhdpi+config.en; launcher com.ss.android.ugc.aweme.splash.SplashActivity; PID 14868 | App installs and launches from split set | VERIFIED | Only en language split installed; df_* modules not installed | 06-native-runtime-analysis/tokopedia-buyer-runtime-launch-2026-12-16.md |",
"| E-RUN-002 | Tokopedia Buyer | buyer | 45.4.5 | 8e00b4d66a8b50c5 | Runtime | ADB | 1.0.41 / 37.0.1 | Required split enforcement | 2026-12-16 | emulator-5554 | base+config.arm64_v8a alone -> INSTALL_FAILED_MISSING_SPLIT; adding config.xxhdpi -> Success | base__density split is mandatory; base manifest declares requiredSplitTypes=`base__abi,base__density` | VERIFIED | Only tested with xxhdpi; other densities not tested | 06-native-runtime-analysis/tokopedia-buyer-runtime-launch-2026-12-16.md |",
"| E-RUN-003 | Tokopedia Buyer | buyer | 45.4.5 | 8e00b4d66a8b50c5 | Runtime | ADB logcat | 1.0.41 | nativeloader observation | 2026-12-16 | emulator-5554 | libttmverify.so, liblynx.so, liblynxtrace.so, libsysoptimizer.so, libres_memory.so, libicu.so, libwasm.so all loaded from lib/arm64 successfully | arm64 native libraries execute under NDK translation on x86_64 emulator | VERIFIED | Translation coverage is library-specific; untested libraries may fail | 06-native-runtime-analysis/tokopedia-buyer-runtime-launch-2026-12-16.md |",
"| E-RUN-004 | Tokopedia Buyer | buyer | 45.4.5 | 8e00b4d66a8b50c5 | Runtime | ADB screencap | 1.0.41 | UI capture | 2026-12-16 | 09-evidence/screenshots/tokopedia/runtime-launch-2026-12-16.png | 1080x2400 render; four bottom navigation labels observed: Home, Feed, Transaction, Account; content in skeleton state | Bottom navigation carries four destinations with those labels | OBSERVED | Labels read from render; not cross-checked against manifest activity declarations; content not loaded | 06-native-runtime-analysis/tokopedia-buyer-runtime-launch-2026-12-16.md |",
"| E-RUN-005 | Tokopedia Buyer | buyer | 45.4.5 | 8e00b4d66a8b50c5 | Runtime | ADB logcat | 1.0.41 | Exception observation | 2026-12-16 | emulator-5554 | IllegalStateException in AppCompatDelegateImpl`$AppCompatWindowCallback.getWrapped on UI thread; process survived | Night-mode AppCompat inconsistency present but non-fatal | OBSERVED | Stack trace not fully captured; root cause unknown | 06-native-runtime-analysis/tokopedia-buyer-runtime-launch-2026-12-16.md |"
)
$added = 0
foreach ($r in $rows) {
    $id = ($r -split '\|')[1].Trim()
    if ($ledger -notmatch [regex]::Escape($id)) {
        Add-Content -LiteralPath $ledgerPath -Value $r
        $added++
    }
}
Write-Host "Added $added runtime evidence rows"

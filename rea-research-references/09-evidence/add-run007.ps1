$ledgerPath = "09-evidence/evidence-ledger.md"
$ledger = Get-Content -LiteralPath $ledgerPath -Raw
$row = "| E-RUN-007 | Tokopedia Buyer | buyer | 45.4.5 | 8e00b4d66a8b50c5 | Runtime | ADB logcat (DEBUG) | 1.0.41 | Process termination analysis | 2026-12-16 | emulator-5554, PIDs 14868/16089 | `SIGABRT` in `libndk_translation.so` (Berberis) at `reg_alloc.cc:113` (CHECK failed: 3452 <= 3404), thread `VMSDK_JS_THREAD`; emulator native bridge is libndk_translation, berberis 16.0.0 | Terminally on a JavaScript engine thread during ARM->x86 JIT translation; emulator limitation, not application defect | VERIFIED | Attempt 1 buffer rotated, no backtrace | 06-native-runtime-analysis/tokopedia-buyer-runtime-launch-2026-12-16.md |"
if ($ledger -notmatch "E-RUN-007") {
    Add-Content -LiteralPath $ledgerPath -Value $row
    Write-Host "Added E-RUN-007"
} else {
    Write-Host "E-RUN-007 already present"
}

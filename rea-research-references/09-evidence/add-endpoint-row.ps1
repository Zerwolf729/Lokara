$ledgerPath = "09-evidence/evidence-ledger.md"
$ledger = Get-Content -LiteralPath $ledgerPath -Raw
$rows = @(
"| E-RUN-006 | Tokopedia Buyer | buyer | 45.4.5 | 8e00b4d66a8b50c5 | Runtime | ADB logcat (PID filter) | 1.0.41 | Live endpoint observation | 2026-12-16 | emulator-5554, PID 14868 | ``https://lf16-gecko-source.tiktokcdn.com/obj/byte-gurd-source-sg/tiktok/fe/live/tiktok_ecom_hybrid_mall/global_runtime/runtime/template.sea.js`` requested by Forest_GeckoXAdapter on launch | First live-observed endpoint for this target; absent from DEX static string inventory | OBSERVED | Single launch window; URL only, no request/response body; host identity is CDN infrastructure, not an app API | 06-native-runtime-analysis/tokopedia-buyer-runtime-endpoint-observation.md |"
)
$added = 0
foreach ($r in $rows) {
    $id = ($r -split '\|')[1].Trim()
    if ($ledger -notmatch [regex]::Escape($id)) {
        Add-Content -LiteralPath $ledgerPath -Value $r
        $added++
    }
}
Write-Host "Added $added endpoint evidence rows"

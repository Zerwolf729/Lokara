$ledgerPath = "09-evidence/evidence-ledger.md"
$ledger = Get-Content -LiteralPath $ledgerPath -Raw
if ($ledger -notmatch "E-TOOL-001") {
    $row = "| E-TOOL-001 | All four | buyer+seller | all | n/a | Static | PowerShell toolcheck | Node v26.15.0 / Java 25 / ADB 37 / Apktool 3.0.3 | Toolchain verification | 2026-12-16 | toolcheck.ps1 | Java Temurin 25.0.5.1 verified, Node 26.15.0 verified, ADB 37.0.1 verified, Apktool 3.0.3 verified; JADX and Ghidra not on PATH (require manual path) | VERIFIED | JADX and Ghidra missing from PATH | RESEARCH_ISSUES_AND_SOLUTIONS.md |"
    Add-Content -LiteralPath $ledgerPath -Value $row
    Write-Host "Appended E-TOOL-001"
} else {
    Write-Host "E-TOOL-001 already present"
}

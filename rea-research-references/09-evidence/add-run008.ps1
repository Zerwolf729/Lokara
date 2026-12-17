$ledgerPath = "09-evidence/evidence-ledger.md"
$ledger = Get-Content -LiteralPath $ledgerPath -Raw
$row = "| E-RUN-008 | Shopee Seller | seller | 3.62.74 | 69b56541bc04478f | Runtime | Android System UI / ADB | 1.0.41 | 16 KB page-size compatibility check | 2026-12-16 | emulator-5554 (16 KB page size) | System dialog: app isn't 16 KB compatible, RELRO alignment check failed for 11 arm64-v8a libraries (libtoolChecker.so RELRO not aligned; 10 others unknown error) | Shopee Seller runs in page size compatible mode; process restarted into SellerSignUpLoginActivity_ | VERIFIED | Dialog content read from screenshot; full library list truncated in render | 06-native-runtime-analysis/shopee-seller-16kb-page-size-2026-12-16.md |"
if ($ledger -notmatch "E-RUN-008") {
    Add-Content -LiteralPath $ledgerPath -Value $row
    Write-Host "Added E-RUN-008"
} else {
    Write-Host "E-RUN-008 already present"
}

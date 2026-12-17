# Keyword class searches per APK. Writes 09-evidence/raw/<ref-id>/class-search.json (combined map).
$ErrorActionPreference = 'Continue'
$env:JAVA_HOME = 'C:\Program Files\Java\jdk-26.0.1'
$env:PATH = "C:\Program Files\Java\jdk-26.0.1\bin;$env:PATH"
$env:REA_JADX_OPERATION_TIMEOUT_MS = '1800000'
$env:REA_JADX_HEAP_MIB = '6144'

$root = 'C:\CODES\Campus-Project\TAB\lokara\reverse-engineering-anything'
$jobs = @(
  @{ Dir = 'shopee-buyer';     Ver = '3.87.12'; Apk = 'com.shopee.id.apk' },
  @{ Dir = 'shopee-seller';    Ver = '3.62.74'; Apk = 'com.shopee.shopeeseller.apk' },
  @{ Dir = 'tokopedia-buyer';  Ver = '45.4.5';  Apk = 'com.tokopedia.tkpd.apk' },
  @{ Dir = 'tokopedia-seller'; Ver = '11.3.1';  Apk = 'com.tiktokshop.seller.apk' }
)
$keywords = @('cart','checkout','order','payment','shipping','address','wishlist','review','voucher','promo','flashsale','seller','inventory','stock','variant','refund','notification','wallet','search','category','product')

foreach ($j in $jobs) {
  $apk = Join-Path $root ("00-reference-apks\" + $j.Dir + "\extracted\" + $j.Ver + "\apk-splits\" + $j.Apk)
  $outDir = Join-Path $root ("09-evidence\raw\" + $j.Dir)
  $dst = Join-Path $outDir 'class-search.json'
  if ((Test-Path -LiteralPath $dst) -and ((Get-Item -LiteralPath $dst).Length -gt 2000)) {
    Write-Output ("SKIP {0}" -f $j.Dir); continue
  }
  $map = [ordered]@{}
  foreach ($kw in $keywords) {
    $tmp = Join-Path $outDir ("kw-" + $kw + ".json")
    & rea search-android-classes $apk $kw --limit 400 --format json | Out-File -LiteralPath $tmp -Encoding utf8
    $raw = Get-Content -LiteralPath $tmp -Raw
    if ($raw -match '"code"') { Write-Output ("  ERR {0}/{1}" -f $j.Dir,$kw); continue }
    $obj = $raw | ConvertFrom-Json
    $matches = @()
    if ($obj.normalized_result -and $obj.normalized_result.matches) { $matches = $obj.normalized_result.matches }
    elseif ($obj.matches) { $matches = $obj.matches }
    $map[$kw] = @{ count = $matches.Count; matches = $matches }
    Remove-Item -LiteralPath $tmp -Force
  }
  $json = $map | ConvertTo-Json -Depth 6
  Set-Content -LiteralPath $dst -Value $json -Encoding utf8
  Write-Output ("OK {0} -> {1}" -f $j.Dir, $dst)
}

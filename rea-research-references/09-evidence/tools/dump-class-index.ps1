# Dump full class-name inventory per APK via REA CLI search-android-classes.
# Output: 09-evidence/raw/<ref-id>/class-index.txt (one class name per line)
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

foreach ($j in $jobs) {
  $apk = Join-Path $root ("00-reference-apks\" + $j.Dir + "\extracted\" + $j.Ver + "\apk-splits\" + $j.Apk)
  $outDir = Join-Path $root ("09-evidence\raw\" + $j.Dir)
  $dst = Join-Path $outDir 'class-index.txt'
  if ((Test-Path -LiteralPath $dst) -and ((Get-Item -LiteralPath $dst).Length -gt 100000)) {
    Write-Output ("SKIP {0}" -f $j.Dir); continue
  }
  $sw = [System.Diagnostics.Stopwatch]::StartNew()
  $tmp = "$dst.tmp"
  & rea search-android-classes $apk "" --limit 1000000 --format jsonl | Out-File -LiteralPath $tmp -Encoding utf8
  $sw.Stop()
  if (-not (Test-Path -LiteralPath $tmp)) { Write-Output ("FAIL {0} no output" -f $j.Dir); continue }
  $first = (Get-Content -LiteralPath $tmp -TotalCount 1)
  if ($first -match '"code"') { Write-Output ("FAIL {0} :: {1}" -f $j.Dir, $first.Substring(0,[Math]::Min(200,$first.Length))); Remove-Item $tmp; continue }
  Move-Item -LiteralPath $tmp -Destination $dst -Force
  $n = (Get-Content -LiteralPath $dst | Measure-Object -Line).Lines
  Write-Output ("OK {0} {1} lines {2}s" -f $j.Dir, $n, [int]$sw.Elapsed.TotalSeconds)
}

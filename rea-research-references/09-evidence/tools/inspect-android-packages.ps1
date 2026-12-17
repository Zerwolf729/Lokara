# Inspect extracted base APKs with REA CLI (JADX backend) into 09-evidence/raw/<ref-id>/.
# Uses JAVA_HOME override because the machine JAVA_HOME points to a missing path.
$ErrorActionPreference = 'Continue'

$env:JAVA_HOME = 'C:\Program Files\Java\jdk-26.0.1'
$env:PATH = "C:\Program Files\Java\jdk-26.0.1\bin;$env:PATH"
$env:REA_JADX_OPERATION_TIMEOUT_MS = '600000'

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
  $dst = Join-Path $outDir 'android-package.json'
  if (-not (Test-Path -LiteralPath $apk)) {
    Write-Output ("MISSING_APK {0}" -f $j.Dir)
    continue
  }
  if ((Test-Path -LiteralPath $dst) -and ((Get-Item -LiteralPath $dst).Length -gt 5000)) {
    Write-Output ("SKIP {0} ({1} bytes exist)" -f $j.Dir, (Get-Item -LiteralPath $dst).Length)
    continue
  }
  New-Item -ItemType Directory -Force -Path $outDir | Out-Null
  $sw = [System.Diagnostics.Stopwatch]::StartNew()
  & rea inspect-android-package $apk --detail complete --format json | Out-File -LiteralPath $dst -Encoding utf8
  $rc = $LASTEXITCODE
  $sw.Stop()
  $len = (Get-Item -LiteralPath $dst).Length
  $head = (Get-Content -LiteralPath $dst -Raw).Substring(0, [Math]::Min(200, $len))
  if ($head -match '"code"') {
    Write-Output ("FAIL {0} rc={1} {2}s :: {3}" -f $j.Dir, $rc, $sw.Elapsed.TotalSeconds, $head)
  } else {
    Write-Output ("OK {0} rc={1} {2}s {3} bytes" -f $j.Dir, $rc, [int]$sw.Elapsed.TotalSeconds, $len)
  }
}

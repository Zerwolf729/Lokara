# Decode APK resources with REA/apktool into 09-evidence/raw/<ref-id>/android-resources.json
$ErrorActionPreference = 'Continue'
$env:JAVA_HOME = 'C:\Program Files\Java\jdk-26.0.1'
$env:PATH = "C:\Program Files\Java\jdk-26.0.1\bin;$env:PATH"

$root = 'C:\CODES\Campus-Project\TAB\lokara\reverse-engineering-anything'
$jobs = @(
  @{ Dir = 'shopee-buyer';     Ver = '3.87.12'; Apk = 'com.shopee.id.apk' },
  @{ Dir = 'shopee-seller';    Ver = '3.62.74'; Apk = 'com.shopee.shopeeseller.apk' },
  @{ Dir = 'tokopedia-buyer';  Ver = '45.4.5';  Apk = 'com.tokopedia.tkpd.apk' },
  @{ Dir = 'tokopedia-seller'; Ver = '11.3.1';  Apk = 'com.tiktokshop.seller.apk' }
)
foreach ($j in $jobs) {
  $apk = Join-Path $root ("00-reference-apks\" + $j.Dir + "\extracted\" + $j.Ver + "\apk-splits\" + $j.Apk)
  $dst = Join-Path $root ("09-evidence\raw\" + $j.Dir + "\android-resources.json")
  if ((Test-Path -LiteralPath $dst) -and ((Get-Item -LiteralPath $dst).Length -gt 1000)) {
    Write-Output ("SKIP {0}" -f $j.Dir); continue
  }
  $sw = [System.Diagnostics.Stopwatch]::StartNew()
  & rea decode-android-resources $apk --no-strings --decode-timeout-ms 900000 --format json | Out-File -LiteralPath $dst -Encoding utf8
  $sw.Stop()
  $len = (Get-Item -LiteralPath $dst).Length
  $head = (Get-Content -LiteralPath $dst -Raw).Substring(0, [Math]::Min(160, $len))
  if ($head -match '"code"') { Write-Output ("FAIL {0} :: {1}" -f $j.Dir, $head) }
  else { Write-Output ("OK {0} {1} bytes {2}s" -f $j.Dir, $len, [int]$sw.Elapsed.TotalSeconds) }
}

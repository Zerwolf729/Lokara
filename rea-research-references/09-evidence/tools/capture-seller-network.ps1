param(
  [string]$Package = "com.shopee.shopeeseller",
  [int]$Seconds = 45,
  [string]$RawLog = "09-evidence/runtime-logs/seller-network-20261216.log",
  [string]$Shot = "09-evidence/screenshots/seller-network-20261216.png"
)

$ErrorActionPreference = "Continue"
$device = "emulator-5554"

adb -s $device shell am force-stop $Package
adb -s $device shell am force-stop "com.shopee.id"
adb -s $device shell am force-stop "com.tokopedia.tkpd"
adb -s $device logcat -c
Start-Sleep -Seconds 2

adb -s $device shell monkey -p $Package -c android.intent.category.LAUNCHER 1 | Out-Null
Start-Sleep -Seconds $Seconds

adb -s $device logcat -d -v threadtime | Set-Content -Path $RawLog -Encoding utf8

$top = (adb -s $device shell dumpsys activity activities | Select-String -Pattern "topResumedActivity") -join "`n"
$proc = (adb -s $device shell pidof $Package) -join ""

$shotFull = Join-Path (Get-Location) $Shot
& cmd /c "adb -s $device exec-out screencap -p > `"$shotFull`"" | Out-Null

"pid = $proc"
"top = $top"
"log = $RawLog"
"shot = $Shot ($((Get-Item $shotFull).Length) bytes)"

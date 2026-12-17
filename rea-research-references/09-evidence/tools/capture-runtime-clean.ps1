param(
  [string]$Package = "com.tokopedia.tkpd",
  [string]$OtherPackage = "com.shopee.id",
  [int]$Seconds = 40,
  [string]$RawLogPath = "09-evidence/runtime-logs/tokopedia-buyer-raw-20261216.log",
  [string]$ShotPath = "09-evidence/screenshots/tokopedia-buyer-main-20261216.png"
)

$ErrorActionPreference = "Continue"
$device = "emulator-5554"

# Isolate: force-stop both target apps so neither lingers in the foreground.
adb -s $device shell am force-stop $Package
adb -s $device shell am force-stop $OtherPackage
adb -s $device logcat -c
Start-Sleep -Seconds 2

adb -s $device shell monkey -p $Package -c android.intent.category.LAUNCHER 1 | Out-Null
Start-Sleep -Seconds $Seconds

# Raw, unfiltered logcat dump so SIGABRT / Fatal / translation lines are preserved.
adb -s $device logcat -d -v threadtime | Set-Content -Path $RawLogPath -Encoding utf8

$procPid = (adb -s $device shell pidof $Package) -join ""
$top = (adb -s $device shell dumpsys activity activities | Select-String -Pattern "topResumedActivity") -join "`n"

# screencap must go through the raw stream: adb emits PNG bytes on stdout, and a
# PowerShell pipeline would re-decode them as text. Redirect at the process level.
$shotFull = Join-Path (Get-Location) $ShotPath
& cmd /c "adb -s $device exec-out screencap -p > `"$shotFull`"" | Out-Null

"pid_of_$Package = $procPid"
"top: $top"
"shot: $ShotPath (bytes: $((Get-Item $shotFull).Length))"

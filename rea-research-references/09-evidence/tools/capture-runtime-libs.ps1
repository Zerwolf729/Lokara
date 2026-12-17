param(
  [string]$Package = "com.shopee.shopeeseller",
  [int]$Seconds = 45,
  [string]$LogPath = "09-evidence/runtime-logs/seller-lib-load-20261216.log"
)

$ErrorActionPreference = "Stop"
$device = "emulator-5554"

adb -s $device logcat -c
adb -s $device shell am force-stop $Package
Start-Sleep -Seconds 2
adb -s $device shell monkey -p $Package -c android.intent.category.LAUNCHER 1 | Out-Null
Start-Sleep -Seconds $Seconds
adb -s $device logcat -d -v threadtime |
  Select-String -Pattern "nativeloader|dlopen|dlclose|FATAL|DEBUG|for ABI|UnsatisfiedLinkError|linker" |
  Out-File -FilePath $LogPath -Encoding utf8

"Wrote $LogPath"

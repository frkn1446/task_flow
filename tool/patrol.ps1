# Runs a Patrol test on a clean app state: wipes the app data on the device
# first (DNT-20), so leftovers of earlier runs never leak into a run.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tool/patrol.ps1 -Test integration_test/x.dart [-Device emulator-5554]
param(
  [Parameter(Mandatory = $true)][string]$Test,
  [string]$Device = 'emulator-5554'
)
$ErrorActionPreference = 'Continue'
$package = 'com.furkan.task_flow'
$installed = & adb -s $Device shell pm list packages $package
if ($installed -match $package) {
  & adb -s $Device shell pm clear $package | Out-Host
} else {
  Write-Host "$package is not installed on $Device; nothing to clear."
}
New-Item -ItemType Directory -Force logs | Out-Null
$log = "logs/patrol-$(Get-Date -Format yyyyMMdd-HHmmss).log"
& patrol test -d $Device -t $Test *> $log
$code = $LASTEXITCODE
Select-String -Path $log -Pattern 'FAIL|Exception|All tests passed|Test summary' | Select-Object -Last 15 | ForEach-Object { $_.Line }
exit $code

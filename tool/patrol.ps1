# The only way Patrol is run, one test file at a time (DNT-32).
# Runs a Patrol test on a clean app state: wipes the app data on the device
# first (DNT-20), so leftovers of earlier runs never leak into a run.
# DNT-21: the run has a time limit; on timeout the whole process tree is
# killed, and on every exit the app and test runner are stopped on the device
# (clean shutdown, nothing left running).
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tool/patrol.ps1 -Test integration_test/x.dart [-Device emulator-5554] [-TimeoutMinutes 15]
param(
  [Parameter(Mandatory = $true)][string]$Test,
  [string]$Device = 'emulator-5554',
  [int]$TimeoutMinutes = 15
)
$ErrorActionPreference = 'Continue'
$package = 'com.furkan.task_flow'

function Stop-OnDevice {
  & adb -s $Device shell am force-stop $package 2>&1 | Out-Null
  & adb -s $Device shell am force-stop "$package.test" 2>&1 | Out-Null
}

# A panel left open by an earlier run would hide permission dialogs.
& adb -s $Device shell cmd statusbar collapse | Out-Null
$installed = & adb -s $Device shell pm list packages $package
# A release build (other signing key) blocks the debug install: remove it.
if ($installed -contains "package:$package") {
  $flags = (& adb -s $Device shell dumpsys package $package) -match 'pkgFlags=' | Select-Object -First 1
  if ("$flags" -notmatch 'DEBUGGABLE') {
    Write-Host "$package is a release build on $Device; uninstalling it."
    & adb -s $Device uninstall $package | Out-Host
    $installed = @()
  }
}
if ($installed -contains "package:$package") {
  & adb -s $Device shell pm clear $package | Out-Host
} else {
  Write-Host "$package is not installed on $Device; nothing to clear."
}
if ($Test -match 'system_picker') {
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'picker_fixtures.ps1') -Device $Device | Out-Host
}
New-Item -ItemType Directory -Force logs | Out-Null
$stamp = Get-Date -Format yyyyMMdd-HHmmss
$log = "logs/patrol-$stamp.log"
$err = "logs/patrol-$stamp.err.log"

$patrol = (Get-Command patrol -ErrorAction SilentlyContinue).Source
if (-not $patrol) {
  Write-Host 'patrol not found on PATH.'
  exit 2
}
$watch = [Diagnostics.Stopwatch]::StartNew()
# The patrol CLI asks pub.dev for a newer version before it does anything
# and crashes when the name lookup fails (DNT-33: a short DNS outage failed
# seven files in a row within seconds, a longer one lasted hours). Only that
# start-up crash is retried, for up to 30 minutes;
# a test result never is.
for ($attempt = 1; $attempt -le 30; $attempt++) {
  $proc = Start-Process -FilePath $patrol -ArgumentList @('test', '-d', $Device, '-t', $Test) `
    -RedirectStandardOutput $log -RedirectStandardError $err -NoNewWindow -PassThru
  # Without a held handle Windows PowerShell loses ExitCode, and a failed run
  # would end with 0.
  $null = $proc.Handle
  $finished = $proc.WaitForExit($TimeoutMinutes * 60 * 1000)
  if (-not $finished -or $watch.Elapsed.TotalSeconds -gt 60) { break }
  if (-not (Select-String -Path $err -Pattern "Failed host lookup: 'pub.dev'" -Quiet)) { break }
  Write-Host "NETWORK: patrol could not reach pub.dev at start-up (attempt $attempt of 30); retrying in 60 s."
  Start-Sleep -Seconds 60
  $watch.Restart()
}
if (-not $finished) {
  Write-Host "TIMEOUT: patrol exceeded $TimeoutMinutes min; killing process tree."
  & taskkill /PID $proc.Id /T /F | Out-Null
  # A killed build leaves a stuck Gradle daemon behind (DNT-23 diagnosis).
  & (Join-Path (Join-Path $PSScriptRoot '..') 'android\gradlew.bat') --stop | Out-Null
  $code = 124
} else {
  $proc.WaitForExit()
  $code = $proc.ExitCode
}
Stop-OnDevice
$seconds = [int]$watch.Elapsed.TotalSeconds
Get-Content $err -ErrorAction SilentlyContinue | Add-Content $log
Select-String -Path $log -Pattern 'FAIL|Exception|All tests passed|Test summary|Successful|Failed' | Select-Object -Last 15 | ForEach-Object { $_.Line }
# patrol can exit 0 after a failed Gradle build: require a passing summary.
if ($code -eq 0 -and (-not (Select-String -Path $log -Pattern 'Successful: [1-9]' -Quiet) -or
    (Select-String -Path $log -Pattern 'Failed: [1-9]' -Quiet))) {
  Write-Host 'No passing test summary in the log; treating the run as failed.'
  $code = 1
}
Write-Host "DURATION: $Test ${seconds}s, exit $code, log $log"
exit $code

# Runs the whole Patrol set several times (DNT-33): every round runs every
# integration_test/*_test.dart file once, one at a time, through
# tool/patrol.ps1 (DNT-32: one file per run, 15 minute limit each).
# Writes logs/patrol-rounds-<stamp>.md: one row per round with the result and
# seconds of every file, and the log of every failed run.
# ASCII only (Windows PowerShell 5.1).
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tool/patrol_rounds.ps1 [-Rounds 10] [-Device emulator-5554]
param(
  [int]$Rounds = 10,
  [string]$Device = 'emulator-5554'
)
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
New-Item -ItemType Directory -Force logs | Out-Null
$stamp = Get-Date -Format yyyyMMdd-HHmmss
$table = "logs/patrol-rounds-$stamp.md"
$files = @(Get-ChildItem integration_test -Filter '*_test.dart' |
  Sort-Object Name | ForEach-Object { "integration_test/$($_.Name)" })
$names = $files | ForEach-Object { [IO.Path]::GetFileNameWithoutExtension($_) -replace '_test$', '' }
"| Round | " + ($names -join ' | ') + ' | Total s | Failed |' | Out-File $table -Encoding utf8
'|---|' + (($names | ForEach-Object { '---' }) -join '|') + '|---|---|' | Out-File $table -Append -Encoding utf8
$failures = 0

for ($r = 1; $r -le $Rounds; $r++) {
  $cells = @()
  $total = 0
  $failed = @()
  foreach ($file in $files) {
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File tool/patrol.ps1 -Test $file -Device $Device 2>&1
    $code = $LASTEXITCODE
    $line = @($out | Where-Object { "$_" -match '^DURATION:' }) | Select-Object -Last 1
    $seconds = 0
    if ("$line" -match ' (\d+)s, exit') { $seconds = [int]$Matches[1] }
    $total += $seconds
    if ($code -eq 0) {
      $cells += "ok $seconds"
    } else {
      $log = if ("$line" -match 'log (\S+)$') { $Matches[1] } else { '?' }
      $cells += "**FAIL** $seconds"
      $failed += "$file (exit $code, $log)"
      $failures++
    }
    Write-Host ("round {0} {1}: exit {2}, {3}s" -f $r, $file, $code, $seconds)
  }
  $failedText = if ($failed.Count) { $failed -join '<br>' } else { '-' }
  "| $r | " + ($cells -join ' | ') + " | $total | $failedText |" | Out-File $table -Append -Encoding utf8
  Write-Host ("ROUND {0}/{1}: {2} failed, {3}s" -f $r, $Rounds, $failed.Count, $total)
}
Write-Host "SUMMARY: $Rounds rounds, $failures failed runs; table $table"
if ($failures -gt 0) { exit 1 }
exit 0

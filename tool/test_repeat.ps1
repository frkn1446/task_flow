# Runs the fast tests (unit + widget + golden) many times in a random order
# (DNT-33). Every run gets its own seed, chosen here so it is always on
# record; a failing test can be replayed with
#   flutter test --test-randomize-ordering-seed <seed> <file>
# Writes logs/test-repeat-<stamp>.md (one row per run) and the JSON report of
# every run next to it. ASCII only (Windows PowerShell 5.1).
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tool/test_repeat.ps1 [-Runs 20]
param([int]$Runs = 20)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
New-Item -ItemType Directory -Force logs | Out-Null
$stamp = Get-Date -Format yyyyMMdd-HHmmss
$dir = "logs/test-repeat-$stamp"
New-Item -ItemType Directory -Force $dir | Out-Null
$table = "$dir/summary.md"
'| Run | Seed | Seconds | Passed | Failed | Failing tests |' | Out-File $table -Encoding utf8
'|---|---|---|---|---|---|' | Out-File $table -Append -Encoding utf8
$random = New-Object System.Random
$totalFailed = 0

for ($i = 1; $i -le $Runs; $i++) {
  $seed = $random.Next(1, [int]::MaxValue)
  $json = "$dir/run-$i.json"
  $watch = [Diagnostics.Stopwatch]::StartNew()
  & flutter test --test-randomize-ordering-seed $seed --reporter failures-only `
    --file-reporter "json:$json" *> "$dir/run-$i.log"
  $seconds = [int]$watch.Elapsed.TotalSeconds

  # testStart carries the name, testDone the result; hidden ones are the
  # loading/setup pseudo tests.
  $names = @{}
  $files = @{}
  $failed = New-Object System.Collections.Generic.List[string]
  $passed = 0
  foreach ($line in [IO.File]::ReadLines((Resolve-Path $json))) {
    if ($line.Contains('"type":"testStart"')) {
      $e = $line | ConvertFrom-Json
      $names[$e.test.id] = $e.test.name
      $files[$e.test.id] = $e.test.url
    } elseif ($line.Contains('"type":"testDone"')) {
      $e = $line | ConvertFrom-Json
      if ($e.hidden -and $e.result -eq 'success') { continue }
      if ($e.result -eq 'success') { $passed++ }
      else {
        $file = "$($files[$e.testID])" -replace '^.*/test/', 'test/'
        $failed.Add("$file :: $($names[$e.testID])")
      }
    }
  }
  $totalFailed += $failed.Count
  $list = if ($failed.Count) { ($failed -join '<br>') -replace '\|', '/' } else { '-' }
  "| $i | $seed | $seconds | $passed | $($failed.Count) | $list |" |
    Out-File $table -Append -Encoding utf8
  Write-Host ("run {0}/{1} seed {2}: {3} passed, {4} failed ({5}s)" -f $i, $Runs, $seed, $passed, $failed.Count, $seconds)
}
Write-Host "SUMMARY: $Runs runs, $totalFailed failed test results; table $table"
if ($totalFailed -gt 0) { exit 1 }
exit 0

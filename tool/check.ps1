#Requires -Version 5.1
<#
  task_flow local check (replaces cloud CI, DECISIONS S2).

  Usage (from the project folder):
    powershell -NoProfile -ExecutionPolicy Bypass -File tool/check.ps1
    powershell -NoProfile -ExecutionPolicy Bypass -File tool/check.ps1 -Full

  Steps: format, analyze, tests (unit + widget + golden, with coverage),
  engine coverage (100%), engine imports (pure Dart), network isolation.
  -Full also generates the merged release AndroidManifest with Gradle so the
  network check covers every plugin's permissions.

  This file is ASCII only on purpose: Windows PowerShell 5.1 misreads
  UTF-8 files without BOM.
#>
param([switch]$Full)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$results = New-Object System.Collections.Specialized.OrderedDictionary
$started = Get-Date

function Invoke-Step {
    param([string]$Name, [scriptblock]$Body)
    Write-Host ''
    Write-Host "==> $Name" -ForegroundColor Cyan
    $global:LASTEXITCODE = 0
    $stepStart = Get-Date
    try {
        & $Body
        $ok = ($LASTEXITCODE -eq 0)
    } catch {
        Write-Host "ERROR: $_" -ForegroundColor Red
        $ok = $false
    }
    $seconds = [int]((Get-Date) - $stepStart).TotalSeconds
    $results[$Name] = @{ Ok = $ok; Seconds = $seconds }
    if ($ok) {
        Write-Host "<== $Name OK (${seconds}s)" -ForegroundColor Green
    } else {
        Write-Host "<== $Name FAILED (${seconds}s)" -ForegroundColor Red
    }
}

foreach ($tool in @('flutter', 'dart')) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        Write-Host "$tool not found on PATH. Open the session with ..\kurulum\4_CLAUDE_BASLAT.cmd" -ForegroundColor Red
        exit 2
    }
}

$formatDirs = @('lib', 'test', 'tool', 'integration_test') | Where-Object {
    (Test-Path $_) -and (Get-ChildItem $_ -Recurse -Filter '*.dart' | Select-Object -First 1)
}

Invoke-Step 'format' {
    & dart format --output=none --set-exit-if-changed @formatDirs
}

Invoke-Step 'analyze' {
    & flutter analyze
}

$testReport = 'build/reports/tests.json'
Invoke-Step 'tests' {
    New-Item -ItemType Directory -Force 'build/reports' | Out-Null
    if (Test-Path 'coverage/lcov.info') { Remove-Item 'coverage/lcov.info' -Force }
    if (Test-Path $testReport) { Remove-Item $testReport -Force }
    & flutter test --coverage --reporter compact --file-reporter "json:$testReport"
    $testExit = $LASTEXITCODE
    & dart run tool/guard.dart test-summary $testReport
    if ($testExit -ne 0) { $global:LASTEXITCODE = $testExit }
}

Invoke-Step 'engine coverage' {
    & dart run tool/guard.dart engine-coverage coverage/lcov.info
}

Invoke-Step 'engine imports' {
    & dart run tool/guard.dart engine-imports
}

if ($Full) {
    Invoke-Step 'release manifest' {
        Push-Location android
        try {
            # --no-daemon: a lingering daemon inherits this console's output
            # handles and keeps callers that pipe check.ps1 output waiting.
            & .\gradlew.bat --quiet --no-daemon ':app:processReleaseManifest'
        } finally {
            Pop-Location
        }
    }
}

Invoke-Step 'network isolation' {
    & dart run tool/guard.dart network
}

$total = [int]((Get-Date) - $started).TotalSeconds
Write-Host ''
Write-Host '================ check summary ================'
$failed = 0
foreach ($key in $results.Keys) {
    $r = $results[$key]
    if ($r.Ok) {
        Write-Host ('  [OK]   {0,-20} {1,4}s' -f $key, $r.Seconds) -ForegroundColor Green
    } else {
        Write-Host ('  [FAIL] {0,-20} {1,4}s' -f $key, $r.Seconds) -ForegroundColor Red
        $failed++
    }
}
Write-Host "  total ${total}s"
if ($failed -gt 0) {
    Write-Host "CHECK FAILED ($failed step(s))" -ForegroundColor Red
    exit 1
}
Write-Host 'CHECK PASSED' -ForegroundColor Green
exit 0

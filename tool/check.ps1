#Requires -Version 5.1
<#
  task_flow local check (replaces cloud CI, DECISIONS S2).

  Usage (from the project folder):
    powershell -NoProfile -ExecutionPolicy Bypass -File tool/check.ps1
    powershell -NoProfile -ExecutionPolicy Bypass -File tool/check.ps1 -Full

  Steps: format, analyze, tests (unit + widget + golden, with coverage),
  engine coverage (100%), engine imports (pure Dart), design rules (kit only),
  network isolation.
  -Full also generates the merged release AndroidManifest with Gradle so the
  network check covers every plugin's permissions.
  -Full also builds the release APK and checks its permissions with aapt2
  (no android.permission.INTERNET, ROADMAP 0.2.7).

  Token discipline (CLAUDE.md 7.1): the full output of every step goes to
  logs/check-<timestamp>.log (the last 10 logs are kept). The console only
  shows one line per step, the guard "OK"/"Tests:" lines, the summary and
  the first 30 error lines of failed steps.

  This file is ASCII only on purpose: Windows PowerShell 5.1 misreads
  UTF-8 files without BOM.
#>
param([switch]$Full)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$results = New-Object System.Collections.Specialized.OrderedDictionary
$errorLines = New-Object System.Collections.Generic.List[string]
$started = Get-Date

$logDir = Join-Path $root 'logs'
New-Item -ItemType Directory -Force $logDir | Out-Null
$logFile = Join-Path $logDir ('check-{0}.log' -f $started.ToString('yyyyMMdd-HHmmss'))
Get-ChildItem $logDir -Filter 'check-*.log' | Sort-Object Name -Descending |
    Select-Object -Skip 9 | Remove-Item -Force -ErrorAction SilentlyContinue
"task_flow check $($started.ToString('s'))" | Out-File -FilePath $logFile -Encoding utf8

# Lines worth showing from a failed step. [char]0x2022 is the bullet that
# "flutter analyze" puts between severity, message and location.
$bullet = [string][char]0x2022
$errorPattern = '(?i)(error|fail|exception|expected|actual|which:|warning|missing|not found|' +
    [regex]::Escape($bullet) + ')'

function Invoke-Step {
    param([string]$Name, [scriptblock]$Body)
    $global:LASTEXITCODE = 0
    $stepStart = Get-Date
    $lines = @()
    try {
        $lines = @(& $Body *>&1 | ForEach-Object { "$_" })
        $ok = ($LASTEXITCODE -eq 0)
    } catch {
        $lines += "ERROR: $_"
        $ok = $false
    }
    $seconds = [int]((Get-Date) - $stepStart).TotalSeconds
    $results[$Name] = @{ Ok = $ok; Seconds = $seconds }
    @('', "==> $Name") + $lines + "<== $Name ok=$ok (${seconds}s)" |
        Out-File -FilePath $logFile -Append -Encoding utf8
    foreach ($l in $lines) {
        if ($l -match '^(OK |Tests: )') { Write-Host "    $l" }
    }
    if ($ok) {
        Write-Host ('[OK]   {0} ({1}s)' -f $Name, $seconds) -ForegroundColor Green
        return
    }
    Write-Host ('[FAIL] {0} ({1}s)' -f $Name, $seconds) -ForegroundColor Red
    $hits = @($lines | Where-Object { $_.Trim() -and $_ -match $errorPattern })
    if ($hits.Count -eq 0) { $hits = @($lines | Select-Object -Last 30) }
    foreach ($h in $hits) { $errorLines.Add("[$Name] $($h.Trim())") }
}

foreach ($tool in @('flutter', 'dart')) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        Write-Host "$tool not found on PATH. Open the session with ..\kurulum\4_CLAUDE_BASLAT.cmd" -ForegroundColor Red
        exit 2
    }
}

# Patrol regenerates this bundle on every run; it is gitignored and not ours
# to format.
if (Test-Path 'integration_test/test_bundle.dart') {
    Remove-Item 'integration_test/test_bundle.dart' -Force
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
    & flutter test --coverage --reporter failures-only --file-reporter "json:$testReport"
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

Invoke-Step 'design rules' {
    & dart run tool/guard.dart design-rules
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
    # ROADMAP 0.2.7: the shipped artefact itself, read back with aapt2.
    Invoke-Step 'release apk' {
        & flutter build apk --release
        if ($LASTEXITCODE -ne 0) { return }
        & dart run tool/guard.dart apk-permissions build/app/outputs/flutter-apk/app-release.apk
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
Write-Host "  full log: logs\$(Split-Path -Leaf $logFile)"
if ($failed -gt 0) {
    Write-Host ''
    Write-Host ('First {0} of {1} error line(s):' -f [Math]::Min(30, $errorLines.Count), $errorLines.Count)
    foreach ($e in ($errorLines | Select-Object -First 30)) {
        if ($e.Length -gt 240) { $e = $e.Substring(0, 240) + ' ...' }
        Write-Host "  $e"
    }
    Write-Host "CHECK FAILED ($failed step(s))" -ForegroundColor Red
    exit 1
}
Write-Host 'CHECK PASSED' -ForegroundColor Green
exit 0

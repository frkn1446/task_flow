#Requires -Version 5.1
<#
  Regenerates the Drift schema artefacts after a schema change
  (ROADMAP 0.3.5). Run after bumping schemaVersion in app_database.dart:

    powershell -NoProfile -ExecutionPolicy Bypass -File tool/schema.ps1

  1. dumps the current schema to drift_schemas/drift_schema_v<N>.json
     (commit the new file; never edit old ones),
  2. regenerates the test helpers in test/core/db/migrations/generated/,
  3. regenerates lib/core/db/schema_versions.dart (stepByStep helper).

  Then add the `from<N>To<N+1>` step to onUpgrade and a migration test in
  test/core/db/migrations/ (see migration_test.dart).
  ASCII only on purpose (Windows PowerShell 5.1 misreads UTF-8 without BOM).
#>
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
New-Item -ItemType Directory -Force logs | Out-Null
$log = 'logs/schema.log'

function Invoke-Dart {
    param([string[]]$DartArgs)
    "dart $($DartArgs -join ' ')" | Out-File -FilePath $log -Append -Encoding utf8
    & dart @DartArgs *>&1 | Out-File -FilePath $log -Append -Encoding utf8
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAILED: dart $($DartArgs -join ' ') (see $log)" -ForegroundColor Red
        exit 1
    }
}

Invoke-Dart @('run', 'drift_dev', 'schema', 'dump', 'lib/core/db/app_database.dart', 'drift_schemas/')
Invoke-Dart @('run', 'drift_dev', 'schema', 'generate', 'drift_schemas/', 'test/core/db/migrations/generated/')
Invoke-Dart @('run', 'drift_dev', 'schema', 'steps', 'drift_schemas/', 'lib/core/db/schema_versions.dart')
Invoke-Dart @('format', 'lib/core/db/schema_versions.dart')
Write-Host 'Schema artefacts regenerated.' -ForegroundColor Green

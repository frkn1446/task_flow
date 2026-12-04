#Requires -Version 5.1
<#
  Copies the golden images of the main screens into
  docs/screenshots/themes/<theme>_<screen>_<light|dark>.png (ROADMAP 4.2.2),
  so the owner can pick a theme from pictures:

    powershell -NoProfile -ExecutionPolicy Bypass -File tool/export_screenshots.ps1

  Goldens named <screen>_<theme>_<light|dark>.png in test/goldens/<folder>
  are picked up; run `flutter test --update-goldens` first for fresh images.
  ASCII only on purpose (Windows PowerShell 5.1 misreads UTF-8 without BOM).
#>
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
$themes = 'sade', 'belge', 'gece', 'akis', 'pastel'
$out = 'docs/screenshots/themes'
New-Item -ItemType Directory -Force $out | Out-Null
$count = 0
Get-ChildItem test/goldens -Recurse -Filter '*.png' | ForEach-Object {
  if ($_.BaseName -match '^(?<screen>.+)_(?<theme>sade|belge|gece|akis|pastel)_(?<mode>light|dark)$') {
    $screen = $Matches.screen -replace '[^a-z0-9_]', ''
    $name = "$($Matches.theme)_${screen}_$($Matches.mode).png"
    Copy-Item $_.FullName (Join-Path $out $name) -Force
    $count++
  }
}
Write-Host "Exported $count images to $out"

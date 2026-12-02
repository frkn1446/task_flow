# Puts the files the real-picker Patrol test (integration_test/
# system_picker_test.dart) chooses onto the emulator and triggers a media
# scan so the system photo picker lists them (DNT-22).
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tool/picker_fixtures.ps1 [-Device emulator-5554]
param([string]$Device = 'emulator-5554')
$ErrorActionPreference = 'Stop'
$env:MSYS_NO_PATHCONV = '1'
$tmp = Join-Path (Split-Path -Parent $PSScriptRoot) 'tmp'
New-Item -ItemType Directory -Force $tmp | Out-Null
$jpg = Join-Path $tmp 'tf_secici_test.jpg'
Add-Type -AssemblyName System.Drawing
$bmp = New-Object System.Drawing.Bitmap 1600, 1000
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.Clear([System.Drawing.Color]::SteelBlue)
$g.FillEllipse([System.Drawing.Brushes]::Orange, 400, 200, 600, 600)
$bmp.Save($jpg, [System.Drawing.Imaging.ImageFormat]::Jpeg)
$g.Dispose(); $bmp.Dispose()
& adb -s $Device push $jpg /sdcard/Pictures/tf_secici_test.jpg | Out-Null
& adb -s $Device shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Pictures/tf_secici_test.jpg | Out-Null
Write-Host 'picker fixtures pushed: /sdcard/Pictures/tf_secici_test.jpg'

# Takes the notification screenshot of ROADMAP 1.8.14 while
# integration_test/timer_shot_test.dart prints SHADE_OPEN (start this script
# first, then the test). Saves a down-scaled PNG.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tool/timer_shot.ps1 -Out docs/screenshots/1.8/bildirim.png [-Device emulator-5554] [-WaitSeconds 300]
param(
  [Parameter(Mandatory = $true)][string]$Out,
  [string]$Device = 'emulator-5554',
  [int]$WaitSeconds = 300
)
& adb -s $Device logcat -c
$seen = $false
for ($i = 0; $i -lt $WaitSeconds; $i++) {
  if ((& adb -s $Device logcat -d -s flutter) -match 'SHADE_OPEN') { $seen = $true; break }
  Start-Sleep -Seconds 1
}
if (-not $seen) { Write-Host 'The shade never opened.'; exit 1 }
Start-Sleep -Seconds 1
New-Item -ItemType Directory -Force (Split-Path $Out) | Out-Null
$tmp = Join-Path (Resolve-Path 'tmp') 'shade.png'
& adb -s $Device shell screencap -p /sdcard/shade.png
& adb -s $Device pull /sdcard/shade.png $tmp | Out-Null
& adb -s $Device shell rm /sdcard/shade.png
Add-Type -AssemblyName System.Drawing
$img = [System.Drawing.Image]::FromFile($tmp)
$w = 540
$h = [int]($img.Height * $w / $img.Width)
$bmp = New-Object System.Drawing.Bitmap $w, $h
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode = 'HighQualityBicubic'
$g.DrawImage($img, 0, 0, $w, $h)
$bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose(); $img.Dispose()
Remove-Item $tmp
Write-Host "saved $Out"

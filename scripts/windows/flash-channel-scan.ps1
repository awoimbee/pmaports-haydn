# For each of the four flash channels: torch on, photograph, torch off.
$ErrorActionPreference = 'Continue'
$base = 'C:\Users\Arthur\Documents\haydn-pma'
$shot = Join-Path $base 'scripts\windows\webcam-shot.ps1'
$ctl  = Join-Path $base 'scripts\windows\phonectl.ps1'

Write-Output '=== LED devices on the phone'
& powershell -NoProfile -ExecutionPolicy Bypass -File $ctl -Script (Join-Path $base 'scripts\phone\list-leds.sh') 2>&1 |
    Select-Object -Last 8 | Out-String

foreach ($ch in 0..3) {
    $script = Join-Path $base ("scripts\phone\torch-ch{0}.sh" -f $ch)
    Write-Output ("=== channel {0}" -f $ch)
    $p = Start-Process powershell -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass',
            '-File', $ctl, '-Script', $script) -PassThru -WindowStyle Hidden
    Start-Sleep -Seconds 3
    & powershell -NoProfile -ExecutionPolicy Bypass -File $shot -Out (Join-Path $base ("ch{0}.jpg" -f $ch)) 2>&1 |
        Select-Object -Last 1
    $p.WaitForExit() | Out-Null
    Start-Sleep -Seconds 1
}

Get-ChildItem (Join-Path $base 'ch*.jpg') | Select-Object Name, Length | Format-Table -AutoSize

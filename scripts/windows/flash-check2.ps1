# Hold the torch for 25 s, confirm the sysfs state, and take several frames.
$ErrorActionPreference = 'Continue'
$base = 'C:\Users\Arthur\Documents\haydn-pma'
$ctl  = Join-Path $base 'scripts\windows\phonectl.ps1'
$shot = Join-Path $base 'scripts\windows\webcam-shot.ps1'

Write-Output '=== baseline frame'
& powershell -NoProfile -ExecutionPolicy Bypass -File $shot -Out (Join-Path $base 'f-base.jpg') 2>&1 | Select-Object -Last 1

Write-Output '=== start torch (25 s)'
$p = Start-Process powershell -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $ctl,
        '-Script', (Join-Path $base 'scripts\phone\torch-hold25.sh')) -PassThru -WindowStyle Hidden

Start-Sleep -Seconds 6

Write-Output '=== torch state on the phone right now'
& powershell -NoProfile -ExecutionPolicy Bypass -File $ctl -Script (Join-Path $base 'scripts\phone\read-torch.sh') 2>&1 |
    Select-Object -Last 3 | Out-String

foreach ($i in 1..3) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File $shot -Out (Join-Path $base ("f-on{0}.jpg" -f $i)) 2>&1 |
        Select-Object -Last 1
    Start-Sleep -Milliseconds 500
}

$p.WaitForExit() | Out-Null
Write-Output '=== after'
& powershell -NoProfile -ExecutionPolicy Bypass -File $shot -Out (Join-Path $base 'f-off.jpg') 2>&1 | Select-Object -Last 1

# Fire the phone torch and photograph it with the webcam.
$ErrorActionPreference = 'Continue'
$base = 'C:\Users\Arthur\Documents\haydn-pma'
$phonectl = Join-Path $base 'scripts\windows\phonectl.ps1'
$shot = Join-Path $base 'scripts\windows\webcam-shot.ps1'

Write-Output '=== starting torch job (18 s)'
$torch = Start-Process powershell -ArgumentList @(
    '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $phonectl,
    '-Script', (Join-Path $base 'scripts\phone\torch-hold.sh')
) -PassThru -WindowStyle Hidden

Start-Sleep -Seconds 3

Write-Output '=== capture with torch ON'
& powershell -NoProfile -ExecutionPolicy Bypass -File $shot -Out (Join-Path $base 'webcam-torch.jpg') 2>&1 |
    Select-Object -Last 2

Start-Sleep -Seconds 1
Write-Output '=== second frame'
& powershell -NoProfile -ExecutionPolicy Bypass -File $shot -Out (Join-Path $base 'webcam-torch2.jpg') 2>&1 |
    Select-Object -Last 2

Write-Output '=== waiting for the torch job to finish'
$torch.WaitForExit()
Write-Output '=== capture after torch OFF'
Start-Sleep -Seconds 2
& powershell -NoProfile -ExecutionPolicy Bypass -File $shot -Out (Join-Path $base 'webcam-off.jpg') 2>&1 |
    Select-Object -Last 2

Get-ChildItem (Join-Path $base 'webcam*.jpg') | Select-Object Name, Length, LastWriteTime | Format-Table -AutoSize

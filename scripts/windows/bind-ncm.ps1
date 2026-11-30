$ErrorActionPreference = 'Continue'
$log = 'C:\Users\Arthur\AppData\Local\Temp\opencode\bind-ncm.log'
"=== bind-ncm $(Get-Date -Format o) ===" | Out-File -FilePath $log -Encoding utf8

# Show what we know about the device
$dev = Get-PnpDevice -PresentOnly | Where-Object { $_.InstanceId -match 'VID_18D1&PID_D001' }
$dev | Format-List Status,Class,FriendlyName,InstanceId | Out-String | Add-Content $log
Get-PnpDeviceProperty -InstanceId $dev.InstanceId -ErrorAction SilentlyContinue |
    Where-Object { $_.KeyName -match 'HardwareIds|CompatibleIds|Service' } |
    Format-List KeyName,Data | Out-String | Add-Content $log

Add-Type -Namespace NewDev -Name Native -MemberDefinition @'
[DllImport("newdev.dll", CharSet = CharSet.Unicode, SetLastError = true)]
public static extern bool UpdateDriverForPlugAndPlayDevicesW(IntPtr hwndParent, string HardwareId, string FullInfPath, uint InstallFlags, out bool bRebootRequired);
'@

$inf = 'C:\Windows\INF\usbncm.inf'
$ids = @('USB\VID_18D1&PID_D001', 'USB\Class_02&SubClass_0D&Prot_00')
$done = $false
foreach ($hid in $ids) {
    $reboot = $false
    $ok = [NewDev.Native]::UpdateDriverForPlugAndPlayDevicesW([IntPtr]::Zero, $hid, $inf, 1, [ref]$reboot)
    $err = [Runtime.InteropServices.Marshal]::GetLastWin32Error()
    "UpdateDriver hwid='$hid' ok=$ok err=$err reboot=$reboot" | Add-Content $log
    if ($ok) { $done = $true; break }
}

if (-not $done) {
    "Trying pnputil /add-driver /install" | Add-Content $log
    (pnputil /add-driver $inf /install 2>&1) | Out-String | Add-Content $log
    (pnputil /scan-devices 2>&1) | Out-String | Add-Content $log
}

Start-Sleep -Seconds 3
"=== adapters ===" | Add-Content $log
(Get-NetAdapter -ErrorAction SilentlyContinue | Select-Object Name,InterfaceDescription,Status,MacAddress | Format-Table -AutoSize | Out-String) | Add-Content $log
"=== phone device ===" | Add-Content $log
(Get-PnpDevice -PresentOnly | Where-Object { $_.InstanceId -match 'VID_18D1&PID_D001' } | Format-List Status,Class,FriendlyName,InstanceId | Out-String) | Add-Content $log

Start-Sleep -Seconds 2
Get-Content $log

param(
    [Parameter(Mandatory=$true)][ValidateSet('boot','vendor_boot')][string]$Kind,
    [Parameter(Mandatory=$true)][string]$Image,
    [switch]$NoReboot
)
# Deploys a boot.img / vendor_boot.img to the phone over the USB network and
# reboots into it. No fastboot, no key combo.
#
#   .\deploy.ps1 -Kind boot        -Image .\images\boot\haydn-boot-display.img
#   .\deploy.ps1 -Kind vendor_boot -Image .\images\vendor_boot\haydn-vendor_boot-display.img
#
# Requires the phone to be booted in the mainline shell (telnetd on 172.16.42.1).

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

$target = @{
    boot        = @{ Dev = '/dev/sde12'; Name = 'boot_a' }
    vendor_boot = @{ Dev = '/dev/sde23'; Name = 'vendor_boot_a' }
}
$dev  = $target[$Kind].Dev
$part = $target[$Kind].Name

$Image = (Resolve-Path -LiteralPath $Image).Path
$len = (Get-Item -LiteralPath $Image).Length
if ($len % 512) { throw "$Image size $len is not a multiple of 512" }
$blocks = $len / 512
$sha = (Get-FileHash -LiteralPath $Image -Algorithm SHA256).Hash.ToLower()

Write-Output "image   : $Image"
Write-Output "size    : $len bytes ($blocks x 512)"
Write-Output "sha256  : $sha"
Write-Output "target  : $part ($dev)"

# 1. serve the image over usb0 (one shot)
$srv = Start-Process -PassThru -WindowStyle Hidden powershell.exe -ArgumentList @(
    '-NoProfile','-ExecutionPolicy','Bypass',
    '-File', (Join-Path $here 'serve-file-exact.ps1'),
    '-File', $Image, '-MaxRequests', '2'
)
Start-Sleep -Seconds 2

# 2. pull, verify, write, verify, (reboot)
$cmds = @(
    "rm -f /tmp/dep.img",
    "wget -q -O /tmp/dep.img http://172.16.42.2:8000/x",
    "ls -l /tmp/dep.img",
    "H=`$(sha256sum /tmp/dep.img | cut -d' ' -f1)",
    "echo `"got     `$H`"",
    "echo `"want    $sha`"",
    "if [ `"`$H`" = `"$sha`" ]; then echo IMAGE_OK; else echo IMAGE_BAD; fi",
    "dd if=/tmp/dep.img of=$dev bs=512 count=$blocks conv=fsync 2>&1 | tail -1",
    "sync",
    "B=`$(dd if=$dev bs=512 count=$blocks 2>/dev/null | sha256sum | cut -d' ' -f1)",
    "if [ `"`$B`" = `"$sha`" ]; then echo READBACK_OK; else echo READBACK_BAD; fi"
)
if (-not $NoReboot) { $cmds += 'sync; reboot' }

$tmp = Join-Path $env:TEMP ("deploy-" + [guid]::NewGuid().ToString('N') + ".txt")
$cmds | Set-Content -LiteralPath $tmp -Encoding ascii
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $here 'telnet-cmd.ps1') -CommandFile $tmp -WaitMs 40000
Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
Stop-Process -Id $srv.Id -Force -ErrorAction SilentlyContinue

if (-not $NoReboot) {
    Write-Output "waiting for the phone to come back..."
    $ok = $false
    foreach ($i in 1..20) {
        Start-Sleep -Seconds 4
        if (Test-NetConnection -ComputerName 172.16.42.1 -Port 23 -WarningAction SilentlyContinue -InformationLevel Quiet) { $ok = $true; break }
    }
    if ($ok) { Write-Output "UP: telnet 172.16.42.1" } else { Write-Output "DID NOT COME BACK - check UART / keys" }
}

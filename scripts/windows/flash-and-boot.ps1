# Flash the verified haydn mainline image to vendor_boot_a and boot it once.
#   .\scripts\windows\flash-and-boot.ps1
# Optional: -VendorBoot <path> -Boot <path>
param(
    [string]$VendorBoot = '',
    [string]$Boot = ''
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSCommandPath))
if (-not $VendorBoot) { $VendorBoot = Join-Path $root 'images\vendor_boot\haydn-vendor_boot-v3-final.img' }
if (-not $Boot)       { $Boot       = Join-Path $root 'images\boot\haydn-boot-v3.img' }
$fb = 'C:\Users\Arthur\tools\platform-tools\fastboot.exe'

Write-Host "== devices"
& $fb devices -l
if (-not (& $fb devices)) { throw 'no fastboot device (Power+Vol-Down, board pressed)' }

Write-Host "== flash vendor_boot_a: $VendorBoot"
& $fb flash vendor_boot_a $VendorBoot
if ($LASTEXITCODE -ne 0) { throw 'flash failed' }

Write-Host "== boot: $Boot"
& $fb boot $Boot
Write-Host '== done. Capture UART with scripts\windows\serial-capture-retry.ps1 if needed.'

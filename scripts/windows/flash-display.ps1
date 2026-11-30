# Flash the display bring-up images and boot once.
#   .\scripts\windows\flash-display.ps1
param(
    [string]$VendorBoot = '',
    [string]$Boot = ''
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSCommandPath))
if (-not $VendorBoot) { $VendorBoot = Join-Path $root 'build\haydn-vendor_boot-display.img' }
if (-not $Boot)       { $Boot       = Join-Path $root 'build\haydn-boot-display.img' }
$fb = 'C:\Users\Arthur\tools\platform-tools\fastboot.exe'

Write-Host "== devices"
& $fb devices -l
if (-not (& $fb devices)) { throw 'no fastboot device (Power+Vol-Down, board pressed)' }

Write-Host "== flash vendor_boot_a: $VendorBoot"
& $fb flash vendor_boot_a $VendorBoot
if ($LASTEXITCODE -ne 0) { throw 'flash failed' }

Write-Host "== boot: $Boot"
& $fb boot $Boot
Write-Host '== booted. Watch UART (COM4) / wait for COM5 shell.'

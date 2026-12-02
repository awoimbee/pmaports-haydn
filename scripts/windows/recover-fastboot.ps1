# Recover a hung Xiaomi Mi 11i (haydn) from the fastboot prompt.
# 1. Unplug USB.
# 2. Hold Volume Down + Power until the FASTBOOT screen appears.
# 3. Plug USB back in.
# 4. Run: powershell -ExecutionPolicy Bypass -File recover-fastboot.ps1
$ErrorActionPreference = 'Stop'
$fb  = Join-Path $PSScriptRoot '..\tools\platform-tools\fastboot.exe'
$img = Join-Path $PSScriptRoot '..\images\pmos'
$fb  = (Resolve-Path $fb).Path
$img = (Resolve-Path $img).Path

Write-Host "== fastboot devices"
& $fb devices
if ($LASTEXITCODE -ne 0) { throw 'fastboot failed' }

Write-Host "== flash known-good boot_a"
& $fb flash boot_a (Join-Path $img 'boot-new.img')
if ($LASTEXITCODE -ne 0) { throw 'flash boot_a failed' }

Write-Host "== flash known-good vendor_boot_a"
& $fb flash vendor_boot_a (Join-Path $img 'vendor_boot-safe.img')
if ($LASTEXITCODE -ne 0) { throw 'flash vendor_boot_a failed' }

Write-Host "== set slot a active"
& $fb set_active a
& $fb reboot

param([string]$Port = 'COM5', [string]$Command = '', [int]$WaitMs = 2000, [switch]$CtrlC)
Write-Host "step: create"
$sp = New-Object System.IO.Ports.SerialPort $Port, 115200, 'None', 8, 'One'
$sp.ReadTimeout = 400
$sp.WriteTimeout = 2000
$sp.DtrEnable = $true
$sp.RtsEnable = $true
Write-Host "step: open"
try { $sp.Open() } catch { Write-Host "OPEN ERR: $($_.Exception.Message)"; exit 1 }
Write-Host "step: opened"
Start-Sleep -Milliseconds 300
$sp.DiscardInBuffer()
if ($CtrlC) { $sp.Write([char]3); Start-Sleep -Milliseconds 300 }
if ($Command) { $sp.Write($Command + "`n") }
Start-Sleep -Milliseconds $WaitMs
$out = $sp.ReadExisting()
Write-Host '---- begin ----'
Write-Host $out
Write-Host '---- end ----'
$sp.Close()
Write-Host "step: closed"

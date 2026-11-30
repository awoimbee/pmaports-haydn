param(
    [string]$Port = "COM5",
    [string]$CommandFile,
    [int]$WaitMs = 4000
)
$sp = New-Object System.IO.Ports.SerialPort $Port, 115200, 'None', 8, 'One'
$sp.ReadTimeout = 300
$sp.NewLine = "`n"
$sp.Open()
Start-Sleep -Milliseconds 300
$sp.DiscardInBuffer()
$lines = Get-Content -LiteralPath $CommandFile
foreach ($ln in $lines) {
    $sp.Write($ln + "`n")
    Start-Sleep -Milliseconds 120
}
Start-Sleep -Milliseconds $WaitMs
$out = $sp.ReadExisting()
$sp.Close(); $sp.Dispose()
$out

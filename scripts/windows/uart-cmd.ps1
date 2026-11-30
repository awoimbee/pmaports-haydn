param(
    [string]$Port = "COM5",
    [string]$Command = "",
    [int]$WaitMs = 2500
)
$sp = New-Object System.IO.Ports.SerialPort $Port, 115200, 'None', 8, 'One'
$sp.ReadTimeout = 300
$sp.NewLine = "`n"
try {
    $sp.Open()
} catch {
    "OPEN FAILED: $($_.Exception.Message)"
    exit 1
}
Start-Sleep -Milliseconds 300
$sp.DiscardInBuffer()
if ($Command) {
    $sp.Write($Command + "`n")
}
Start-Sleep -Milliseconds $WaitMs
$out = $sp.ReadExisting()
$sp.Close()
$sp.Dispose()
$out

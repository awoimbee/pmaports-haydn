param([string]$Port = "COM4", [int]$Baud = 115200)
$sp = New-Object System.IO.Ports.SerialPort $Port, $Baud, 'None', 8, 'One'
$sp.ReadTimeout = 500
$sp.DtrEnable = $false
$sp.RtsEnable = $false
try {
    $sp.Open()
    $sp.DiscardInBuffer()
    $sp.DiscardOutBuffer()
    $msg = "LOOPBACK-TEST-$(Get-Date -Format HHmmss)`r`n"
    $sp.Write($msg)
    Start-Sleep -Milliseconds 300
    $got = $sp.ReadExisting()
    $sp.Close()
    if ($got -match 'LOOPBACK-TEST') { "LOOPBACK OK: $got" }
    elseif ($got.Length -gt 0) { "GOT DATA BUT MISMATCH: $got" }
    else { "NO LOOPBACK DATA (TX/RX not shorted, or adapter/driver problem)" }
} catch {
    "OPEN FAILED: " + $_.Exception.Message
}

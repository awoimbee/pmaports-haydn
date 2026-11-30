param(
    [int]$Seconds = 70,
    [string]$Port = "COM4",
    [int]$Baud = 115200,
    [string]$OutFile = ""
)
$deadline = (Get-Date).AddSeconds($Seconds)
$sw = [Diagnostics.Stopwatch]::StartNew()
$sb = New-Object Text.StringBuilder
$sp = $null
$lastError = ""
while ((Get-Date) -lt $deadline) {
    if ($null -eq $sp) {
        try {
            $sp = New-Object System.IO.Ports.SerialPort $Port, $Baud, 'None', 8, 'One'
            $sp.ReadTimeout = 200
            $sp.DtrEnable = $true
            $sp.RtsEnable = $true
            $sp.Open()
            if ($OutFile) { Add-Content -LiteralPath $OutFile -Value ("[{0:mm:ss.fff}] --- port opened ---" -f (Get-Date)) }
        } catch {
            $lastError = $_.Exception.Message
            if ($sp) { try { $sp.Dispose() } catch {} }
            $sp = $null
            Start-Sleep -Milliseconds 300
            continue
        }
    }
    try {
        $s = $sp.ReadExisting()
        if ($s) {
            [void]$sb.Append($s)
            if ($OutFile) {
                $stamp = ("[{0:mm:ss.fff}] " -f (Get-Date))
                Add-Content -LiteralPath $OutFile -Value ($stamp + ($s -replace "`r", ""))
            }
        }
        Start-Sleep -Milliseconds 30
    } catch {
        if ($sp) { try { $sp.Close(); $sp.Dispose() } catch {} }
        $sp = $null
        Start-Sleep -Milliseconds 300
    }
}
if ($sp) { try { $sp.Close() } catch {} }
$text = $sb.ToString()
if (-not $OutFile) {
    if ($text.Length -eq 0) { "NO DATA (last error: $lastError)" } else { $text }
} else {
    "captured $($text.Length) chars in $Seconds s -> $OutFile (last error: $lastError)"
}

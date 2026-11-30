param(
    [int]$Seconds = 60,
    [string]$Port = "COM4",
    [int]$Baud = 115200,
    [string]$OutFile = ""
)
$sp = New-Object System.IO.Ports.SerialPort $Port, $Baud, 'None', 8, 'One'
$sp.ReadTimeout = 200
$sp.DtrEnable = $true
$sp.RtsEnable = $true
$start = Get-Date
try {
    $sp.Open()
} catch {
    "OPEN FAILED: " + $_.Exception.Message
    exit 1
}
$sw = [Diagnostics.Stopwatch]::StartNew()
$sb = New-Object Text.StringBuilder
$last = $null
try {
    while ($sw.Elapsed.TotalSeconds -lt $Seconds) {
        $s = $sp.ReadExisting()
        if ($s) {
            [void]$sb.Append($s)
            if ($OutFile) {
                $stamp = ("[{0:mm:ss.fff}] " -f (Get-Date))
                Add-Content -LiteralPath $OutFile -Value ($stamp + ($s -replace "`r", ""))
            }
        }
        Start-Sleep -Milliseconds 30
    }
} finally {
    $sp.Close()
}
$text = $sb.ToString()
if (-not $OutFile) {
    if ($text.Length -eq 0) { 'NO DATA' } else { $text }
} else {
    "captured $($text.Length) chars in $Seconds s -> $OutFile"
}

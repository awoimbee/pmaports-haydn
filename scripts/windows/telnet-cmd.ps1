param(
    [string]$HostName = '172.16.42.1',
    [int]$Port = 23,
    [string]$CommandFile = '',
    [string]$Command = '',
    [int]$WaitMs = 4000
)
$ErrorActionPreference = 'Stop'
$client = New-Object System.Net.Sockets.TcpClient
$client.Connect($HostName, $Port)
$stream = $client.GetStream()
$stream.ReadTimeout = 500
$sb = New-Object System.Text.StringBuilder

function Read-Avail([int]$ms) {
    $deadline = (Get-Date).AddMilliseconds($ms)
    $buf = New-Object byte[] 8192
    while ((Get-Date) -lt $deadline) {
        try {
            if ($stream.DataAvailable) {
                $n = $stream.Read($buf, 0, $buf.Length)
                if ($n -le 0) { break }
                [void]$sb.Append([Text.Encoding]::ASCII.GetString($buf, 0, $n))
            } else {
                Start-Sleep -Milliseconds 50
            }
        } catch { break }
    }
}

# let telnetd negotiate; we do not answer IAC (most telnetd continue anyway)
Read-Avail 700
$stream.Write([Text.Encoding]::ASCII.GetBytes("`n"), 0, 1)
Read-Avail 800

$cmds = @()
if ($CommandFile) { $cmds += Get-Content -LiteralPath $CommandFile }
if ($Command) { $cmds += $Command }
foreach ($c in $cmds) {
    $bytes = [Text.Encoding]::ASCII.GetBytes($c + "`n")
    $stream.Write($bytes, 0, $bytes.Length)
    Start-Sleep -Milliseconds 150
}
Read-Avail $WaitMs

# strip telnet IAC sequences
$raw = $sb.ToString()
$clean = [regex]::Replace($raw, "\xFF[\xFB-\xFE].|\xFF\xF9.", '')
$clean = $clean -replace "\xFF[\xFB-\xFE].", ''
$clean = $clean -replace "\xFF\xF9.", ''
$clean = $clean -replace "\r", ''
Write-Output $clean
$client.Close()

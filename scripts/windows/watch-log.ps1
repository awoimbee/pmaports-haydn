param(
    [string]$OutFile = "C:\Users\Arthur\Documents\haydn-pma\logs\kernel-live.log",
    [string]$HostName = '172.16.42.1',
    [int]$Port = 23,
    [int]$Seconds = 0,          # 0 = until connection drops
    [string]$Source = '/dev/kmsg'
)
# Streams the kernel log from the phone over USB (telnetd on usb0) into a file,
# flushing as it goes, so a panic/hang still leaves everything up to that point.

$ErrorActionPreference = 'Stop'
$deadline = if ($Seconds -gt 0) { (Get-Date).AddSeconds($Seconds) } else { (Get-Date).AddYears(1) }

$client = New-Object System.Net.Sockets.TcpClient
$client.Connect($HostName, $Port)
$stream = $client.GetStream()
$stream.ReadTimeout = 500

$buf = New-Object byte[] 65536
$enc = [Text.Encoding]::UTF8
$fs = New-Object System.IO.FileStream($OutFile, [System.IO.FileMode]::Append, [System.IO.FileAccess]::Write, [System.IO.FileShare]::ReadWrite)

function Pump([int]$ms) {
    $until = (Get-Date).AddMilliseconds($ms)
    $got = 0
    while ((Get-Date) -lt $until) {
        try {
            if (-not $stream.DataAvailable) { Start-Sleep -Milliseconds 40; continue }
            $n = $stream.Read($buf, 0, $buf.Length)
            if ($n -le 0) { return -1 }
            $text = $enc.GetString($buf, 0, $n)
            $text = [regex]::Replace($text, "\xFF[\xFB-\xFE].", '')
            $text = $text -replace "\xFF\xF9.", ''
            $b = $enc.GetBytes($text)
            $fs.Write($b, 0, $b.Length)
            $fs.Flush()
            $got += $n
        } catch [System.IO.IOException] { continue } catch { return -1 }
    }
    return $got
}

Start-Sleep -Milliseconds 700   # telnet negotiation
try { $nl = [Text.Encoding]::ASCII.GetBytes("`n"); $stream.Write($nl, 0, 1) } catch { }
Start-Sleep -Milliseconds 500
$cmd = [Text.Encoding]::ASCII.GetBytes("cat $Source`n")
$stream.Write($cmd, 0, $cmd.Length)

while ((Get-Date) -lt $deadline) {
    $r = Pump 1000
    if ($r -lt 0) { Write-Output "connection closed"; break }
}
$fs.Close()
$client.Close()
Write-Output "captured to $OutFile ($((Get-Item $OutFile).Length) bytes)"

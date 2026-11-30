param(
    [Parameter(Mandatory=$true)][string]$File,
    [string]$BindIp = "172.16.42.2",
    [int]$Port = 8000,
    [int]$MaxRequests = 3
)
# Serves exactly one file on every request, whatever the URL path is.
$File = (Resolve-Path -LiteralPath $File).Path
$len = (Get-Item -LiteralPath $File).Length
$server = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Parse($BindIp), $Port)
$server.Start()
Write-Output "serving $File ($len bytes) on http://${BindIp}:${Port}/"

$served = 0
while ($served -lt $MaxRequests) {
    $client = $server.AcceptTcpClient()
    try {
        $stream = $client.GetStream()
        $stream.ReadTimeout = 10000
        $buf = New-Object byte[] 4096
        $n = $stream.Read($buf, 0, $buf.Length)
        Write-Output "REQ $([System.Text.Encoding]::ASCII.GetString($buf, 0, [Math]::Min($n, 120)))"
        $hdr = "HTTP/1.0 200 OK`r`nContent-Type: application/octet-stream`r`nContent-Length: $len`r`nConnection: close`r`n`r`n"
        $hb = [System.Text.Encoding]::ASCII.GetBytes($hdr)
        $stream.Write($hb, 0, $hb.Length)
        $fs = [System.IO.File]::OpenRead($File)
        $fs.CopyTo($stream)
        $fs.Close()
        $stream.Flush()
        $served++
        Write-Output "SENT $len bytes"
    } catch {
        Write-Output "ERR $_"
    } finally {
        $client.Close()
    }
}
$server.Stop()
Write-Output "done"

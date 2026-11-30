param(
    [Parameter(Mandatory=$true)][string]$Root,
    [string]$BindIp = "172.16.42.2",
    [int]$Port = 8000,
    [int]$MaxRequests = 8
)

$server = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Parse($BindIp), $Port)
$server.Start()
Write-Output "serving $Root on http://${BindIp}:${Port}/"

$served = 0
while ($served -lt $MaxRequests) {
    $client = $server.AcceptTcpClient()
    try {
        $stream = $client.GetStream()
        $stream.ReadTimeout = 10000
        $buf = New-Object byte[] 4096
        $n = $stream.Read($buf, 0, $buf.Length)
        $req = [System.Text.Encoding]::ASCII.GetString($buf, 0, $n)
        $line = ($req -split "`r`n")[0]
        Write-Output "REQ $line"
        $parts = $line -split ' '
        $name = ''
        if ($parts.Length -ge 2) {
            $name = [System.IO.Path]::GetFileName(($parts[1] -split '\?')[0])
        }
        $path = Join-Path $Root $name
        if ($name -and (Test-Path -LiteralPath $path -PathType Leaf)) {
            $fs = [System.IO.File]::OpenRead($path)
            $hdr = "HTTP/1.0 200 OK`r`nContent-Type: application/octet-stream`r`nContent-Length: $($fs.Length)`r`nConnection: close`r`n`r`n"
            $hb = [System.Text.Encoding]::ASCII.GetBytes($hdr)
            $stream.Write($hb, 0, $hb.Length)
            $fs.CopyTo($stream)
            $fs.Close()
            $stream.Flush()
            $served++
            Write-Output "SENT $name $($fs.Length) bytes"
        } else {
            $body = [System.Text.Encoding]::ASCII.GetBytes("not found")
            $hdr = "HTTP/1.0 404 Not Found`r`nContent-Length: $($body.Length)`r`nConnection: close`r`n`r`n"
            $hb = [System.Text.Encoding]::ASCII.GetBytes($hdr)
            $stream.Write($hb, 0, $hb.Length)
            $stream.Write($body, 0, $body.Length)
            $stream.Flush()
            Write-Output "MISS $name"
        }
    } catch {
        Write-Output "ERR $_"
    } finally {
        $client.Close()
    }
}
$server.Stop()
Write-Output "done ($served served)"

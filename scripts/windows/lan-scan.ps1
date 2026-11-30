$ErrorActionPreference = 'SilentlyContinue'
$found = @()
$ping = New-Object System.Net.NetworkInformation.Ping
for ($i = 1; $i -le 254; $i++) {
    $ip = "192.168.1.$i"
    try {
        $r = $ping.Send($ip, 150)
        if ($r.Status -eq 'Success') { $found += $ip }
    } catch {}
}
Write-Output ("alive: " + ($found -join ' '))
foreach ($ip in $found) {
    $c = New-Object System.Net.Sockets.TcpClient
    $t = $c.ConnectAsync($ip, 22)
    if ($t.Wait(400) -and $c.Connected) { Write-Output "SSH: $ip" }
    $c.Close()
}

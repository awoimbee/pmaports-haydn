param(
  [Parameter(Mandatory=$true)][string]$Script,
  [switch]$NoSudo,
  [string]$Remote = 'user@172.16.42.1'
)
$env:SSH_ASKPASS = 'C:\Users\Arthur\Documents\haydn-pma\scripts\windows\askpass.bat'
$env:SSH_ASKPASS_REQUIRE = 'force'

# Translate a Windows path to its WSL /mnt/c equivalent
$resolved = (Resolve-Path $Script).Path
if ($resolved -match '^([A-Za-z]):\\(.*)$') {
  $drive = $Matches[1].ToLower()
  $rest  = $Matches[2] -replace '\\', '/'
  $wslPath = "/mnt/$drive/$rest"
} else {
  Write-Error "Expected a local Windows path, got $resolved"
  exit 1
}

$b64 = (wsl -d openSUSE-Tumbleweed -- base64 -w0 $wslPath)
if ($NoSudo) {
  $cmd = "echo $b64 | base64 -d > /tmp/_ph.sh && sh /tmp/_ph.sh"
} else {
  $cmd = "echo $b64 | base64 -d > /tmp/_ph.sh && echo $env:PHONE_PASS | sudo -S sh /tmp/_ph.sh"
}
ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=NUL $Remote $cmd 2>&1
exit $LASTEXITCODE

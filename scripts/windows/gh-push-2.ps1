$ErrorActionPreference = 'Continue'
$repo = 'C:\Users\Arthur\Documents\haydn-pma\gh-repo.git'
$log  = 'C:\Users\Arthur\Documents\haydn-pma\gh-push.log'
Set-Location $repo

$env:GIT_SSH_COMMAND = 'C:/Windows/System32/OpenSSH/ssh.exe'

& git.exe remote set-url origin git@github.com:awoimbee/pmaports-haydn.git
"=== remote" | Out-File -Encoding utf8 $log
(& git.exe remote -v) 2>&1 | Out-File -Append -Encoding utf8 $log

"=== fetch remote main into mr-docs" | Out-File -Append -Encoding utf8 $log
(& git.exe fetch origin main:refs/heads/mr-docs) 2>&1 | Out-File -Append -Encoding utf8 $log

"=== push" | Out-File -Append -Encoding utf8 $log
$sw = [System.Diagnostics.Stopwatch]::StartNew()
(& git.exe push --progress --force origin `
    refs/heads/main:refs/heads/main `
    refs/heads/xiaomi-haydn-testing:refs/heads/xiaomi-haydn-testing `
    refs/heads/mr-docs:refs/heads/mr-docs) 2>&1 | Out-File -Append -Encoding utf8 $log
$sw.Stop()
"=== elapsed: $([int]$sw.Elapsed.TotalSeconds) s" | Out-File -Append -Encoding utf8 $log

Get-Content $log | Select-Object -Last 30

# Push the pmaports work to GitHub from Windows.
#
# WSL's upload path to GitHub collapses (~5 KiB/s, HTTP 408 even on a 1 MiB
# test push) while Windows manages ~100 MB in under 30 s, so the WSL repo is
# exported as a bundle and pushed from here.
#
# Workflow:
#   1. in WSL:  bash /home/arthur/pm-bundle.sh
#   2. here:    powershell -File gh-push.ps1

$ErrorActionPreference = 'Continue'
$base   = 'C:\Users\Arthur\Documents\haydn-pma'
$bundle = Join-Path $base 'pmaports-haydn.bundle'
$repo   = Join-Path $base 'gh-repo.git'

if (-not (Test-Path $bundle)) { throw "bundle not found: $bundle (run pm-bundle.sh in WSL first)" }

if (-not (Test-Path $repo)) {
    Write-Output "=== initial clone from bundle"
    & git.exe clone --bare $bundle $repo 2>&1 | Out-String
    & git.exe -C $repo remote set-url origin git@github.com:awoimbee/pmaports-haydn.git
} else {
    Write-Output "=== refresh from bundle"
    & git.exe -C $repo fetch --force $bundle "+refs/heads/*:refs/heads/*" 2>&1 | Out-String
}

$env:GIT_SSH_COMMAND = 'C:/Windows/System32/OpenSSH/ssh.exe'
Write-Output "=== push"
(& git.exe -C $repo push --force origin `
    refs/heads/main:refs/heads/main `
    refs/heads/xiaomi-haydn-testing:refs/heads/xiaomi-haydn-testing) 2>&1 | Out-String

Write-Output "=== remote refs"
(& git.exe -C $repo ls-remote origin) 2>&1 | Out-String

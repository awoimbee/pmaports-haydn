# Refresh the mr-docs branch on GitHub from Windows (git, not the API).
# git writes progress to stderr, so keep ErrorActionPreference at Continue and
# check $LASTEXITCODE for the steps that matter.
$ErrorActionPreference = 'Continue'
$base   = 'C:\Users\Arthur\Documents\haydn-pma'
$repo   = Join-Path $base 'gh-repo.git'
$wt     = Join-Path $base 'gh-mrdocs'
$mr     = Join-Path $base 'mr'

$env:GIT_SSH_COMMAND = 'C:/Windows/System32/OpenSSH/ssh.exe'

if (-not (Test-Path $repo)) { throw "bare repo missing: $repo (run gh-push.ps1 once)" }

Write-Output '=== fetch mr-docs from GitHub'
& git.exe -C $repo fetch origin '+refs/heads/mr-docs:refs/heads/mr-docs' 2>&1 | Out-String

if (Test-Path $wt) {
    Write-Output '=== removing old worktree'
    & git.exe -C $repo worktree remove --force $wt 2>&1 | Out-String
}
Write-Output '=== worktree'
& git.exe -C $repo worktree add --force $wt mr-docs 2>&1 | Out-String
if ($LASTEXITCODE -ne 0) { throw "worktree add failed" }

Copy-Item (Join-Path $mr '0000-cover-letter.patch') (Join-Path $wt '0000-cover-letter.patch') -Force
Copy-Item (Join-Path $mr '0001-linux-postmarketos-qcom-sm8350-unarchive-and-update-.patch') `
          (Join-Path $wt '0001-linux-postmarketos-qcom-sm8350.patch') -Force
Copy-Item (Join-Path $mr '0002-device-xiaomi-haydn-new-device-Xiaomi-Mi-11i.patch') `
          (Join-Path $wt '0002-device-xiaomi-haydn.patch') -Force
Copy-Item (Join-Path $mr 'MR-DESCRIPTION.md') (Join-Path $wt 'MR-DESCRIPTION.md') -Force
Copy-Item (Join-Path $mr 'README.md') (Join-Path $wt 'README.md') -Force

Write-Output '=== status'
& git.exe -C $wt status --short 2>&1 | Out-String

& git.exe -C $wt add -A 2>&1 | Out-String
& git.exe -C $wt -c user.name='Arthur Woimbee' -c user.email='arthur.woimbee@gmail.com' `
    commit -m 'refresh patch series (kernel 7.3.0 rebase, qbootctl slot marking)' 2>&1 | Out-String

Write-Output '=== push mr-docs'
& git.exe -C $wt push origin HEAD:mr-docs 2>&1 | Out-String
if ($LASTEXITCODE -ne 0) { throw "push failed" }

Write-Output '=== remote refs'
& git.exe -C $repo ls-remote origin 2>&1 | Out-String

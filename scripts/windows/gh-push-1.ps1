$ErrorActionPreference = 'Continue'
$base = 'C:\Users\Arthur\Documents\haydn-pma'
$bundle = Join-Path $base 'pmaports-haydn.bundle'
$repo = Join-Path $base 'gh-repo.git'

Write-Output '=== clean previous attempt'
if (Test-Path $repo) { Remove-Item -Recurse -Force $repo }

Write-Output '=== clone from the bundle'
& git.exe clone --bare ("file:///" + $bundle.Replace('\','/')) $repo 2>&1 | Out-String

Write-Output '=== configure remote'
Set-Location $repo
& git.exe remote set-url origin git@github.com:awoimbee/pmaports-haydn.git
& git.exe remote -v | Out-String

Write-Output '=== keep the API-uploaded docs as a branch'
& git.exe fetch --force origin main:refs/heads/mr-docs 2>&1 | Out-String

Write-Output '=== refs to push'
& git.exe for-each-ref --format='%(refname) %(objectname:short)' refs/heads | Out-String

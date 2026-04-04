#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Removes all local installations of the crwd-hbfw module.

.DESCRIPTION
    Unloads the module from the current session, uninstalls all installed
    versions, and removes any leftover files from the module and repo paths.
    Use this to reset to a clean state before a fresh build/install cycle.

.NOTES
    Run from an elevated (Administrator) PowerShell session.
    Non-existent paths are silently skipped.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Continue'   # Allow partial cleanup if one step fails

$ModuleName  = 'crwd-hbfw'
$ModulesPath = "$HOME\Documents\WindowsPowerShell\Modules"
$RepoPath    = "$HOME\Documents\WindowsPowerShell\Repo"

# Unload from current session
Write-Host "==> Removing module from session ..."
Remove-Module -Name $ModuleName -ErrorAction SilentlyContinue

# Uninstall all installed versions
Write-Host "==> Uninstalling all versions of '$ModuleName' ..."
if (Get-Module -Name $ModuleName -ListAvailable -ErrorAction SilentlyContinue) {
    Uninstall-Module -Name $ModuleName -AllVersions -ErrorAction SilentlyContinue
} else {
    Write-Host "    (no installed versions found)"
}

# Remove leftover module files
Write-Host "==> Removing module files from $ModulesPath ..."
Get-Item "$ModulesPath\$ModuleName*" -ErrorAction SilentlyContinue | Remove-Item -Force -Recurse

# Remove leftover nupkg files from local repo
Write-Host "==> Removing package files from $RepoPath ..."
Get-Item "$RepoPath\$ModuleName*" -ErrorAction SilentlyContinue | Remove-Item -Force -Recurse

Write-Host "`n==> Done. '$ModuleName' fully removed." -ForegroundColor Green
#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Local build, publish, and install script for the crwd-hbfw module.

.DESCRIPTION
    Copies the module to the local PowerShell module path, publishes it to
    the LocalModules repository, installs it system-wide, and runs a smoke
    test to confirm the module loads correctly.

    Prerequisites:
      - A LocalModules PSRepository must be registered. If not, run:
            $repoPath = "$HOME\Documents\WindowsPowerShell\Repo"
            New-Item -ItemType Directory -Force -Path $repoPath
            Register-PSRepository -Name LocalModules -SourceLocation $repoPath
            Set-PSRepository -Name LocalModules -InstallationPolicy Trusted

.NOTES
    Run from an elevated (Administrator) PowerShell session.
    Script location is used to derive the project root — keep it under .\tests\.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ProjectRoot = Split-Path $PSScriptRoot -Parent
$ModuleName = 'crwd-hbfw'
$ModuleSrc = Join-Path $ProjectRoot $ModuleName
$ModulesPath = "$HOME\Documents\WindowsPowerShell\Modules"
$Repository = 'LocalModules'

Write-Host "==> Project root : $ProjectRoot"
Write-Host "==> Module source: $ModuleSrc"
Write-Host "==> Target path  : $ModulesPath\$ModuleName"

# Validate repository is registered; offer to create it if missing
if (-not (Get-PSRepository -Name $Repository -ErrorAction SilentlyContinue)) {
    $repoPath = "$HOME\Documents\WindowsPowerShell\Repo"
    Write-Warning "PSRepository '$Repository' is not registered."
    $create = Read-Host "Create it now at '$repoPath'? (y/n)"
    if ($create -ne 'y') {
        throw "PSRepository '$Repository' is required. Re-run and choose 'y', or register it manually (see script header)."
    }
    New-Item -ItemType Directory -Force -Path $repoPath | Out-Null
    Write-Host "==> Installing NuGet provider (required by PowerShellGet) ..."
    Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -Scope AllUsers | Out-Null
    Register-PSRepository -Name $Repository -SourceLocation $repoPath
    Set-PSRepository -Name $Repository -InstallationPolicy Trusted
    Write-Host "==> Registered '$Repository' at $repoPath" -ForegroundColor Green
}

# Copy module source to module path
Write-Host "`n==> Copying module to $ModulesPath ..."
Copy-Item -Force -Recurse $ModuleSrc $ModulesPath

# Publish to local repository (remove existing nupkg first — Publish-Module cannot overwrite)
Write-Host "`n==> Publishing to $Repository ..."
$repoPath = (Get-PSRepository -Name $Repository).SourceLocation
Get-Item "$repoPath\$ModuleName.*.nupkg" -ErrorAction SilentlyContinue | Remove-Item -Force
Publish-Module -Path $ModuleSrc -Repository $Repository -Force -Verbose

# Install from local repository
Write-Host "`n==> Installing from $Repository ..."
Install-Module $ModuleName -Repository $Repository -Verbose -Force -AllowClobber -Scope AllUsers

# Import and smoke test
Write-Host "`n==> Importing module and verifying exported commands ..."
Import-Module -Name $ModuleName -Force
$exported = (Get-Module -Name $ModuleName).ExportedCommands.Keys
if ($exported -notcontains 'Get-CrwdHbfw' -or $exported -notcontains 'Format-CrwdHbfw') {
    throw "Module imported but expected commands not found. Exported: $($exported -join ', ')"
}
Write-Host "    Exported commands: $($exported -join ', ')" -ForegroundColor Green
Write-Host "    (Get-CrwdHbfw requires Windows BFE service + Administrator - run on a live host to test WFP access)"

Write-Host "`n==> Done. Module '$ModuleName' installed and verified." -ForegroundColor Green
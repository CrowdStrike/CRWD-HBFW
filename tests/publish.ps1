#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Publishes the crwd-hbfw module to the public PowerShell Gallery (PSGallery).

.DESCRIPTION
    This script performs a final pre-flight check and publishes the module to
    PSGallery. It is intentionally separate from build.ps1, which only targets
    the local LocalModules repository.

    DO NOT run this script until:
      1. The module has been installed locally via build.ps1 and verified.
      2. Integration tests have passed on live Windows hosts with Falcon sensor.
      3. The version in crwd-hbfw.psd1 has been bumped to the intended release.
      4. CHANGELOG.md has been updated for the release.

    A NuGet API key from https://www.powershellgallery.com is required.
    Store it securely — do not commit it to source control.

.PARAMETER NuGetApiKey
    Your PSGallery API key. Obtain from:
    https://www.powershellgallery.com → sign in → username dropdown → API Keys

.PARAMETER WhatIf
    Runs all pre-flight checks but skips the actual Publish-Module call.
    Use this to validate the release before committing to publish.

.EXAMPLE
    # Dry run — validate without publishing:
    .\tests\publish.ps1 -NuGetApiKey 'your-key-here' -WhatIf

    # Actual publish:
    .\tests\publish.ps1 -NuGetApiKey 'your-key-here'

.NOTES
    Run from an elevated (Administrator) PowerShell session.
    The module must already be installed locally (run build.ps1 first).
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$NuGetApiKey
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ProjectRoot = Split-Path $PSScriptRoot -Parent
$ModuleName = 'crwd-hbfw'
$ManifestPath = Join-Path (Join-Path $ProjectRoot $ModuleName) "$ModuleName.psd1"

# ---------------------------------------------------------------------------
# Pre-flight checks
# ---------------------------------------------------------------------------
Write-Host "==> Running pre-flight checks ..."

# 1. Confirm manifest exists and read version
if (-not (Test-Path $ManifestPath)) {
    throw "Module manifest not found: $ManifestPath"
}
$manifest = Import-PowerShellDataFile $ManifestPath
$version = $manifest.ModuleVersion
Write-Host "    Module  : $ModuleName"
Write-Host "    Version : $version"

# 2. Confirm module is installed locally (build.ps1 must have been run)
$installed = Get-Module -Name $ModuleName -ListAvailable | Where-Object { $_.Version -eq $version }
if (-not $installed) {
    throw "Module '$ModuleName' v$version is not installed locally. Run build.ps1 first and verify on live hosts."
}
Write-Host "    Locally installed: OK"

# 3. Confirm version does not already exist on PSGallery
Write-Host "    Checking PSGallery for existing v$version ..."
$existing = Find-Module -Name $ModuleName -RequiredVersion $version -Repository PSGallery -ErrorAction SilentlyContinue
if ($existing) {
    throw "Version $version of '$ModuleName' already exists on PSGallery. Bump ModuleVersion in the .psd1 before publishing."
}
Write-Host "    Not yet on PSGallery: OK"

# 4. Require explicit confirmation unless -WhatIf
if ($PSCmdlet.ShouldProcess("PSGallery", "Publish $ModuleName v$version")) {
    Write-Host "`n==> WARNING: This will publish '$ModuleName' v$version to the PUBLIC PowerShell Gallery." -ForegroundColor Yellow
    Write-Host "    This cannot be undone (PSGallery does not allow deletion of published versions)." -ForegroundColor Yellow
    $confirm = Read-Host "`n    Type the version number to confirm publish ($version)"
    if ($confirm -ne $version) {
        throw "Confirmation mismatch. Publish aborted."
    }

    Write-Host "`n==> Publishing $ModuleName v$version to PSGallery ..."
    Publish-Module -Name $ModuleName -NuGetApiKey $NuGetApiKey -RequiredVersion $version -Repository PSGallery -Verbose

    Write-Host "`n==> Published successfully." -ForegroundColor Green
    Write-Host "    https://www.powershellgallery.com/packages/$ModuleName/$version"
}
else {
    Write-Host "`n==> WhatIf: pre-flight checks passed. '$ModuleName' v$version is ready to publish." -ForegroundColor Cyan
    Write-Host "    Re-run without -WhatIf to publish."
}

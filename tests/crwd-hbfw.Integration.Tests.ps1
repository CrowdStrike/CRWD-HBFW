#Requires -Modules @{ModuleName='Pester'; ModuleVersion='5.0.0'}
<#
.SYNOPSIS
    Integration tests for the crwd-hbfw module.

.DESCRIPTION
    These tests exercise the live WFP API and require:
      - Windows OS
      - PowerShell running as Administrator
      - CrowdStrike Falcon sensor installed and running (for Falcon-specific assertions)

    They are NOT run by default in CI. Invoke explicitly:

        Invoke-Pester -Path .\tests\crwd-hbfw.Integration.Tests.ps1 -Output Detailed

    or run the full suite including integration:

        Invoke-Pester -Path .\tests\ -Tag Integration -Output Detailed
#>

# ---------------------------------------------------------------------------
# Skip guards — evaluated once before any tests run
# ---------------------------------------------------------------------------
$IsWindowsOS = $PSVersionTable.PSEdition -eq 'Desktop' -or ($IsWindows -eq $true)
$IsAdmin = $IsWindowsOS -and ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
$FalconRunning = $IsWindowsOS -and (Get-Service -Name 'CSFalconService' -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Running' })

BeforeAll {
    # Remove any previously loaded copy (e.g. from an Install-Module version in the session)
    # before importing the local build, so InModuleScope has exactly one copy to work with.
    Get-Module crwd-hbfw | Remove-Module -Force -ErrorAction SilentlyContinue
    $ModuleRoot = Join-Path (Join-Path $PSScriptRoot '..') 'crwd-hbfw'
    Import-Module (Join-Path $ModuleRoot 'crwd-hbfw.psm1') -Force
}

# ---------------------------------------------------------------------------
Describe 'Get-WfpFiltersNative (live WFP API)' -Tag 'Integration' -Skip:(-not $IsWindowsOS -or -not $IsAdmin) {

    It 'Returns at least one result without throwing' {
        { InModuleScope crwd-hbfw { Get-WfpFiltersNative } } | Should -Not -Throw
    }

    It 'Returns objects with expected properties' {
        $result = InModuleScope crwd-hbfw { Get-WfpFiltersNative } | Select-Object -First 1
        $result | Should -Not -BeNullOrEmpty
        $result.PSObject.Properties.Name | Should -Contain 'Name'
        $result.PSObject.Properties.Name | Should -Contain 'FilterId'
        $result.PSObject.Properties.Name | Should -Contain 'ActionType'
        $result.PSObject.Properties.Name | Should -Contain 'Flags'
        $result.PSObject.Properties.Name | Should -Contain 'EffectiveWeight'
        $result.PSObject.Properties.Name | Should -Contain 'Conditions'
    }

    It 'ActionType values are only Permit or Block' {
        $results = InModuleScope crwd-hbfw { Get-WfpFiltersNative }
        $results | ForEach-Object {
            $_.ActionType | Should -BeIn @('Permit', 'Block', 'CalloutUnknown', 'CalloutInspection', 'CalloutTerminating')
        }
    }

    It 'EffectiveWeight values are non-empty strings' {
        $results = InModuleScope crwd-hbfw { Get-WfpFiltersNative }
        $results | ForEach-Object {
            $_.EffectiveWeight | Should -Not -BeNullOrEmpty
        }
    }
}

# ---------------------------------------------------------------------------
Describe 'Get-CrwdHbfw (requires Falcon sensor running)' -Tag 'Integration' -Skip:(-not $IsWindowsOS -or -not $IsAdmin -or -not $FalconRunning) {

    It 'Returns at least one CrowdStrike WFP filter' {
        $result = Get-CrwdHbfw -IncludeAppId
        $result | Should -Not -BeNullOrEmpty
        $result.Count | Should -BeGreaterThan 0
    }

    It 'All returned filters have non-empty Id, ActionType, EffectiveWeight, RuleType' {
        $result = Get-CrwdHbfw -IncludeAppId
        $result | ForEach-Object {
            $_.Id            | Should -Not -BeNullOrEmpty
            $_.ActionType    | Should -Not -BeNullOrEmpty
            $_.EffectiveWeight | Should -Not -BeNullOrEmpty
            $_.RuleType      | Should -Not -BeNullOrEmpty
        }
    }

    It 'All Id values are parseable as integers' {
        $result = Get-CrwdHbfw -IncludeAppId
        $result | ForEach-Object {
            { [int64]$_.Id } | Should -Not -Throw
        }
    }

    It 'Returns Permit filters when -ActionType Permit' {
        $result = Get-CrwdHbfw -ActionType 'Permit' -IncludeAppId
        $result | Should -Not -BeNullOrEmpty
        $result | ForEach-Object { $_.ActionType | Should -Be 'Permit' }
    }

    It 'Returns Block filters when -ActionType Block' {
        $result = Get-CrwdHbfw -ActionType 'Block' -IncludeAppId
        if (-not $result) {
            Set-ItResult -Skipped -Because 'No Block rules in the active Falcon policy on this host'
            return
        }
        $result | ForEach-Object { $_.ActionType | Should -Be 'Block' }
    }

    It 'At least one filter has a resolved friendly protocol name' {
        $result = Get-CrwdHbfw -IncludeAppId
        $protocols = $result.FWPM_CONDITION_IP_PROTOCOL | Where-Object { $_ }
        $friendlyNames = @('Tcp', 'Udp', 'IcmpV4', 'IcmpV6', 'Gre', 'Ah', 'Esp')
        $resolved = $protocols | Where-Object { $_ -in $friendlyNames }
        $resolved | Should -Not -BeNullOrEmpty
    }

    It 'Default (no -IncludeAppId) returns without error' {
        { Get-CrwdHbfw } | Should -Not -Throw
    }

    It 'Format-CrwdHbfw renders at least one real filter without error' {
        $result = Get-CrwdHbfw -IncludeAppId | Select-Object -First 1
        { Format-CrwdHbfw -Filter $result } | Should -Not -Throw
    }
}

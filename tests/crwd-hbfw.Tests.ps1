#Requires -Modules @{ModuleName='Pester'; ModuleVersion='5.0.0'}
<#
.SYNOPSIS
    Pester unit tests for the crwd-hbfw module.

.DESCRIPTION
    Runs without administrator rights or a live Windows WFP engine.
    Get-WfpFiltersNative is mocked throughout so tests are portable
    and runnable in CI on any platform.

.NOTES
    Install Pester 5.x:
        Install-Module -Name Pester -MinimumVersion 5.0 -Force -SkipPublisherCheck

    Run all tests:
        Invoke-Pester -Path .\tests\crwd-hbfw.Tests.ps1 -Output Detailed

    Run with code coverage:
        Invoke-Pester -Path .\tests\crwd-hbfw.Tests.ps1 `
            -CodeCoverage .\crwd-hbfw\crwd-hbfw.psm1 `
            -CodeCoverageOutputFile coverage.xml `
            -Output Detailed
#>

BeforeAll {
    $ModuleRoot = Join-Path $PSScriptRoot '..' 'crwd-hbfw'
    Import-Module (Join-Path $ModuleRoot 'crwd-hbfw.psm1') -Force

    # Helper: build a mock raw filter object matching Get-WfpFiltersNative output
    function New-MockRawFilter {
        param(
            [string]$Name = 'CrowdStrike WFP Filter',
            [string]$ProviderKey = '{dd00a9d2-2593-497a-b84e-a1c47ab952d5}',
            [string]$FilterId = '110555',
            [string]$ActionType = 'Permit',
            [string]$Flags = 'Persistent, Indexed',
            [string]$EffectiveWeight = '1152921504606856098',
            [array] $Conditions = @()
        )
        [PSCustomObject]@{
            Name            = $Name
            ProviderKey     = $ProviderKey
            FilterId        = $FilterId
            ActionType      = $ActionType
            Flags           = $Flags
            EffectiveWeight = $EffectiveWeight
            Conditions      = $Conditions
        }
    }

    function New-MockCondition {
        param([string]$FieldKeyName, [string]$MatchType = 'Equal', [string]$Value)
        [PSCustomObject]@{
            FieldKeyName = $FieldKeyName
            MatchType    = $MatchType
            Value        = $Value
        }
    }
}

# ---------------------------------------------------------------------------
Describe 'CRWDFWFilter class' -Tag 'Unit' {

    It 'Can be instantiated with new()' {
        InModuleScope crwd-hbfw {
            $f = [CRWDFWFilter]::new()
            $f | Should -Not -BeNullOrEmpty
            $f.Id | Should -BeNullOrEmpty
        }
    }

    It 'Can be instantiated via hashtable cast' {
        InModuleScope crwd-hbfw {
            $f = [CRWDFWFilter]@{
                Id              = '12345'
                ActionType      = 'Permit'
                EffectiveWeight = '1000'
                RuleType        = 'Persistent, Indexed'
            }
            $f.Id         | Should -Be '12345'
            $f.ActionType | Should -Be 'Permit'
            $f.RuleType   | Should -Be 'Persistent, Indexed'
        }
    }

    It 'Stores FWPM_CONDITION_* properties' {
        InModuleScope crwd-hbfw {
            $f = [CRWDFWFilter]::new()
            $f.Id = '1'
            $f.ActionType = 'Block'
            $f.EffectiveWeight = '999'
            $f.FWPM_CONDITION_IP_LOCAL_PORT = '3389'
            $f.FWPM_CONDITION_IP_PROTOCOL = 'Tcp'
            $f.FWPM_CONDITION_IP_REMOTE_PORT = '0'

            $f.FWPM_CONDITION_IP_LOCAL_PORT  | Should -Be '3389'
            $f.FWPM_CONDITION_IP_PROTOCOL    | Should -Be 'Tcp'
        }
    }

    It 'Accepts non-Equal match type prefix in value' {
        InModuleScope crwd-hbfw {
            $f = [CRWDFWFilter]::new()
            $f.Id = '2'
            $f.ActionType = 'Permit'
            $f.EffectiveWeight = '1'
            $f.FWPM_CONDITION_FLAGS = 'FlagsNoneSet:IsLoopback'
            $f.FWPM_CONDITION_FLAGS | Should -Be 'FlagsNoneSet:IsLoopback'
        }
    }
}

# ---------------------------------------------------------------------------
Describe 'Resolve-ConditionValue' -Tag 'Unit' {

    It 'Returns friendly protocol name for known protocol number' {
        # Access module-internal function via InModuleScope
        InModuleScope crwd-hbfw {
            Resolve-ConditionValue -FieldKeyName 'FWPM_CONDITION_IP_PROTOCOL' -RawValue '6'  | Should -Be 'Tcp'
            Resolve-ConditionValue -FieldKeyName 'FWPM_CONDITION_IP_PROTOCOL' -RawValue '17' | Should -Be 'Udp'
            Resolve-ConditionValue -FieldKeyName 'FWPM_CONDITION_IP_PROTOCOL' -RawValue '1'  | Should -Be 'IcmpV4'
            Resolve-ConditionValue -FieldKeyName 'FWPM_CONDITION_IP_PROTOCOL' -RawValue '58' | Should -Be 'IcmpV6'
        }
    }

    It 'Returns raw value for unknown protocol number' {
        InModuleScope crwd-hbfw {
            Resolve-ConditionValue -FieldKeyName 'FWPM_CONDITION_IP_PROTOCOL' -RawValue '255' | Should -Be '255'
        }
    }

    It 'Passes through value for non-protocol conditions unchanged' {
        InModuleScope crwd-hbfw {
            Resolve-ConditionValue -FieldKeyName 'FWPM_CONDITION_IP_LOCAL_PORT' -RawValue '3389' | Should -Be '3389'
            Resolve-ConditionValue -FieldKeyName 'FWPM_CONDITION_ALE_APP_ID'    -RawValue 'C:\foo.exe' | Should -Be 'C:\foo.exe'
        }
    }
}

# ---------------------------------------------------------------------------
Describe 'Get-StagedWFPFilter' -Tag 'Unit' {

    BeforeEach {
        $mockFilters = @(
            (New-MockRawFilter -FilterId '110555' -ActionType 'Permit' -Flags 'Persistent, Indexed' -Conditions @(
                (New-MockCondition 'FWPM_CONDITION_IP_LOCAL_PORT' 'Equal' '3389'),
                (New-MockCondition 'FWPM_CONDITION_IP_PROTOCOL'   'Equal' 'Tcp'),
                (New-MockCondition 'FWPM_CONDITION_FLAGS'         'FlagsNoneSet' 'IsLoopback')
            )),
            (New-MockRawFilter -FilterId '110576' -ActionType 'Block' -Flags 'Persistent, Indexed' -Conditions @(
                (New-MockCondition 'FWPM_CONDITION_IP_LOCAL_PORT' 'Equal' '50000'),
                (New-MockCondition 'FWPM_CONDITION_IP_PROTOCOL'   'Equal' 'Tcp')
            )),
            (New-MockRawFilter -FilterId '110577' -ActionType 'Permit' -Flags 'BootTime, Indexed' -Conditions @(
                (New-MockCondition 'FWPM_CONDITION_IP_PROTOCOL' 'Equal' 'IcmpV6')
            )),
            (New-MockRawFilter -Name 'Other Filter' -ProviderKey '{aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee}' -FilterId '999' -ActionType 'Permit' -Flags 'Persistent, Indexed')
        )
        Mock -ModuleName crwd-hbfw Get-WfpFiltersNative -MockWith { $mockFilters }.GetNewClosure()
    }

    It 'Returns only CrowdStrike WFP Filter entries' {
        $result = InModuleScope crwd-hbfw { Get-StagedWFPFilter -RuleType '' }
        $result | Should -HaveCount 3
        $result.Id | Should -Not -Contain '999'
    }

    It 'Excludes filter with correct name but wrong ProviderKey' {
        InModuleScope crwd-hbfw {
            $imposter = [PSCustomObject]@{
                Name        = 'CrowdStrike WFP Filter'
                ProviderKey = '{aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee}'
                FilterId    = '777'
                ActionType  = 'Permit'
                Flags       = 'Persistent, Indexed'
                Conditions  = @()
            }
            Mock Get-WfpFiltersNative { @($imposter) }
            $result = Get-StagedWFPFilter -RuleType ''
            $result | Should -BeNullOrEmpty
        }
    }

    It 'Filters by ActionType Permit' {
        $result = InModuleScope crwd-hbfw { Get-StagedWFPFilter -ActionType 'Permit' -RuleType '' }
        $result | Should -HaveCount 2
        $result.ActionType | Should -Not -Contain 'Block'
    }

    It 'Filters by ActionType Block' {
        $result = InModuleScope crwd-hbfw { Get-StagedWFPFilter -ActionType 'Block' }
        $result | Should -HaveCount 1
        $result[0].Id | Should -Be '110576'
    }

    It 'Filters by FilterId' {
        $result = InModuleScope crwd-hbfw { Get-StagedWFPFilter -Id '110555' }
        $result | Should -HaveCount 1
        $result[0].Id | Should -Be '110555'
    }

    It 'Filters by RuleType Persistent, Indexed (default)' {
        $result = InModuleScope crwd-hbfw { Get-StagedWFPFilter }
        $result.RuleType | Should -Not -Contain 'BootTime, Indexed'
    }

    It 'Filters by RuleType BootTime, Indexed' {
        $result = InModuleScope crwd-hbfw { Get-StagedWFPFilter -RuleType 'BootTime, Indexed' }
        $result | Should -HaveCount 1
        $result[0].Id | Should -Be '110577'
    }

    It 'Returns all entries when RuleType is empty' {
        $result = InModuleScope crwd-hbfw { Get-StagedWFPFilter -RuleType '' }
        $result | Should -HaveCount 3
    }

    It 'Maps conditions onto CRWDFWFilter properties' {
        $result = InModuleScope crwd-hbfw { Get-StagedWFPFilter -Id '110555' }
        $result[0].FWPM_CONDITION_IP_LOCAL_PORT | Should -Be '3389'
        $result[0].FWPM_CONDITION_IP_PROTOCOL   | Should -Be 'Tcp'
    }

    It 'Prefixes non-Equal match type onto value' {
        $result = InModuleScope crwd-hbfw { Get-StagedWFPFilter -Id '110555' }
        $result[0].FWPM_CONDITION_FLAGS | Should -Be 'FlagsNoneSet:IsLoopback'
    }

    It 'Returns empty array when no match' {
        $result = InModuleScope crwd-hbfw { Get-StagedWFPFilter -ActionType 'Block' -RuleType 'BootTime, Indexed' }
        $result | Should -HaveCount 0
    }

    It 'Writes error for invalid ActionType' {
        { InModuleScope crwd-hbfw { Get-StagedWFPFilter -ActionType 'Allow' -ErrorAction Stop } } | Should -Throw
    }

    It 'Writes error for invalid RuleType' {
        { InModuleScope crwd-hbfw { Get-StagedWFPFilter -RuleType 'BadValue' -ErrorAction Stop } } | Should -Throw
    }
}

# ---------------------------------------------------------------------------
Describe 'Get-CrwdHbfw' -Tag 'Unit' {

    BeforeEach {
        $mockFilters = @(
            (New-MockRawFilter -FilterId '110555' -ActionType 'Permit' -Flags 'Persistent, Indexed' -Conditions @(
                (New-MockCondition 'FWPM_CONDITION_IP_LOCAL_PORT'  'Equal' '3389'),
                (New-MockCondition 'FWPM_CONDITION_IP_REMOTE_PORT' 'Equal' '0'),
                (New-MockCondition 'FWPM_CONDITION_IP_PROTOCOL'    'Equal' 'Tcp'),
                (New-MockCondition 'FWPM_CONDITION_IP_LOCAL_ADDRESS' 'Equal' '10.0.0.1'),
                (New-MockCondition 'FWPM_CONDITION_IP_REMOTE_ADDRESS' 'Equal' '192.168.1.0/24')
            )),
            (New-MockRawFilter -FilterId '110576' -ActionType 'Block' -Flags 'Persistent, Indexed' -Conditions @(
                (New-MockCondition 'FWPM_CONDITION_IP_LOCAL_PORT' 'Equal' '50000'),
                (New-MockCondition 'FWPM_CONDITION_IP_PROTOCOL'   'Equal' 'Udp')
            )),
            (New-MockRawFilter -FilterId '110600' -ActionType 'Permit' -Flags 'Persistent, Indexed' -Conditions @(
                (New-MockCondition 'FWPM_CONDITION_ALE_APP_ID'     'Equal' '\device\harddiskvolume3\windows\svchost.exe'),
                (New-MockCondition 'FWPM_CONDITION_IP_LOCAL_PORT'  'Equal' '3389'),
                (New-MockCondition 'FWPM_CONDITION_IP_PROTOCOL'    'Equal' 'Tcp')
            ))
        )
        Mock -ModuleName crwd-hbfw Get-WfpFiltersNative -MockWith { $mockFilters }.GetNewClosure()
    }

    It 'Returns all CrowdStrike filters with no parameters' {
        $result = Get-CrwdHbfw
        $result | Should -HaveCount 2
    }

    It 'Filters by -ActionType Permit' {
        $result = Get-CrwdHbfw -ActionType 'Permit'
        $result | Should -HaveCount 1
        $result[0].Id | Should -Be '110555'
    }

    It 'Filters by -ActionType Block' {
        $result = Get-CrwdHbfw -ActionType 'Block'
        $result | Should -HaveCount 1
        $result[0].Id | Should -Be '110576'
    }

    It 'Filters by -LPort' {
        $result = Get-CrwdHbfw -LPort '3389'
        $result | Should -HaveCount 1
        $result[0].FWPM_CONDITION_IP_LOCAL_PORT | Should -Be '3389'
    }

    It 'Filters by -RPort' {
        $result = Get-CrwdHbfw -RPort '0'
        $result | Should -HaveCount 1
        $result[0].Id | Should -Be '110555'
    }

    It 'Filters by -Protocol' {
        $result = Get-CrwdHbfw -Protocol 'Tcp'
        $result | Should -HaveCount 1
        $result[0].FWPM_CONDITION_IP_PROTOCOL | Should -Be 'Tcp'
    }

    It 'Filters by -AppId substring match' {
        $result = Get-CrwdHbfw -AppId '\device\harddiskvolume3\windows\svchost.exe'
        $result | Should -HaveCount 1
        $result[0].Id | Should -Be '110600'
    }

    It 'Filters by -LIP' {
        $result = Get-CrwdHbfw -LIP '10.0.0.1'
        $result | Should -HaveCount 1
        $result[0].FWPM_CONDITION_IP_LOCAL_ADDRESS | Should -Be '10.0.0.1'
    }

    It 'Preserves repeated remote addresses and matches each subnet' {
        $subnets = @('10.250.250.0/24', '198.51.100.0/24', '203.0.113.0/24')
        $conditions = foreach ($subnet in $subnets) {
            New-MockCondition 'FWPM_CONDITION_IP_REMOTE_ADDRESS' 'Equal' $subnet
        }
        $filters = @(New-MockRawFilter -FilterId '110555' -ActionType 'Permit' -Flags 'Persistent, Indexed' -Conditions $conditions)
        Mock -ModuleName crwd-hbfw Get-WfpFiltersNative -MockWith { $filters }.GetNewClosure()

        foreach ($subnet in $subnets) {
            $result = @(Get-CrwdHbfw -RIP $subnet)
            $result | Should -HaveCount 1
            $result[0].FWPM_CONDITION_IP_REMOTE_ADDRESS | Should -Be $subnets
        }
    }

    It 'Filters by -RIP' {
        $result = Get-CrwdHbfw -RIP '192.168.1.0/24'
        $result | Should -HaveCount 1
        $result[0].FWPM_CONDITION_IP_REMOTE_ADDRESS | Should -Be '192.168.1.0/24'
    }

    It 'Filters by -Id' {
        $result = Get-CrwdHbfw -Id '110576'
        $result | Should -HaveCount 1
        $result[0].Id | Should -Be '110576'
    }

    It 'Returns empty when combined filters match nothing' {
        $result = Get-CrwdHbfw -ActionType 'Permit' -LPort '50000'
        $result | Should -HaveCount 0
    }

    It 'Excludes ALE_APP_ID filters by default' {
        $result = Get-CrwdHbfw
        $result.Id | Should -Not -Contain '110600'
        $result | Should -HaveCount 2
    }

    It 'Includes ALE_APP_ID filters with -IncludeAppId' {
        $result = Get-CrwdHbfw -IncludeAppId
        $result | Should -HaveCount 3
        $result.Id | Should -Contain '110600'
    }

    It 'Rejects invalid -ActionType' {
        { Get-CrwdHbfw -ActionType 'Allow' } | Should -Throw
    }

    It 'Rejects non-numeric -LPort' {
        { Get-CrwdHbfw -LPort 'http' } | Should -Throw
    }

    It 'Rejects non-numeric -RPort' {
        { Get-CrwdHbfw -RPort 'ssh' } | Should -Throw
    }

    It 'Rejects invalid -LIP' {
        { Get-CrwdHbfw -LIP 'notanip' } | Should -Throw
    }

    It 'Rejects invalid -RIP' {
        { Get-CrwdHbfw -RIP 'bad' } | Should -Throw
    }

    It 'Accepts valid IPv4 with CIDR for -LIP' {
        { Get-CrwdHbfw -LIP '10.0.0.0/8' } | Should -Not -Throw
    }

    It 'Accepts valid IPv6 for -LIP' {
        { Get-CrwdHbfw -LIP '::1' } | Should -Not -Throw
    }
}

# ---------------------------------------------------------------------------
Describe 'Format-CrwdHbfw' -Tag 'Unit' {

    BeforeAll {
        $script:TestFilter = InModuleScope crwd-hbfw {
            [CRWDFWFilter]@{
                Id                           = '12345'
                ActionType                   = 'Permit'
                EffectiveWeight              = '1152921504606847071'
                RuleType                     = 'Persistent, Indexed'
                FWPM_CONDITION_IP_PROTOCOL   = 'Tcp'
                FWPM_CONDITION_IP_LOCAL_PORT = '3389'
            }
        }
    }

    It 'Outputs Id in decimal and hex' {
        $output = Format-CrwdHbfw -Filter $script:TestFilter
        $output | Should -Contain 'Id: 12345 [HEX: 0x3039]'
    }

    It 'Outputs non-null properties' {
        $output = Format-CrwdHbfw -Filter $script:TestFilter
        ($output -join "`n") | Should -Match 'ActionType:\s+Permit'
        ($output -join "`n") | Should -Match 'FWPM_CONDITION_IP_LOCAL_PORT:\s+3389'
    }

    It 'Does not output null/empty properties' {
        $output = Format-CrwdHbfw -Filter $script:TestFilter
        ($output -join "`n") | Should -Not -Match 'FWPM_CONDITION_ALE_APP_ID'
    }

    It 'Outputs a blank line after each filter' {
        $output = Format-CrwdHbfw -Filter $script:TestFilter
        $output[-1] | Should -Be ''
    }

    It 'Accepts pipeline input of multiple filters' {
        $f2 = InModuleScope crwd-hbfw {
            [CRWDFWFilter]@{
                Id              = '67890'
                ActionType      = 'Block'
                EffectiveWeight = '500'
                RuleType        = 'Persistent, Indexed'
            }
        }
        { @($script:TestFilter, $f2) | Format-CrwdHbfw } | Should -Not -Throw
    }
}

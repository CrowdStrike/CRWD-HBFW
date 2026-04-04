<#
.SYNOPSIS
    Manual formatter smoke-test using hardcoded CRWDFWFilter objects.

.DESCRIPTION
    This script is a developer convenience tool, not part of the automated
    test suite. It constructs three representative CRWDFWFilter objects
    without requiring a live Windows WFP engine or Falcon sensor, then pipes
    them through Format-CrwdHbfw to visually verify formatter output.

    Use this to quickly confirm that Format-CrwdHbfw renders Id (decimal and
    hex), ActionType, RuleType, EffectiveWeight, and FWPM_CONDITION_* properties
    correctly after any change to the formatter or the CRWDFWFilter class.

    Objects defined:
      $T  — Permit / IcmpV6 / local port 2
      $D  — Block  / IcmpV4 / local port 1
      $E  — Permit / Tcp    / local port 3388

.EXAMPLE
    pwsh -File .\tests\CRWDFWFilter-TestData.ps1

.NOTES
    Not a Pester test suite — contains no assertions.
    For automated coverage see:
      tests\crwd-hbfw.Tests.ps1             (unit, CI default)
      tests\crwd-hbfw.Integration.Tests.ps1 (integration, Windows + Falcon)
#>

Import-Module (Join-Path $PSScriptRoot '..' 'crwd-hbfw' 'crwd-hbfw.psm1') -Force

$T = [CRWDFWFilter]@{
    Id                            = "12345"
    ActionType                    = "Permit"
    EffectiveWeight               = "1152921504606847071"
    RuleType                      = "Persistent, Indexed"
    FWPM_CONDITION_IP_PROTOCOL    = "IcmpV6"
    FWPM_CONDITION_IP_LOCAL_PORT  = "2"
    FWPM_CONDITION_IP_REMOTE_PORT = "0"
    FWPM_CONDITION_ALE_APP_ID     = "System"
    FWPM_CONDITION_FLAGS          = "FlagsNoneSet:IsLoopback"
}

$D = [CRWDFWFilter]@{
    Id                            = "67407"
    ActionType                    = "Block"
    EffectiveWeight               = "1123"
    RuleType                      = "Persistent, Indexed"
    FWPM_CONDITION_IP_PROTOCOL    = "IcmpV4"
    FWPM_CONDITION_IP_LOCAL_PORT  = "1"
    FWPM_CONDITION_IP_REMOTE_PORT = "0"
    FWPM_CONDITION_ALE_APP_ID     = "System"
    FWPM_CONDITION_FLAGS          = "FlagsNoneSet:IsLoopback"
}

$E = [CRWDFWFilter]::new()
$E.Id = "23456"
$E.ActionType = "Permit"
$E.EffectiveWeight = "1152921504606847071"
$E.RuleType = "Persistent, Indexed"
$E.FWPM_CONDITION_IP_PROTOCOL = "Tcp"
$E.FWPM_CONDITION_IP_LOCAL_PORT = "3388"
$E.FWPM_CONDITION_IP_REMOTE_PORT = "0"
$E.FWPM_CONDITION_ALE_APP_ID = "System"
$E.FWPM_CONDITION_FLAGS = "FlagsNoneSet:IsLoopback"

$F = @($T, $D, $E)

$F | Format-CrwdHbfw
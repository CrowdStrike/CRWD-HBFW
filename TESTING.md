# Testing

## Framework

[Pester](https://pester.dev/) v5 — the de facto PowerShell testing framework, shipped with Windows and used by Microsoft.

## Test Types

| Tag | File | Requires |
|---|---|---|
| `Unit` | `crwd-hbfw.Tests.ps1` | Nothing — mocked, cross-platform, CI default |
| `Integration` | `crwd-hbfw.Integration.Tests.ps1` | Windows + Administrator + Falcon sensor |

## Quick Start

### Install Pester

```powershell
Install-Module -Name Pester -MinimumVersion 5.0 -Force -SkipPublisherCheck
```

Validate that Pester is already installed:

```powershell
Get-Module -Name Pester -ListAvailable | Where-Object { $_.Version -ge '5.0.0' }
```

## Running Tests

### CI / Default (unit tests only)

All unit tests are mocked and require no elevation or live WFP engine. Safe to run on any platform.

```powershell
Invoke-Pester -Path .\tests\crwd-hbfw.Tests.ps1 -Output Detailed
```

Or using the tag explicitly:

```powershell
Invoke-Pester -Path .\tests\ -Tag Unit -Output Detailed
```

### With Code Coverage

```powershell
Invoke-Pester -Path .\tests\crwd-hbfw.Tests.ps1 `
    -CodeCoverage .\crwd-hbfw\crwd-hbfw.psm1 `
    -CodeCoverageOutputFile coverage.xml `
    -Output Detailed
```

### Integration Tests (explicit, Windows + Falcon only)

Requires Windows, PowerShell running as Administrator, and the CrowdStrike Falcon sensor installed and running.

```powershell
Invoke-Pester -Path .\tests\crwd-hbfw.Integration.Tests.ps1 -Output Detailed
```

Or run the full suite (unit + integration):

```powershell
Invoke-Pester -Path .\tests\ -Output Detailed
```

## Unit Test Coverage

| Describe Block | Tests | Notes |
|---|---|---|
| `CRWDFWFilter class` | 4 | Instantiation, property assignment, match-type prefix |
| `Resolve-ConditionValue` | 3 | Protocol number → name mapping, passthrough, unknown values |
| `Get-StagedWFPFilter` | 11 | ActionType/Id/RuleType filtering, condition mapping |
| `Get-CrwdHbfw` | 14 | Post-filter params, ValidateSet/Pattern rejection |
| `Format-CrwdHbfw` | 4 | Id hex output, null property suppression, pipeline input |

## Integration Test Coverage

| Describe Block | Requires |
|---|---|
| `Get-WfpFiltersNative (live WFP API)` | Windows + Administrator |
| `Get-CrwdHbfw (requires Falcon sensor running)` | Windows + Administrator + Falcon |

Tests are automatically skipped with the reason if the required conditions are not met.

## Manual Formatter Smoke Test

`tests/CRWDFWFilter-TestData.ps1` is a developer convenience script — not a Pester test suite and not part of CI. It constructs three hardcoded `CRWDFWFilter` objects and pipes them through `Format-CrwdHbfw` for visual inspection, without needing a live WFP engine or Falcon sensor:

| Variable | ActionType | Protocol | Local Port |
|---|---|---|---|
| `$T` | Permit | IcmpV6 | 2 |
| `$D` | Block | IcmpV4 | 1 |
| `$E` | Permit | Tcp | 3388 |

Run it when verifying formatter or `CRWDFWFilter` class changes locally:

```powershell
pwsh -File .\tests\CRWDFWFilter-TestData.ps1
```

## Test File Location

```
tests/
    crwd-hbfw.Tests.ps1              # Unit tests (Tag: Unit) — CI default
    crwd-hbfw.Integration.Tests.ps1  # Integration tests (Tag: Integration) — explicit only
    CRWDFWFilter-TestData.ps1        # Manual demo data (not a test suite)
    build.ps1                        # Manual build/install workflow
    reset.ps1                        # Module cleanup
```

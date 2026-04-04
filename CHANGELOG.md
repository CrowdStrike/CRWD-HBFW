# Changelog

## [2.0.0] - 2026-04-03

### Breaking Changes

- Removed dependency on `NtObjectManager` module. This module is no longer required to be installed.

### Added

- Native WFP API access via C# P/Invoke to `Fwpuclnt.dll` — no external modules needed.
- Built-in GUID-to-name resolution for 130+ `FWPM_CONDITION_*` identifiers (sourced from Windows SDK).
- Protocol name resolution (e.g., `6` → `Tcp`, `17` → `Udp`, `58` → `IcmpV6`).
- Type-aware value formatting for IPv4/IPv6 addresses with CIDR notation, MAC addresses, Unicode strings, and ranges.

### Changed

- `Get-StagedWFPFilter` rewritten to use native `FwpmFilterEnum0` API instead of `Get-FwFilter`.
- Module manifest (`crwd-hbfw.psd1`) updated: `RequiredModules` and `ExternalModuleDependencies` entries for `NtObjectManager` removed.
- README updated to reflect self-contained installation and usage.

### Removed

- `#Requires -Modules NtObjectManager` directive.
- Runtime dependency check for `Get-FwFilter` cmdlet.

### Testing

- Added Pester v5 unit test suite (`tests/crwd-hbfw.Tests.ps1`) with tests covering `CRWDFWFilter` class, `Resolve-ConditionValue`, `Get-StagedWFPFilter`, `Get-CrwdHbfw`, and `Format-CrwdHbfw`.
- Added integration test suite (`tests/crwd-hbfw.Integration.Tests.ps1`) covering live WFP API enumeration and Falcon-specific assertions; auto-skips when prerequisites (Windows, elevation, Falcon sensor) are not met.
- Unit tests are mocked and cross-platform — no elevation or live WFP engine required. CI default.
- Integration tests tagged `Integration` and must be run explicitly (see `TESTING.md`).
- Added `TESTING.md` documenting test types, run commands, skip conditions, and coverage.

### Unchanged

- Public API: `Get-CrwdHbfw`, `Format-CrwdHbfw`, and `CRWDFWFilter` class remain identical.
- Custom format views (`crwd.format.ps1xml`) and type extensions (`crwd.types.ps1xml`) unchanged.
- All existing parameters (`ActionType`, `LPort`, `RPort`, `LIP`, `RIP`, `Protocol`, `AppId`, `Id`, `RuleType`) work as before.

## [1.1.0] - 2023-10-18

- Initial public release with `NtObjectManager` 2.0.0 dependency.

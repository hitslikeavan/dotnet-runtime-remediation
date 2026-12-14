[← Project overview](../README.md) · [Troubleshooting](troubleshooting.md) · [Security and rollback](security-considerations.md)

# Remediating side-by-side .NET runtimes

**Implementation guide** · Enterprise experience

I compared installed runtimes with Defender findings, used PowerShell remediation through endpoint management and added installer verification. I tracked devices that remained offline or outside the deployment scope separately.

![Runtime family · Version and arch · Policy matches? · Review owner · Compare patch](../diagrams/decision.svg)

**On this page**  
Inventory the actual release lines · Choose and verify a package · Optional extension · one controlled x64 pilot · Technical references

## Inventory the actual release lines

1. Record the exact Defender evidence and identify the runtime owner. Distinguish shared frameworks from self-contained applications and IDE-managed installations. The sample collector searches the native x64 and x86 shared framework roots only.
2. Review the historical [policy table](../configurations/floors.csv). A key combines family, major.minor and architecture. The floor is a *historical fixture*. Obtain an approved, current policy before using a real inventory.
3. Run the sample, then compare one authorized x64 Windows endpoint if needed.

```powershell
./scripts/Get-RuntimePlan.ps1 | Group-Object Decision
# Optional local inventory on Windows x64
$installed = @(./scripts/Get-SharedRuntime.ps1)
if ($installed.Count) {
    $installed | Export-Csv ./inventory-local.csv -NoTypeInformation
    ./scripts/Get-RuntimePlan.ps1 -Inventory ./inventory-local.csv
}
```

Use `dotnet --list-runtimes` from each relevant host to corroborate directory evidence. A directory can survive a failed uninstall. A self-contained program may bundle a runtime outside both roots.

## Choose and verify a package

| Decision | Pilot action |
|---|---|
| Below floor | Verify the matching family, release line, architecture and ownership |
| Meets floor | Check the original finding and other copies before closure |
| Dependency review | Confirm the application's supported migration path |
| No policy or Review version | Stop automatic action and validate the inventory |

4. Stage the matching vendor package in an administrator-controlled directory. Obtain its SHA-512 through an approved channel. Check the publisher and digest before proposing any change.

```powershell
$exe = Read-Host 'Full path to staged Microsoft installer'
$hash = Read-Host 'Approved SHA-512'
./scripts/Test-RuntimeInstaller.ps1 -Installer $exe -Sha512 $hash
```

5. In a disposable pilot only, use the approved deployment tool and supported installer arguments for the selected package. Capture the exit code and restart requirement. Retest the application, re-inventory each architecture and return to the original evidence path. The default planner never starts an installer.

## Optional extension · one controlled x64 pilot

This additional lab script handles only a forward patch for `Microsoft.NETCore.App` x64. It does not remove older runtimes, switch channels or install a desktop or hosting bundle. The following dry run uses a deliberately invalid placeholder digest. It does not open the package.

```powershell
$plan = @{
    Current = '8.0.27'
    Target = '8.0.33'
    Installer = 'dotnet-runtime-8.0.33-win-x64.exe'
    Sha512 = ('0' * 128)
}
./scripts/Invoke-RuntimePilot.ps1 @plan
```

Expect `Plan only`. For an authorized, disposable x64 pilot, replace every field with an approved current value, a fully qualified protected local path and an independent digest. Confirm the release, family and architecture independently of the filename. Use an elevated host only for the installation. Adding `-Apply -WhatIf` checks eligibility without executing the package. With `-Apply` and confirmation, the script validates the package immediately before starting the installer with automatic restarts suppressed.

Exit 3010 needs a managed restart. Check `TargetObserved`, inventory after restart and workload health before closure. Installation is outside the bundled tests.

## Technical references

[Installed versions](https://learn.microsoft.com/en-us/dotnet/core/install/how-to-detect-installed-versions) · [Runtime selection](https://learn.microsoft.com/en-us/dotnet/core/versions/selection) · [Windows installation](https://learn.microsoft.com/en-us/dotnet/core/install/windows)

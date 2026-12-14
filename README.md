# Remediating side-by-side .NET runtimes

![.NET · ASP.NET Core · Intune · PowerShell](diagrams/technologies.svg)

**Enterprise experience** · Runtime engineering · [Implementation](documentation/implementation.md) · [Troubleshooting](documentation/troubleshooting.md) · [Security](documentation/security-considerations.md)

## Project overview

I worked on reducing .NET exposure across Windows endpoints. The inventory included several runtime families, architectures and release lines. I needed a repeatable way to distinguish an applicable patch from a dependency that required an application owner.

### Business problem

The newest runtime on a computer can coexist with a vulnerable release. Removing the older folder without understanding the application dependency could break a desktop client or a hosted service.

### What I did

I compared installed runtimes with Defender findings, used PowerShell remediation through endpoint management and added installer verification. I tracked devices that remained offline or outside the deployment scope separately.

## Results and business impact

My historical tracking moved from exposure across the full tracked group to **about 2.5% of a slightly smaller group**. The denominator changed, so I do not claim a precise count of individually repaired machines. The sample policy freezes a past decision and carries no current compliance guarantee.

> **Evidence note** — The demonstration uses synthetic inputs. Its results are separate from my historical observations above.

## Architecture and workflow

```mermaid
flowchart TD
  A["Shared frameworks"] --> B["Family, release line and architecture"]
  B --> C{"Matching policy?"}
  C -->|No| D["Hold for review"]
  C -->|Yes| E{"Migration required?"}
  E -->|Yes| F["Workload owner test"]
  E -->|No| G["Compare patch level"]
  G --> H["Check package hash and signature"]
  H --> I["Pilot and rescan original path"]
```

The planner stops at a decision. Installer checks are a separate, opt-in operation.

## Implementation

Match each directory to its family, channel and architecture. Keep migrations separate from patch candidates and check installer provenance.

[Read the step-by-step guide](documentation/implementation.md) · [Workflow SVG](diagrams/workflow.svg) · [Decision diagram](diagrams/decision.svg)

### Run the demonstration

From the repository root, use Windows PowerShell 5.1 or PowerShell 7 on Windows. This command reads local examples and requires no tenant credentials.

```powershell
./scripts/Get-RuntimePlan.ps1 | Format-Table -AutoSize
```

![Synthetic PowerShell results for Runtime engineering](screenshots/lab-results.png)

**How to read the result.** The first and fifth rows can coexist. The older x64 directory still needs review. The x86 copy has no matching policy, so the planner leaves it alone.

[Captured JSON](examples/observed.json) · [Standalone HTML report](examples/report.html) · [Test cases](tests/Project.Tests.ps1)

## Scripts and source code

| File | Purpose |
|---|---|
| [Get-RuntimePlan.ps1](scripts/Get-RuntimePlan.ps1) | Produces a decision per inventory row from the supplied policy CSV. |
| [Get-SharedRuntime.ps1](scripts/Get-SharedRuntime.ps1) | Reads standard x64 and x86 shared runtime directories in native Windows x64 PowerShell. |
| [Test-RuntimeInstaller.ps1](scripts/Test-RuntimeInstaller.ps1) | Validates a staged EXE against an independent SHA-512 and Microsoft Authenticode publisher. |
| [Invoke-RuntimePilot.ps1](scripts/Invoke-RuntimePilot.ps1) | Plans an x64 .NET Runtime patch by default. Explicit apply mode verifies a local package before installation. |

<details>
<summary>Verify the example and inspect the workflow</summary>

Run `./tests/Verify.ps1` from the project root with Pester installed. It parses the PowerShell files, compares the demonstration with the captured output and runs the [project tests](tests/Project.Tests.ps1). The [Windows workflow](.github/workflows/checks.yml) supports manual runs and relevant pull requests. It checks both PowerShell hosts and runs PSScriptAnalyzer when available.

Treat any optional connected step in the implementation guide as a separate lab exercise.

</details>

## Challenges and troubleshooting

**New runtime installed but old evidence persists.** Check whether the original family, minor line and architecture still exist. An adjacent directory may be the new version. Verify the exact flagged path and owner after servicing.

[Review the other failure cases and validation steps](documentation/troubleshooting.md)

## Security considerations

**Access.** The planner and standard inventory require read access only. A deployment agent should stage installers in a protected location. Keep approval metadata independent from the executable and recheck immediately before execution.

[Deployment boundaries and rollback](documentation/security-considerations.md)

## What I learned

I learned to ask which runtime family, architecture and release line the application loads. Finding a later .NET version on the same endpoint was never enough to close an older-runtime finding.

### Skills demonstrated

Runtime lifecycle management, inventory normalization, installer trust, PowerShell error handling and dependency assessment.

### Future improvements

I would join inventory to current vendor release metadata through a reviewed policy refresh, then add an application smoke test for every migration exception.

---

[Change log](CHANGELOG.md) · [Portfolio](https://github.com/hitslikeavan/hitslikeavan)

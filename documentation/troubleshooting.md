[← Project overview](../README.md) · [Implementation](implementation.md) · [Security and rollback](security-considerations.md)

# Troubleshooting guide

The newest runtime on a computer can coexist with a vulnerable release. Removing the older folder without understanding the application dependency could break a desktop client or a hosted service.

| Symptom | How I would isolate it | Validation |
|---|---|---|
| New runtime installed but old evidence persists | Check whether the original family, minor line and architecture still exist. An adjacent directory may be the new version. | Verify the exact flagged path and owner after servicing. |
| No matching x86 rule | Do not borrow a native x64 floor without confirming availability and scope. | Approve an explicit row or track an exception. |
| A legacy runtime is still required | Identify the dependent service or desktop application before removal. | Validate a supported application build in isolation. |
| Digest or signer mismatch | Stop before execution. Check the source, approved digest, signature chain and system time. | Only a matching, valid package advances to the pilot. |

## Reproduce the decision

![Annotated synthetic output](../screenshots/lab-results.png)

The first and fifth rows can coexist. The older x64 directory still needs review. The x86 copy has no matching policy, so the planner leaves it alone.

[Inspect the captured rows](../examples/observed.json) · [Open the test cases](../tests/Project.Tests.ps1)

## Historical boundary

My historical tracking moved from exposure across the full tracked group to **about 2.5% of a slightly smaller group**. The denominator changed, so I do not claim a precise count of individually repaired machines. The sample policy freezes a past decision and carries no current compliance guarantee.

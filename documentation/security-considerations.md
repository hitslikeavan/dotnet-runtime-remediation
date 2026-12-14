[← Project overview](../README.md) · [Implementation](implementation.md) · [Troubleshooting](troubleshooting.md)

# Security and rollback

**Access.** The planner and standard inventory require read access only. A deployment agent should stage installers in a protected location. Keep approval metadata independent from the executable and recheck immediately before execution.

**Trust.** The verifier compares SHA-512, Authenticode validity and the publisher organization. It does not determine whether a package applies to the host. Signature checks may contact Windows trust services.

**Rollback.** Freeze rollout if a dependent application fails. Capture before and after inventories, return the test machine to a known working snapshot or use an approved repair package and rerun the application test. Avoid deleting framework folders or assuming the newest major release replaces an older dependency.

## Scope of verification

The bundled test suite uses synthetic inputs and temporary local files. It does not check a live tenant, deploy software or change enterprise settings. The decision table and screenshot were produced for this portfolio. No production export is included.

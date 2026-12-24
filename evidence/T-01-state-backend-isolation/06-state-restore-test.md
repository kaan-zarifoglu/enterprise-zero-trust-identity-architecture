# T-01 - State version restore test, 2026-12-24

**PASS for restoring an older state version to a separate key.** The test used the PIM state (`04-privileged-access.terraform.tfstate`) with the operator's Azure CLI session. The live state was not written.

## Procedure

1. Confirm on the storage account that blob versioning and blob and container soft delete (7 days) are enabled.
2. Copy an older version of the state blob to the test blob `restore-test.tfstate` in the same container.
3. In a temporary copy of Stack 04, initialise the backend with the test key and read the state with `terraform state list` and `terraform state pull`.
4. Delete the test blob and compare the current version of the live blob with the one recorded before the test.

## Observed result

| State | Serial | Resources listed |
| --- | --- | --- |
| Live | 4 | role definition (data), resource group, role management policy, eligible role assignment |
| Restored older version | 3 | role definition (data), resource group, role management policy |

Both states had the same lineage. The restored version shows the point before the eligible assignment was recorded. The current version of the live blob was unchanged after the test, at 14:34 UTC.

## Limitations

- The restored state was read only. No plan or apply ran against it, and the live key was not overwritten.
- Recovery of a soft-deleted blob or container was not tested.
- One state file was tested.
- The test blob was deleted, but two non-current versions of it remain in the private container. The service rejected their removal with the signed-in role.

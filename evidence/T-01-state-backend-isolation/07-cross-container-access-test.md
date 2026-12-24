# T-01 - Cross-container access test, 2026-12-24

**PASS.** A user with `Storage Blob Data Reader` on the identity state container only could list that container and was denied on the Landing Zone state container of the same storage account.

## Procedure

1. Confirm that the pilot user has no role assignment on the storage account or above it.
2. Assign `Storage Blob Data Reader` to the pilot, scoped to the container `tfstate-identity` (14:40 UTC).
3. Sign in with Azure CLI as the pilot in a separate configuration directory and list the blobs in `tfstate-identity` and in `tfstate` with `--auth-mode login`.
4. Remove the assignment and read back the pilot's assignments (14:44 UTC).

## Observed result

| Check | Result |
| --- | --- |
| List `tfstate-identity` | Nine state blob names returned |
| List `tfstate` | Denied: required permissions missing |
| Assignments after removal | None in the subscription |

![Pilot session: identity container listed, Landing Zone container denied](07-cross-container-access-test.png)

Account domain and storage account name are redacted.

## Limitations

- The test covers a principal whose only assignment is on one container. It does not isolate the lab operator, who holds roles on both containers and broader roles above them.
- Only listing was tested. Read and write of individual blobs were not attempted.
- Access to `tfstate-identity` includes the ability to download its state files, which can contain sensitive values.

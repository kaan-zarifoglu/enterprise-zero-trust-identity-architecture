# T-01 - State backend boundary

**Status:** Bootstrap deployed; configuration validation, resource checks and idempotency passed. An older state version was restored to a test key. A container-scoped test user was denied on the Landing Zone container; the operator account is not isolated.

| Check | Result | Evidence |
| --- | --- | --- |
| Bootstrap plan | 2 additions, 0 changes, 0 deletions (operator-provided) | [01](01-bootstrap-plan.txt) |
| Bootstrap deployment | 2 additions, 0 changes, 0 deletions (operator-provided) | [02](02-bootstrap-apply.txt) |
| New and existing container presence | Passed, live Azure metadata; portal screenshot shows both state containers are private | [03 metadata](03-state-boundary-verification.txt), [03 screenshot](03-private-state-container.png) |
| New container role scope and authenticated principal | Passed, local Terraform state and operator-provided portal screenshot (This resource) | [04 state](04-container-scoped-rbac.txt), [04 screenshot](04-container-scoped-rbac.png) |
| Terraform validation | Passed | [04](04-container-scoped-rbac.txt) |
| Repeat plan / no-change outcome | Passed, detailed exit code 0 (operator-provided) | [05](05-idempotency-check.txt) |
| Restore of an older state version to a separate key | Passed, 2026-12-24 | [06](06-state-restore-test.md) |
| Cross-container denial for a container-scoped test user | Passed, 2026-12-24 | [07](07-cross-container-access-test.md) |

## Limitations and follow-up

- The state writer is the same authorised lab user as the existing environment. Container-scoped assignment does not establish identity-level isolation where broader existing assignments apply.
- The IAM screenshot also displays a tenant-level elevated-access warning. Review elevated/root-scope access separately and remove unnecessary assignments after confirming administrative access and recovery arrangements. The screenshot does not establish which user is elevated. Follow-up 2026-12-24: the lab operator holds this access and keeps it as an accepted choice for this private lab.
- No soft-delete recovery, operational backend initialisation, or independent live RBAC API readback is claimed.
- Raw state and sensitive resource and identity identifiers are excluded. The operator-redacted screenshots retain the portfolio owner's display name.

# 01 - Identity Foundation

**Status:** Four Entra security groups deployed according to the operator (4 added, 0 changed, 0 destroyed). Portal screenshots verify properties, single user ownership and empty direct membership. A repeat plan refreshed all four managed groups and reported no changes with detailed exit code 0. See [T-02](../../../evidence/T-02-identity-foundation/README.md).

## Scope

Create a small set of non-role-assignable, assigned-membership security groups for the fictional enterprise and its controlled lab pilot. Do not assign any Azure RBAC roles, directory roles, licences, Conditional Access policy or external permissions in this initial task.

The groups provide future policy targets and governance boundaries. Group creation alone does not enforce Zero Trust. The existing tenant and Landing Zone groups remain outside this root's ownership.

## State and authentication

- Remote state container: tfstate-identity
- State key: 01-identity-foundation.terraform.tfstate
- Authenticate locally through the approved lab Azure CLI session and Microsoft Entra ID.
- Copy backend.hcl.example to the ignored backend.hcl and terraform.tfvars.example to the ignored terraform.tfvars. Actual tenant, subscription and account values remain private.

Initialise only after the bootstrap no-change check is verified and the approved lab user can access the new state container.

## Implementation

The azuread_group.security_groups resource in groups.tf uses for_each over the stable input map keys. Ownership is explicit, membership is managed as empty, security is enabled, mail is disabled, and Entra role assignability is disabled. Duplicate-name checking is enabled. No role assignments are declared in this root. The security_groups output exposes object_id and display_name for each stable group key.

## Output contract

`security_groups` exposes an object keyed by `employees`, `it_operators`, `ca_pilot` and `external_collaboration`. Each value contains `object_id` and `display_name`, derived from the managed resources. The ID is intended for future resource references; the name supports human review.

The output configuration was added after the initial deployment verification. The operator reported an output-only plan, successful apply and repeat plan exit code 0. A subsequent read-only terraform output check independently confirmed the persisted contract: all four expected keys, matching display names and GUID-shaped object IDs. This readback does not independently verify the reported post-output plan. Screenshot 13 is retained as historical evidence of the original deployment idempotency; no replacement screenshot was supplied for the output update.

Within this root, reference resources directly, for example `azuread_group.security_groups["ca_pilot"].object_id`. Other roots do not receive outputs automatically; cross-root consumption requires a separately designed integration.

Object IDs are identifiers rather than credentials. Redact their actual values from public evidence. Do not expose the complete resource objects as outputs.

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

The azuread_group.security_groups resource in groups.tf uses for_each over the stable input map keys. Ownership is explicit, membership is managed as empty, security is enabled, mail is disabled, and Entra role assignability is disabled. Duplicate-name checking is enabled. No role assignments are declared in this root. Outputs remain reserved for a later implementation step.

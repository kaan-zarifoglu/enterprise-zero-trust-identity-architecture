# 01 - Identity Foundation

**Status:** Four population security groups and a cloud-only pilot user have been deployed and verified within the documented scopes. See [T-02](../../../evidence/T-02-identity-foundation/README.md) and [T-03](../../../evidence/T-03-pilot-identity-readiness/README.md). Dedicated group-based P2 licensing, pilot inheritance and final no-change plan with exit code 0 are verified; see [T-04](../../../evidence/T-04-group-based-licensing/README.md).

## Scope

Manage non-role-assignable population groups and a dedicated pilot identity. Extend the root with a dedicated entitlement group and group-based P2 licensing in reviewed stages. No Azure RBAC, directory-role or Conditional Access policy changes are part of this licensing task.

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

## Group-based licensing

azuread_group.license_entra_p2 in license_groups.tf manages grp-zt-license-entra-p2 with exactly the pilot as a direct member. azuread_group_license.entra_p2 in licensing.tf assigns the product selected by var.entra_p2_sku_id. The SKU was resolved through Microsoft Graph into ignored local configuration. No direct user licence assignment is declared.

Graph verifies the group-sourced Active P2 assignment, no direct P2 assignment and successful relevant P1/P2 service plans. The final [T-04 report](../../../evidence/T-04-group-based-licensing/08-group-licensing-idempotency.txt) records seven refreshed resources, no changes and exit code 0. The pilot was subsequently enabled, registered Microsoft Authenticator and completed a sign-in without TAP. The refreshed post-activation plan reported zero changes and exit code 0. See [T-05](../../../evidence/T-05-pilot-authentication-onboarding/README.md) for the onboarding evidence. MFA enforcement remains a separate test.

The security_groups output still exposes only the four population groups. Use the licensing group resource directly inside this root; a dedicated exported licensing interface can be added when a consumer requires it.

For post-deployment checks, run scripts/Invoke-IdentityIdempotencyCheck.ps1 as documented in [scripts](../../../scripts/README.md). It generates sanitised text evidence without manual screenshot redaction. The same pilot initial password is entered privately; it remains in existing Terraform state under the lab design.

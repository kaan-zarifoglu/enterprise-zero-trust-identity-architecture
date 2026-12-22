# T-04 - Group-Based Licensing

**Status: PASS for the documented licensing controls.** The dedicated group, P2 assignment, direct pilot membership, inherited P2 provisioning and final Terraform idempotency are verified. The pilot remains disabled. Authentication onboarding, Conditional Access applicability and sign-in readiness remain outside this acceptance.

## Design

The dedicated assigned-membership security group grp-zt-license-entra-p2 controls Microsoft Entra ID P2 entitlement. Population groups, Conditional Access targets, administrative roles and licence entitlements have separate purposes and membership lifecycles. The operator selected group-based licensing before implementing or deploying the initially proposed direct user licence assignment.

The pilot is a direct member. Nested groups do not provide group-based licence inheritance. Entra performs member licence provisioning asynchronously; a successful group-licence apply alone does not establish a licensed user.

## Terraform ownership

- azuread_group.license_entra_p2 in license_groups.tf manages the group, explicit owner and complete direct members collection. Do not mix azuread_group_member with that members argument.
- azuread_group_license.entra_p2 in licensing.tf manages the P2 product on the group using var.entra_p2_sku_id with no disabled plans.
- azuread_user.pilot_employee remains account_enabled = false. No direct user licence resource is declared.
- The four population-group Terraform addresses and security_groups output contract remain separate from this licensing group.
- Membership changes allocate entitlements. Limit ownership to authorised licence administrators and use reviewed changes. Owners are not automatically group members.
- The licence group is not used as a Conditional Access target or assigned an administrative role by this root.

## Acceptance criteria and actual results

| Test ID | Objective and procedure | Expected result | Actual result and evidence | Status |
| --- | --- | --- | --- | --- |
| T-04.1 | Inspect group properties, owner and initial members. | Correct name/description; Security; Assigned; mail disabled; no Entra role assignability; intended owner; initially empty. | Graph confirms properties and owner matching by object ID; screenshots 01-03 corroborate the empty initial stage. See 00. | PASS |
| T-04.2 | Read group assignedLicenses and selected product SKU. | One approved P2 product with intended plans. | Graph confirms AAD_PREMIUM_P2 and zero disabled plans; screenshot 05 shows Active and 4/4 enabled services. See 05a. | PASS |
| T-04.3 | Read direct members and compare the principal locally. | Exactly the intended pilot. | Graph confirms one direct member matching the pilot by object ID. See 07a. | PASS |
| T-04.4 | Read user licenseAssignmentStates and licenseDetails. | Licensing group identified as source, active P2 with no error, relevant plans provisioned and no unintended direct assignment. | One group-sourced Active P2 state; error marker None; no direct P2 state; AAD_PREMIUM and AAD_PREMIUM_P2 provisioning Success. See 07a. | PASS |
| T-04.5 | Repeat a normal refreshed plan after deployed stages. | No changes and detailed exit code 0. | Stage one: screenshot 04. Stage two: screenshot 05b shows No changes; exit 0 is operator-reported because the image crop omits that line. Final membership stage: helper report 08 records exit 0, seven refresh completions, zero changes/imports, zero diagnostics and unparsed events, Result PASS. | PASS |

## Evidence index

| File | Observed scope |
| --- | --- |
| [00-license-group-readback.txt](00-license-group-readback.txt) | Sanitised Graph readback of group properties, owner and initial empty membership. |
| [01-license-group-properties.png](01-license-group-properties.png) | Correct name/description, Security, Assigned and role assignability No; Object ID redacted. |
| [02-license-group-owners.png](02-license-group-owners.png) | One expected lab user owner; immutable identity matching is supported by file 00. |
| [03-license-group-initial-members.png](03-license-group-initial-members.png) | Zero direct members at the initial stage; historical baseline. |
| [04-license-group-idempotency.png](04-license-group-idempotency.png) | Group-creation repeat plan and exit code 0. |
| [05-group-p2-license.png](05-group-p2-license.png) | Group P2 product Active with 4/4 enabled services. |
| [05a-group-p2-license-readback.txt](05a-group-p2-license-readback.txt) | Group-level P2 assignment; group still empty and pilot unlicensed at that checkpoint. |
| [05b-group-p2-license-idempotency.png](05b-group-p2-license-idempotency.png) | Group-licence repeat plan No changes; final exit line cropped. |
| [05c-stage-two-evidence-review.txt](05c-stage-two-evidence-review.txt) | Distinguishes visible no-change evidence from the operator-reported exit 0. |
| [06a-pilot-membership-preflight.txt](06a-pilot-membership-preflight.txt) | Pre-membership capacity, group associations and scoped access review. |
| [07a-pilot-inherited-p2-readback.txt](07a-pilot-inherited-p2-readback.txt) | Exact pilot membership, group-source match, Active P2 and successful relevant plans; account disabled. |
| [08-group-licensing-idempotency.txt](08-group-licensing-idempotency.txt) | Final sanitised JSON-UI plan evidence, Terraform 1.14.4, exit 0, zero changes, Result PASS. |

Portal captures 06-license-group-pilot-membership.png and 07-pilot-inherited-p2-license.png may supplement the Graph evidence but are not required to repeat checks already supported by 07a. The final 08 text report replaces the previously planned PNG. Earlier screenshots remain historical evidence and are not overwritten.

## Verification method and provenance

The operator wrote resource blocks and ran plan/apply. Apply outcomes are operator-reported; scoped live Microsoft Graph queries independently verify group and user properties. Actual tenant, principal and product IDs were used locally for comparisons and omitted from public readback files.

The operator ran scripts/Invoke-IdentityIdempotencyCheck.ps1 with the private initial password. It executes terraform plan -json -input=false -detailed-exitcode -no-color with default refresh and records an allowlist of counts/status fields. Raw stdout/stderr are held in memory and not published. Child CLI override flags and debug logs are disabled. The reviewed final report is recorded at 2026-12-22 14:57:04 UTC. A later deployment requires a new report; existing reports are preserved using UTC filename suffixes.

## Scope and limitations

- No sign-in test or account activation has occurred. One enabled All users Conditional Access policy was observed; its full conditions, exclusions and onboarding impact remain a pre-activation task.
- The preflight found no group app-role or direct Entra role assignments, no parent groups and no active Azure RBAC grants for this group in the five visible enabled lab subscriptions. This is not a tenant-wide effective-access or PIM audit.
- The pilot password remains in Terraform state and historical state versions under the lab credential design. Backend encryption does not conceal it from authorised state readers. The sanitised helper does not change credential storage.
- The helper report is a normal speculative plan outcome for this root at execution time. It does not prove unrelated stack correctness, licence removal behaviour or effective access.
- Membership removal/licence revocation, exhaustion handling and production operational monitoring have not been tested. Another assignment path could retain a user's entitlement after removal from this group.
- The API returned the literal error marker None for the Active assignment. It is recorded explicitly; the first null-only interpretation was corrected after reading the actual marker. Group-source matching and relevant service-plan provisioning were independently confirmed.
- Redact actual tenant, subscription, object and client IDs and personal UPNs. Do not publish credentials, state, binary plans or local input/backend files.

## References

- https://registry.terraform.io/providers/hashicorp/azuread/3.10.0/docs/resources/group
- https://github.com/hashicorp/terraform-provider-azuread/blob/v3.10.0/docs/resources/group_license.md
- https://learn.microsoft.com/en-us/entra/identity/users/licensing-groups-assign
- https://learn.microsoft.com/en-us/graph/api/resources/licenseassignmentstate?view=graph-rest-1.0
- https://developer.hashicorp.com/terraform/internals/machine-readable-ui

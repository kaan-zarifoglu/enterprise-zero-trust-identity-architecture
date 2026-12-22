# T-02 - Identity Foundation

**Status:** Group properties, single-owner presence and empty direct membership verified from operator-provided portal screenshots. Apply succeeded according to the operator (4 additions, 0 changes, 0 deletions). Idempotency verified: the updated screenshot 13 shows terraform plan -detailed-exitcode, refresh of all four managed groups, the no-change message and immediately captured exit code 0.

## Control objective

Verify that the four intended Entra security groups exist with the approved configuration, explicit ownership and empty membership, and that a repeat Terraform plan reports no changes.

## Scope

- Terraform root: `terraform/stacks/01-identity-foundation`
- Resource: `azuread_group.security_groups`
- Existing Landing Zone groups remain outside this root's ownership.

## Test procedures and acceptance criteria

| Test ID | Control objective | Test procedure | Expected result | Actual result | Status |
| --- | --- | --- | --- | --- | --- |
| T-02.1 | Approved group configuration | Inspect Overview and Properties for all four groups; compare names and descriptions with the input map. | Correct names and descriptions; Security type; Assigned membership; Entra role assignability disabled. | Screenshots 01-04 show the expected names and descriptions, Security type, Assigned membership and role assignability No. | PASS |
| T-02.2 | Explicit accountable ownership | Inspect Owners for each group; verify single user ownership and expected display name. Record the identity-matching limitation below. | One user owner with the expected lab administrator display name in each group. | Screenshots 05-08 show exactly one user owner with the expected display name; email is redacted. Immutable identity matching was not independently verified. | PASS |
| T-02.3 | Empty initial membership | Inspect Members for each group. | Zero direct members in every group. | Screenshots 09-12 show the Direct members tab, an empty search field and 0 group members found for all four groups. | PASS |
| T-02.4 | Terraform idempotency | Run the commands below from the unchanged identity foundation root. | No changes and detailed exit code 0. | Updated screenshot 13 shows the plan invocation, refresh of all four managed groups, No changes and immediately captured exit code 0. | PASS |

## Screenshot capture checklist

Open Microsoft Entra admin center > Identity > Groups > All groups. Select the corresponding group for each screenshot. Keep the group name and relevant properties or counts visible.

| Filename | Group | Required view and visible evidence |
| --- | --- | --- |
| [01-employees-properties.png](01-employees-properties.png) | `grp-zt-employees` | Overview / Properties: name, description, Security, Assigned, role assignability No. |
| [02-it-operators-properties.png](02-it-operators-properties.png) | `grp-zt-it-operators` | Same properties. |
| [03-ca-pilot-properties.png](03-ca-pilot-properties.png) | `grp-zt-ca-pilot` | Same properties. |
| [04-external-collaboration-properties.png](04-external-collaboration-properties.png) | `grp-zt-external-collaboration` | Same properties. |
| [05-employees-owners.png](05-employees-owners.png) | `grp-zt-employees` | Owners: exactly the intended lab owner. |
| [06-it-operators-owners.png](06-it-operators-owners.png) | `grp-zt-it-operators` | Same ownership check. |
| [07-ca-pilot-owners.png](07-ca-pilot-owners.png) | `grp-zt-ca-pilot` | Same ownership check. |
| [08-external-collaboration-owners.png](08-external-collaboration-owners.png) | `grp-zt-external-collaboration` | Same ownership check. |
| [09-employees-members.png](09-employees-members.png) | `grp-zt-employees` | Members: empty list / zero members. |
| [10-it-operators-members.png](10-it-operators-members.png) | `grp-zt-it-operators` | Same empty-membership check. |
| [11-ca-pilot-members.png](11-ca-pilot-members.png) | `grp-zt-ca-pilot` | Same empty-membership check. |
| [12-external-collaboration-members.png](12-external-collaboration-members.png) | `grp-zt-external-collaboration` | Same empty-membership check. |
| [13-idempotency-check.png](13-idempotency-check.png) | All four managed groups | Terminal: Terraform no-change message and captured exit code 0 together. |

If a property is not visible in one view, add a supplementary image such as `01b-employees-properties.png`. Do not infer a passed check from an absent field. All 13 screenshot files are present and were visually reviewed. Screenshots 01-12 support the portal checks. Updated screenshot 13 supports the completed idempotency check with the plan invocation, no-change message and immediately captured exit code together.

## Idempotency procedure

Run in the identity foundation root after deployment without changing configuration:

```powershell
terraform plan -detailed-exitcode
$idempotencyExitCode = $LASTEXITCODE
Write-Output "Idempotency exit code: $idempotencyExitCode"
```

Capture the exit code immediately after Terraform. Exit code 0 means no changes, 1 means an error, and 2 means changes are planned. Investigate any nonzero result before another apply. Do not disable refresh for this check.

## Evidence review

- Properties match the four default descriptions in variables.tf. Object IDs are visibly redacted in screenshots 01-04.
- Screenshots 05-08 retain the portfolio owner display name and redact email addresses. Display names alone do not prove immutable identity; no independent owner object-ID comparison is claimed.
- Updated screenshot 13 includes the full plan context and exit code 0. Identity and group IDs are visibly redacted. State lock acquisition and release are also visible; this does not establish backend recovery or cross-container access isolation.

## Output update follow-up

After the initial screenshot-backed deployment verification, the security_groups output was added with object_id and display_name for each stable group key.

- The operator reported a plan containing only output changes, a successful apply and a subsequent idempotency exit code of 0.
- A read-only terraform output check independently confirmed that the persisted output contains exactly the four expected keys, matching display names and GUID-shaped object IDs. Actual IDs were not included in the verification summary.
- Terraform formatting and configuration validation passed for the output addition.
- Screenshot 13 remains the original deployment evidence and was not replaced. No screenshot or raw plan output for the later idempotency run was supplied; the post-output idempotency result is operator-reported, not independently plan-verified.

## Evidence sanitisation

- Redact tenant, subscription, object and client IDs and personal email addresses / UPNs before placing screenshots here.
- If redacting the owner's display name, use a consistent `[LAB ADMIN]` label. Verify the real identity locally before redaction; public evidence then has reduced identity-verification detail.
- Preserve group names, property values, counts and relevant command results.
- Do not commit credentials, raw Terraform state, saved binary plans or local backend / variable files.

## Limitations

- Group creation alone does not enforce Zero Trust, separation of duties or effective access isolation.
- Non-role-assignable groups can still receive Azure RBAC assignments; this property concerns Entra directory roles.
- Empty membership and correct properties do not prove absence of all external access grants.
- This check does not validate Conditional Access, PIM, Access Reviews, backup recovery or existing Landing Zone resource drift.
- Terraform idempotency applies only to resources managed by this root at the time of the test.
- No control will be marked PASS until its actual result and supporting evidence have been reviewed.

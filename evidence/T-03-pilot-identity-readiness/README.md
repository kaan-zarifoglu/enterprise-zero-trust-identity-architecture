# T-03 - Pilot Identity Readiness

**Status:** Dedicated new pilot account selected as the design approach. The operator implemented azuread_user.pilot_employee; code review, formatting and configuration validation passed. The operator reported a successful apply (1 added, 0 changed, 0 destroyed). Independent Graph readback confirms the disabled Member account and initial properties. Screenshots 01, 04, 05 and 06 were reviewed; screenshot 06 verifies idempotency. Entra active and eligible role screenshots and scoped direct Azure RBAC / eligibility checks are complete. Scoped PIM group review is complete through portal evidence; Per-user P2 licensing was subsequently verified in T-04; policy and authentication readiness remain open.

## Objective and proposed design

Create and validate a dedicated standard cloud-only lab identity for future employee and Conditional Access pilot tests. Keep routine pilot sign-in separate from deployment administration and emergency access. The operator explicitly chose a new dedicated pilot identity. Existing Project 01 accounts remain unchanged.

Proposed future membership is grp-zt-employees and grp-zt-ca-pilot only, subject to identity review. Do not enrol deployment administrators or emergency access accounts in the pilot. Review existing policy targeting before changing membership.

The current groups manage members explicitly through azuread_group.security_groups. Future membership must use that ownership model; do not introduce azuread_group_member for the same groups while their members property is managed.

## Current practical task

Implement azuread_user.pilot_employee in users.tf with display name ZT Pilot Employee 01 and UPN zt-pilot-01@<verified-managed-domain>. Create it disabled initially (account_enabled = false), require password change at next sign-in, and use the prepared pilot variables. Do not assign membership, licences or roles in this task.

Before enabling the account in a separate reviewed step, inspect existing policy targeting (including policies targeting all users), verify authentication onboarding and sign-in readiness, and review actual per-user licensing. Tenant availability alone does not establish a pilot licence assignment.

## Password handling decision

The installed AzureAD 3.10.0 user schema supports sensitive password, but no write-only password argument. Supply a unique initial value privately at runtime through var.pilot_initial_password. Do not put it in source, screenshots, command arguments or committed files. The value is persisted in Terraform state and can also be present in saved plans. Sensitive marking only redacts normal CLI output; backend encryption does not conceal it from authorised state readers. The existing lab backend does not demonstrate identity-level access isolation from Project 01.

Changing the password at first sign-in does not remove its initial value from Terraform state, historical state versions or saved plans. Review state access and retention before deployment. Production onboarding should use a separately designed lifecycle and credential provisioning process.

## Acceptance criteria

| Test ID | Control objective | Procedure | Expected result | Actual result | Status |
| --- | --- | --- | --- | --- | --- |
| T-03.1 | Dedicated standard identity | Review account properties and intended use. | Initially disabled cloud-only Member account, controlled by the operator, separate from deployment and emergency access. Enable only in a subsequent reviewed step. | Live Graph readback: expected display name, accountEnabled false, userType Member, onPremisesSyncEnabled null. See 00-live-account-readback.txt. Sign-in remains untested while disabled. | PASS |
| T-03.2 | Understand effective privileges | Review active and eligible Entra roles, group-derived privileges and known Azure RBAC assignments. | No administrative role or unexplained privileged access; document any ordinary resource access and review its impact. | Entra active and eligible tabs show No results (screenshots 02-03). Direct active Azure RBAC and direct Azure eligibility instances: 0 across five visible enabled lab subscriptions. PIM group API access remains blocked, but screenshot 09 identifies one visible PIM-enabled group and screenshots 10-11 show no matching active or eligible rows for the full pilot display name across the unfiltered Role column. Scope and screenshot limitations are recorded below. | PASS |
| T-03.3 | Per-user licensing readiness | Review assigned licences and enabled service plans against the intended future policy. | Required licence assigned to the actual pilot user; tenant availability alone is insufficient. No purchase or reassignment without review. | Screenshot 05 is the historical unlicensed baseline. Subsequent T-04 Graph readback verifies group-inherited Active P2 with relevant P1/P2 plans provisioned. Licensing for additional future capabilities requires separate review. | PASS |
| T-03.4 | Safe enrolment readiness | Review existing policies and groups that could affect the candidate and proposed pilot groups; check authentication readiness. | Existing targeting understood; future membership does not create unreviewed sign-in or access impact. | Pending review. | NOT TESTED |
| T-03.5 | Post-deployment idempotency | Run terraform plan -input=false -detailed-exitcode with the same privately supplied initial password; immediately capture the exit code. | No changes and exit code 0, including refresh of the user and four groups. | Screenshot 06 shows the exact plan flags, refresh of the user and four groups, No changes, and immediately captured exit code 0. | PASS |

## Evidence capture plan

Capture screenshots after deploying the disabled pilot account. Redact tenant, subscription, object and client IDs and personal UPNs. Keep status, type, counts, role names and licence/service-plan results visible.

| Planned filename | Capture |
| --- | --- |
| 01-pilot-account-properties.png | Candidate account type, account enabled status and source / synchronisation status. |
| 02-pilot-active-directory-roles.png | Active Entra roles for the candidate; preserve the full relevant scope and filter context. |
| 03-pilot-eligible-directory-roles.png | PIM eligible Entra assignments for the candidate, if available. |
| 04-pilot-group-memberships.png | Existing group memberships; investigate role-assignable groups separately. |
| 05-pilot-license-readiness.png | Current user licence assignments (currently none); later licensing readiness must be tested separately. |
| 06-pilot-idempotency-check.png | Terminal showing plan invocation, user/group refresh, No changes and immediately captured exit code 0 together. |

Screenshots 01, 04, 05 and 06 have been collected and visually reviewed. Screenshot 01 shows the Member account, Account enabled No and usage location Germany; sync status is supported by the separate Graph readback. Screenshot 04 shows an empty group list, screenshot 05 no licence assignments, and screenshot 06 the complete idempotency run. Screenshots 02 and 03 have now been reviewed: Active assignments and Eligible assignments each show No results for the intended pilot user with an empty role-search field. Record Azure RBAC and policy-targeting review findings separately with their actual scope and limitations; the screenshots above alone do not prove complete effective access.

## References

- https://learn.microsoft.com/en-us/entra/role-based-access-control/security-planning
- https://learn.microsoft.com/en-us/entra/identity/conditional-access/plan-conditional-access

## Pre-plan code review

- Resource arguments match the disabled cloud-only pilot design, with a private sensitive initial password input, forced password change and strong password policy retained.
- Authenticated tenant matched the local tenant configuration. The verified managed initial domain was resolved through Microsoft Graph and replaced a placeholder only in the ignored local terraform.tfvars.
- Microsoft Graph returned no existing user for the intended pilot UPN at review time. This does not reserve the UPN or check deleted-user conflicts.
- No initial password assignment was found in the local terraform.tfvars at review time. Never include a password literal in source or plan arguments.
- Terraform formatting and configuration validation passed. Plan and apply remain operator-run steps; no new account deployment or password submission was performed by the assistant.

## Post-deployment readback

The assistant performed scoped read-only Microsoft Graph queries in the configured tenant. See [00-live-account-readback.txt](00-live-account-readback.txt) for the sanitised summary. The account is disabled, type Member, not currently synchronised, has usage location DE, and requires password change at next sign-in. It has zero direct group memberships and zero assigned licences. The memberOf endpoint returned no directory role objects; this is not a complete active/eligible role or Azure RBAC audit. passwordPolicies returned null; this is not an independent positive password-strength test.

The reported apply result is operator-provided. No password value or raw state was read for this verification. Keep the account disabled until the separate readiness review is complete. The new idempotency screenshot belongs in T-03; retain the historical T-02 screenshot.

## Role review continuation

See [07-pilot-role-review.txt](07-pilot-role-review.txt) for the sanitised partial Graph review. The eligibility endpoint returned HTTP 403 PermissionScopeNotGranted. Directory administrator roles do not automatically add the required delegated scopes to the Azure CLI token. This error is not an empty eligibility result.

The pilot user Assigned roles views have now been inspected through screenshots 02 and 03. Both Active assignments and Eligible assignments show No results. The historical API limitation remains recorded; the portal supplies the eligible-role evidence. Current group membership does not establish absence of PIM-eligible group membership or ownership. See the continuation below.

## PIM Groups and Azure RBAC continuation

See [08-pilot-pim-and-rbac-review.txt](08-pilot-pim-and-rbac-review.txt) for the sanitised findings, query methods and scope limitations.

| Subcheck | Actual result | Status |
| --- | --- | --- |
| Active and eligible Entra directory role views | Screenshots 02 and 03 each show No results. | PASS |
| Direct active Azure RBAC in five visible enabled lab subscriptions | Zero returned per subscription, including child and inherited scopes. | PASS |
| Direct Azure role eligibility instances at/above/below those subscription scopes | Zero returned per subscription; successful non-paginated responses. | PASS |
| Active and eligible PIM group Member / Owner assignments in the visible PIM-enabled inventory | Screenshot 09 shows Test-Finance-Group only; replacement screenshots 10-11 show the full pilot display-name search and no visible rows, with Member and Owner not separately filtered. Empty-result text is cropped. | PASS |

These scoped results do not establish absence of every possible permission in the tenant. T-03.2 is PASS for the documented portal inventory and five visible enabled lab subscriptions; no tenant-wide effective-access assertion is made.

## Completed scoped PIM group review

- [09-pim-groups-inventory.png](09-pim-groups-inventory.png): Show only PIM enabled groups is enabled, search empty, Group type All. One group is visible: Test-Finance-Group.
- [10-pim-group-test-finance-group-active.png](10-pim-group-test-finance-group-active.png): Active Assignments selected, full search ZT Pilot Employee 01, no visible assignment rows; no Member-only or Owner-only filter is visible.
- [11-pim-group-test-finance-group-eligible.png](11-pim-group-test-finance-group-eligible.png): Eligible Assignments selected, same full search and no visible assignment rows.
- The operator also reported no matches in both tabs. The screenshots crop the right-hand empty-result message; they establish the displayed filtered tables, not an independently queried full API inventory. Search uses the display name rather than an immutable principal ID. These limitations are retained with the scoped PASS result.
- The earlier CLI scope failures remain historical API limitations; they were not interpreted as zero assignments. No assignments were added or activated.

## Licence capacity decision - pending

See [12-license-capacity-review.txt](12-license-capacity-review.txt). The live inventory shows AAD_PREMIUM_P2 enabled 2 / consumed 2 and Microsoft_Entra_Suite enabled 25 / consumed 2. INTUNE_A is suspended. No spare P1/P2 base entitlement was identified among the returned subscribed SKUs.

Microsoft Entra Suite requires Microsoft Entra ID P1 or a package that includes P1. Spare Suite seats do not by themselves establish that the currently unlicensed pilot meets that prerequisite. Licence inventory is not evidence that a subscription is a trial or that assigning a seat is free of all contractual costs.

Do not remove existing users' P2 assignments, start a trial, purchase licences or assign Suite as a substitute for the missing base entitlement without an explicit decision. Per-user licensing readiness remains NOT TESTED. The next planning step is to review the two existing P2 allocations for a genuinely unused lab allocation, or continue policy design while keeping premium tests and user activation pending.

Reference: https://learn.microsoft.com/en-us/entra/fundamentals/licensing

## Licence architecture decision

The operator chose group-based licensing before implementing or deploying the proposed direct user assignment. The dedicated group grp-zt-license-entra-p2 will own the P2 entitlement; pilot membership will be reviewed separately. No direct azuread_user_license resource is intended.

The free P2 seat remains the latest observed capacity from [13-p2-capacity-available.txt](13-p2-capacity-available.txt). The SKU input was renamed from pilot_p2_sku_id to entra_p2_sku_id in support files and ignored local inputs. Historical capacity records retain the original input name used at capture time.

Implementation steps, membership ownership and new screenshot names are tracked in [T-04](../T-04-group-based-licensing/README.md). Preserve T-03 evidence as the pilot baseline; licence provisioning and policy readiness remain unverified.

## Current readiness checkpoint

T-04 licensing controls and final idempotency are accepted. The pilot remains disabled. Historical unlicensed screenshots and capacity records are retained; they describe earlier checkpoints. T-03.4 remains NOT TESTED until applicable policies and authentication onboarding have been reviewed. See [T-04](../T-04-group-based-licensing/README.md).

# T-06 - Pilot MFA Enforcement

The objective is to verify that a dedicated Conditional Access policy requires MFA for one pilot identity accessing a selected lab application. The pilot has active Entra ID P2 and registered Microsoft Authenticator. The T-05 follow-up sign-in did not prompt for a push, so enforcement of a dedicated policy remains to be demonstrated.

| Test | Expected evidence | Status |
| --- | --- | --- |
| T-06.1 Pilot group preflight | Graph in the configured tenant returned zero direct members, transitive parent groups and app-role assignments for grp-zt-ca-pilot. Zero Conditional Access policies explicitly include or exclude this group. The pilot is enabled, type Member, and has the P2 SKU. The Azure RBAC read returned zero active assignments to the group across the five visible enabled lab subscriptions, including child and inherited scopes. These checks cover the listed scopes and relationships. | PASS |
| T-06.2 Controlled enrolment | One in-place Terraform membership update. Readback confirms the intended direct member. The operator reported a successful apply. Graph matched the single direct member to the intended pilot by object ID. The pilot is enabled and retains P2. The repeat plan in report 01 confirms zero changes and exit code 0. | PASS |
| T-06.3 Policy evaluation | A Report-only policy targets the dedicated group and one approved lab application. Confirm pilot and out-of-scope scenarios with What If and actual sign-in evidence. | NOT TESTED |
| T-06.4 Enforcement and rollback | After review of the recovery path, enable the pilot policy and verify its individual result and MFA details in a fresh sign-in event. Verify the out-of-scope case and document the Report-only rollback. | NOT TESTED |

## First Terraform change

In groups.tf, keep membership management on azuread_group.security_groups. Use the existing ca_pilot key to set exactly the managed pilot user's object ID for that instance and retain the empty member sets for the other three instances. The expected plan changes only members for azuread_group.security_groups["ca_pilot"] in place. Review the plan before apply.

## Policy design checkpoint

Select a lab application available to the pilot where an existing MFA requirement will not obscure attribution. Verify administrative and emergency identities remain outside the scope. Prepare a dedicated Report-only policy after enrolment. Assess which policy applied and how MFA was satisfied from the sign-in record. A push prompt alone is insufficient proof, and a valid MFA claim may already satisfy the grant.

## Membership deployment checkpoint

The post-apply Graph readback confirmed one direct member of grp-zt-ca-pilot, the intended pilot. The pilot is enabled and has the P2 SKU. Identifiers were compared locally. No new MFA policy has been applied.

Run the sanitised repeat-plan helper from the identity foundation root with the original Terraform password input:

```powershell
& ..\..\..\scripts\Invoke-IdentityIdempotencyCheck.ps1 -EvidenceFolder T-06-pilot-mfa -ReportName 01-ca-pilot-membership-idempotency.txt
```

Record zero planned changes and exit code 0. For the next policy step, use a dedicated lab application or one already available to the pilot where an existing MFA requirement does not obscure attribution. Azure management and admin portals can have Microsoft-mandated MFA independently of the new Conditional Access policy.

## Membership evidence and application selection

The operator-run [membership idempotency report](01-ca-pilot-membership-idempotency.txt) shows Terraform exit code 0, seven refresh completions, no changes or imports, no diagnostics and no unparsed events.

A read-only Graph inventory returned zero app-role assignments for the pilot and zero across both of its current transitive groups. These checks cover app-role assignments. Some applications allow sign-in without explicit assignment.

If no existing lab app is already approved for this scenario, use a dedicated single-tenant interactive Entra web application for the pilot. Establish a successful baseline sign-in for the pilot and confirm the token's resource appears in the sign-in log and the Conditional Access resource selector. Use an approved test identity outside the CA group for the negative What If scenario. Keep any application credentials in local private configuration. Browser sign-in validation must use a supported identity library and record only the policy decision and authentication method in public evidence.

Reference: https://learn.microsoft.com/en-us/entra/identity/conditional-access/plan-conditional-access

## Dedicated lab application

The pilot uses a local ASP.NET Core web application registered as app-zt-mfa-pilot-lab in the existing lab tenant. The registration is single-tenant. Its explicit owner is the lab deployment identity. The Web redirect URI is https://localhost:5001/signin-oidc. Microsoft.Identity.Web will handle OpenID Connect authorization code sign-in.

The operator first implements azuread_application.pilot_mfa_lab in pilot_application.tf. The first plan should add only that app registration. Service principal creation, scoped app access and the local sample are subsequent review steps. Test a baseline sign-in for the pilot before applying the pilot MFA policy. Keep application credentials out of Terraform, public evidence and Git. The sample needs sign-in only. Graph permissions and tenant-wide admin consent are outside this scope.

Microsoft web application quickstart: https://learn.microsoft.com/en-us/entra/msidweb/getting-started/quickstart-webapp

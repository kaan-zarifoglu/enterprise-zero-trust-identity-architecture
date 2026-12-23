# T-06 - Pilot MFA Enforcement

The objective is to verify that a dedicated Conditional Access policy requires MFA for one pilot identity accessing a selected lab application. The pilot has active Entra ID P2 and registered Microsoft Authenticator. The T-05 follow-up sign-in did not prompt for a push, so enforcement of a dedicated policy remains to be demonstrated.

| Test | Expected evidence | Status |
| --- | --- | --- |
| T-06.1 Pilot group preflight | Graph in the configured tenant returned zero direct members, transitive parent groups and app-role assignments for grp-zt-ca-pilot. Zero Conditional Access policies explicitly include or exclude this group. The pilot is enabled, type Member, and has the P2 SKU. The Azure RBAC read returned zero active assignments to the group across the five visible enabled lab subscriptions, including child and inherited scopes. These checks cover the listed scopes and relationships. | PASS |
| T-06.2 Controlled enrolment | One in-place Terraform membership update. Readback confirms the intended direct member. The operator reported a successful apply. Graph matched the single direct member to the intended pilot by object ID. The pilot is enabled and retains P2. The repeat plan in report 01 confirms zero changes and exit code 0. | PASS |
| T-06.SP Enterprise application | [Deployment and readback](02-service-principal.md) verify the service principal, sole owner, mandatory assignment, zero incoming assignments and a no-change resource plan. Two optional collections differ between stored and refreshed state. | PASS for deployment and resource idempotency |
| T-06.AA Pilot group assignment | [Deployment and readback](03-pilot-app-assignment.md) verify that the only incoming assignment grants Default Access to `grp-zt-ca-pilot`. The full repeat plan returned zero resource changes. | PASS |
| T-06.OIDC Interactive baseline | The [first attempt](04-oidc-baseline.md) required consent. After a pilot-only grant, Microsoft Graph verified the [successful interactive retry](05-oidc-baseline-sign-in.md). | PASS |
| T-06.EA Emergency access | [Preflight](06-conditional-access-preflight.md) and [emergency access verification](08-emergency-passkey-preflight.md) record the Terraform-managed group, both passkey tests and direct permanent active Global Administrator assignments. The legacy-client block readback confirms the emergency group exclusion. What If found zero applicable policies for account 02 and Block access for the standard pilot in the same simulated legacy-client scenario. The Terraform alert deployment and the Fired alert were verified. Azure CLI verified successful recovery sign-ins with device-bound passkeys for both accounts. The operator reported opening the administrative role list from each session. The received alert email matched the verified Fired instance. | PASS |
| T-06.3 Policy evaluation | [Apply, What If, the interactive retry and Audience Reporting](07-report-only-policy.md) are recorded. The portal shows Report-only: Success. Graph beta confirms that the evaluated audience was the lab app, while the event resource label was Microsoft Graph. Graph returned no per-policy rows. | PARTIAL |
| T-06.4 Enforcement and rollback | [Enforcement and rollback evidence](09-pilot-mfa-enforcement.md) records the successful live pilot sign-in, policy Success with an existing MFA claim, and the Microsoft Graph What If control. Terraform restored Report-only with one in-place change. Azure CLI verified the resulting policy and the refreshed repeat plan returned no changes and exit 0. | PASS |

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

The single-tenant registration `app-zt-mfa-pilot-lab` and its service principal are deployed in the lab tenant. Both have the lab deployment identity as their sole owner. The Web redirect URI is https://localhost:5001/signin-oidc. The planned local ASP.NET Core sample will use Microsoft.Identity.Web for OpenID Connect authorization code sign-in.

The enterprise application requires assignment. The [initial service principal readback](02-service-principal.md) found zero incoming assignments. The [pilot group deployment](03-pilot-app-assignment.md) then verified one assignment granting Default Access to `grp-zt-ca-pilot`. The [local baseline app](../../apps/oidc-baseline/README.md) uses a tenant-specific authorization code challenge over trusted loopback HTTPS, S256 PKCE, the registered Web callback and only the `openid` and `profile` scopes. The initial attempt required [pilot-only consent](04-oidc-baseline.md). Graph confirmed the [successful interactive retry and credential cleanup](05-oidc-baseline-sign-in.md). Keep application credentials out of Terraform, public evidence and Git.

Microsoft web application quickstart: https://learn.microsoft.com/en-us/entra/msidweb/getting-started/quickstart-webapp

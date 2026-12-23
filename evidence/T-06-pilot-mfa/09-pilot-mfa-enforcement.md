# T-06.4 — Pilot MFA enforcement and rollback

## Enforcement deployment

The operator reported a Terraform apply. The [portal policy capture](09b-pilot-mfa-enforced-policy.png) shows the lab pilot policy On. An Azure CLI readback in the configured lab tenant confirmed the following after the apply.

| Check | Observed result |
| --- | --- |
| Policy state and modification | `enabled`, last modified 2026-12-23 at 11:43:31 UTC |
| User scope | One included security group, `grp-zt-ca-pilot`. Zero individually included users and zero included directory roles. |
| Group membership | One transitive member matching the intended standard pilot account by object ID. |
| Resource scope | One included application matching `app-zt-mfa-pilot-lab` by client ID. |
| Grant control | MFA was the sole built-in control. |

The Entra display name is still `CA-ReportOnly-Pilot-Require-MFA-Pilot-Lab`. The policy state records whether it is enforcing. Object IDs were compared privately.

## Live pilot sign-in

On 2026-12-23 at **12:48:09 UTC**, the pilot completed the interactive OIDC sign-in. Microsoft Graph beta returned error code `0`, overall Conditional Access `success`, and authentication requirement `multiFactorAuthentication`. The client ID matched the lab application. The resource display label was Microsoft Graph. The sole Conditional Access audience matched the lab application.

The [Conditional Access capture](09c-pilot-mfa-signin-policy.png) shows the pilot policy prefix, the MFA grant control and result **Success** in the Conditional Access tab. The policy name is clipped in the capture. The [authentication details](09d-pilot-mfa-authentication-details.png) show **Previously satisfied**. Graph confirmed that the first factor and MFA requirements were satisfied by claims already present in the token. This records successful evaluation and satisfaction of the MFA requirement. A new MFA challenge was not observed.

Graph returned zero individual policy rows on this sign-in. The portal capture supplies the individual policy result and Graph supplies the timestamp, authentication requirement, audience and claim details. Request and correlation identifiers were matched privately.

## Out-of-scope What If check

The [What If capture](09e-pilot-mfa-what-if-out-of-scope.png) shows the standard pilot signing in to Microsoft Graph as the explicit target application, with Windows and Browser selected. The Policies that will apply tab shows zero policies. The capture records the simulated outcome. It does not show the per-policy reason in the Policies that will not apply tab. The configured pilot policy scopes MFA to the lab application.

## Report-only rollback

The operator supplied Terraform output for the rollback preview, apply, and refreshed repeat plan. The excerpts below retain the action and result lines.

```text
~ state = "enabled" -> "enabledForReportingButNotEnforced"
Plan: 0 to add, 1 to change, 0 to destroy.
Apply complete! Resources: 0 added, 1 changed, 0 destroyed.
No changes. Your infrastructure matches the configuration.
Terraform exit code: 0
```

An independent Azure CLI readback confirmed `enabledForReportingButNotEnforced` in the configured lab tenant. The policy was last modified at **13:44:56 UTC on 2026-12-23**. It still included only the pilot group and lab application, with zero individually included users or directory roles and MFA as the sole built-in grant control. The group and application IDs were compared privately.

**Result:** PASS for the scoped enforced sign-in, out-of-scope What If comparison, and Terraform rollback.

The recovery drill and alert email delivery are tracked in [T-06.EA](08-emergency-passkey-preflight.md).

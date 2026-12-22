# T-06.OIDC — Baseline sign-in attempt

On 2026-12-22, the local app completed its HTTPS and OIDC challenge checks. Microsoft Entra then displayed **Administrator approval required** for `app-zt-mfa-pilot-lab` during the assigned pilot's interactive attempt. The app success page was not observed.

| Check | Observed result | Status |
| --- | --- | --- |
| Local OIDC challenge | Trusted loopback HTTPS, tenant-specific authorization endpoint, exact Web callback, authorization code with S256 PKCE, and only `openid` and `profile`. | PASS |
| Interactive sign-in | Consent prompt required administrator approval. | BLOCKED |
| Baseline authentication method and Conditional Access | The approval screen does not establish a successful application sign-in, authentication method, or an MFA policy result. | NOT VERIFIED |
| Credential cleanup | The local listener stopped and Microsoft Graph accepted removal of the temporary client credential. A subsequent read returned zero password credentials on the registration. | PASS |

The scoped Graph sign-in query returned zero records for the application and pilot in the preceding 60 minutes at verification time. The exact Entra error code remains unverified.

The operator-provided capture shows the Entra approval dialog. Retain the source capture privately because the account name is partly visible. For a public support capture, mask the complete account line and retain the app name and approval message. Keep successful baseline evidence separate after the consent issue is resolved.

The lab application requires assignment. Microsoft documents that Entra disables user consent when an application requires assignment. The OIDC scopes requested by this app are hosted on Microsoft Graph and are subject to consent. Any consent change requires review of the exact app, scope and audience.

## Pilot-only consent preflight

On 2026-12-22 at 17:53:35 UTC, the [public consent script](../../scripts/Invoke-PilotOidcConsent.ps1) passed its read-only preflight and its `-Apply -WhatIf` preview against the lab. Graph confirmed zero existing delegated grants for the app, both OIDC scopes enabled, one Default Access assignment for the pilot group and the enabled pilot as its only direct member. The current lab administrator session had the delegated permission required to create a grant. The planned grant would apply to that one user with consent type `Principal`. No consent was granted during preflight.

## Approved grant

The operator approved one `Principal` grant for the lab app, the selected pilot user and exactly `openid` and `profile`. On 2026-12-22 at 17:56:49 UTC, the public consent script completed the creation and a Graph read by grant ID. The client enterprise application, Microsoft Graph resource, pilot principal, consent type and both scopes matched the approved request. The group assignment remains the app access control. The [retry succeeded](05-oidc-baseline-sign-in.md).

Before restarting the listener, a separate Graph inventory found exactly one delegated grant for the app. It matched the selected pilot and both approved scopes. The local HTTPS launch and OIDC challenge then passed with the restarted app. This check reaches the authorization endpoint without completing the pilot's interactive sign-in.

- [Microsoft Learn — Restrict application access](https://learn.microsoft.com/en-us/entra/identity-platform/howto-restrict-your-app-to-a-set-of-users)
- [Microsoft Learn — OIDC scopes](https://learn.microsoft.com/en-us/entra/identity-platform/scopes-oidc)

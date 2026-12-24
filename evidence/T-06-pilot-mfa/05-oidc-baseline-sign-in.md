# T-06.OIDC — Baseline sign-in retry

The operator reported a successful interactive sign-in with the designated pilot after the [pilot-only consent grant](04-oidc-baseline.md). A Microsoft Graph v1.0 read independently confirmed the corresponding successful interactive event by matching the application client ID and pilot object ID privately.

| UTC | Check | Observed result |
| --- | --- | --- |
| 17:59:03 | Earlier interactive event | Error code `50140`. This is a separate event from the completed sign-in. |
| 17:59:05 | Completed interactive sign-in | Error code `0` and overall Conditional Access status `success`. The Graph beta read reported `singleFactorAuthentication` for the same event. |
| After the attempt | Cleanup | No listener remained on local port 5001, and Graph returned zero password credentials for the lab app registration. |

**Result:** PASS for the interactive OIDC baseline. The Graph reads did not provide verifiable method steps or policy-level outcomes. The portal **Authentication Details** capture also contains no method entries. The overall Conditional Access status alone does not establish that a dedicated pilot MFA policy was evaluated or enforced.

## Portal review

The **Basic info** capture corroborates the successful event. It shows 18:59:05 in the operator's portal, corresponding to 17:59:05 UTC, the application name, status **Success** and **Single-factor authentication** as the authentication requirement. The portal also shows the additional detail **MFA requirement satisfied by claim in the token**. This describes a token claim and does not establish a fresh MFA challenge or enforcement by a pilot policy.

The supplied **Conditional Access** crop shows four visible rows with **Not Applied**. The crop has no application name or timestamp, so it cannot independently link those rows to the successful event. The overall Graph status in the table above is recorded separately from these visible row results.

| Screenshot | Publication review |
| --- | --- |
| [05a-oidc-sign-in-result.png](05a-oidc-sign-in-result.png) | Reviewed. The values for **Username** and **Sign-in identifier** are fully masked. |
| [05b-oidc-authentication-details.png](05b-oidc-authentication-details.png) | Reviewed. The tab reads **No Authentication Details**. The actual authentication method remains unverified. |
| [05c-oidc-conditional-access.png](05c-oidc-conditional-access.png) | Reviewed. Policy names are masked and the result column is visible. |

## References

[Microsoft Learn — Sign-in log activity details](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/concept-sign-in-log-activity-details)

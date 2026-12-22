# T-06.3 — Pilot policy in Report-only

On 2026-12-22, the operator approved creation of `CA-ReportOnly-Pilot-Require-MFA-Pilot-Lab` after a matching plan. The [Terraform root](../../terraform/stacks/03-conditional-access/README.md) manages the policy at `azuread_conditional_access_policy.pilot_mfa`.

| UTC | Check | Observed result |
| --- | --- | --- |
| 18:39:40 | Refreshed plan | Exit 2. Exactly `1 to add, 0 to change, 0 to destroy`. The app, group, state and MFA control matched the approved scope. |
| 18:39:47 | Interactive apply preview | The same one-resource change matched before confirmation. |
| 18:40:13 | Apply | Exit 0. One added, zero changed, zero destroyed. No diagnostics. |
| 18:40:44 | Repeat plan | Exit 0. Zero additions, updates, removals or imports. One drift event was reported on the policy. |

The policy collection and Terraform state confirmed Report-only. The policy includes only the pilot security group, only the lab application, all client app types within that scope, and MFA as its sole grant control. The individual Graph response returned the matching policy ID without a state value. A separate refresh-only preview reported differences in optional policy fields, including excluded targets and risk controls. The normal plan proposed no resource changes. No refresh-only apply was performed.

## What If

At 18:44:34 UTC, Microsoft Graph's v1.0 What If endpoint evaluated three Windows browser scenarios. The row with the unique policy name matched the live target group, target application, Report-only state and MFA control. The row's identifier differed from the live policy identifier. The correlation therefore uses the unique name and these matching fields.

| Simulated identity and target | Policy applies | Reason |
| --- | --- | --- |
| Pilot member accessing the lab application | Yes | `notSet` |
| Deployment administrator outside the pilot group accessing the lab application | No | `users` |
| Pilot member accessing Microsoft Graph | No | `application` |

These are simulated scope checks. The live sign-in below independently confirmed the actual target resource.

## Live pilot sign-in

The operator reported a successful sign-in around 19:47 local time. At **18:46:41 UTC** on 2026-12-22, Microsoft Graph recorded the matching interactive event with error code `0`. It identified `app-zt-mfa-pilot-lab` as the client and **Microsoft Graph** as the target resource. The event reported `singleFactorAuthentication` and an overall Conditional Access status of `success`.

The [reviewed Basic info capture](07b-report-only-sign-in-basic-info.png) shows the same UTC timestamp, **Success**, and **Single-factor authentication**. The account fields and identifiers are masked. The supplied crop ends before the **Application** and **Resource** fields. The resource attribution above comes from Graph.

The Graph beta list and direct reads of the same event via beta and v1.0 returned an empty per-policy collection. The overall Conditional Access status does not establish a result for the pilot policy.

The [policy list capture](07a-report-only-policy-state.png) confirms the full policy name and **Report-only** state. The [Report-only tab](07c-report-only-sign-in-evaluation.png) and the [policy details](07d-report-only-policy-details.png) show **Report-only: Success**. The details identify the full pilot policy and display **User: Matched**, **Resource: Microsoft Graph — Matched**, and **Grant Controls: Satisfied**. The operator confirmed that the Report-only view came from the event at 18:46:41 UTC. The policy details pane contains no event timestamp or identifier, so correlation with that exact Graph event relies on the operator's confirmation.

At 19:04:32 UTC, a fresh policy read confirmed the original scope. The lab app is the only explicit application target and Microsoft Graph is not explicitly included. Enforcement remains untested.

## Audience Reporting

At 19:07:14 UTC, two Microsoft Graph beta reads of the successful event at 18:46:41 UTC returned the same `conditionalAccessAudiences` value. Both the filtered sign-in list and the single-event read returned one audience identifier. It matched the application client ID of `app-zt-mfa-pilot-lab`. The Microsoft Graph application ID was absent from the evaluated audience. Identifiers were compared privately.

| View | Resource or audience | Meaning |
| --- | --- | --- |
| Actual sign-in, **Resource** | Microsoft Graph | The resource label shown for the sign-in and in the portal policy details. |
| Actual sign-in, **Conditional Access audience** | `app-zt-mfa-pilot-lab` only | This audience is explicitly in scope for the pilot policy. It explains the resource match in the portal. |
| What If, synthetic Microsoft Graph target | Microsoft Graph only | This input is outside the configured application scope. What If returned `application` as the reason the policy did not apply. |
| What If, synthetic lab app target | `app-zt-mfa-pilot-lab` | This is the like-for-like audience comparison. What If matched the pilot policy in Report-only. |

Both audience responses again returned zero policy rows. The [portal details](07d-report-only-policy-details.png) supply the observed **Report-only: Success** and **Grant Controls: Satisfied**. The report retains the difference between the portal display and the API's empty per-policy result. This check made no configuration change. The policy was verified in Report-only.

The local app was stopped after the test. Graph accepted removal of the temporary client credential, and readback confirmed zero password credentials and no local listener on port 5001.

## Portal captures

Open **Entra ID → Monitoring & health → Sign-in logs → User sign-ins (interactive)**. Find the successful event for the pilot and lab application at 18:46:41 UTC on 2026-12-22. Use the same event for both portal captures. Check **Report-only** for `CA-ReportOnly-Pilot-Require-MFA-Pilot-Lab` and record its actual result or absence from the view.

| Suggested screenshot | What to keep visible |
| --- | --- |
| [07a-report-only-policy-state.png](07a-report-only-policy-state.png) | Reviewed policy list crop. The full policy name and Report-only state are visible. |
| [07b-report-only-sign-in-basic-info.png](07b-report-only-sign-in-basic-info.png) | Reviewed **Basic info** crop. The timestamp and successful outcome match the Graph event. |
| `07b-report-only-sign-in-resource.png` | Optional additional **Basic info** crop. Scroll to the lab client application and Microsoft Graph resource fields in the same event. |
| [07c-report-only-sign-in-evaluation.png](07c-report-only-sign-in-evaluation.png) | Reviewed portal crop. **Report-only: Success** is visible. The event and target resource cannot be confirmed from this crop. |
| [07d-report-only-policy-details.png](07d-report-only-policy-details.png) | Reviewed policy details. Full policy name, Report-only state, **Success**, Microsoft Graph labelled **Matched**, and grant control **Satisfied**. Account and network values are masked. |

Review and redact UPNs, IDs, IP addresses, location, device data, unrelated policy names and browser URL identifiers before publishing. Report-only evaluates a policy without enforcing it. A token claim or sign-in success alone does not demonstrate a fresh MFA challenge.

- [Microsoft Learn — Conditional Access What If](https://learn.microsoft.com/en-us/entra/identity/conditional-access/what-if-tool)
- [Microsoft Learn — Report-only evaluation](https://learn.microsoft.com/en-us/entra/identity/conditional-access/concept-conditional-access-report-only)
- [Microsoft Learn — Conditional Access target resources and audience reporting](https://learn.microsoft.com/en-us/entra/identity/conditional-access/concept-conditional-access-cloud-apps)
- [Microsoft Learn — Audience reporting in sign-in policy details](https://learn.microsoft.com/en-us/entra/identity/conditional-access/troubleshoot-conditional-access#audience-reporting)
- [Microsoft Graph beta — Sign-in and Conditional Access audiences](https://learn.microsoft.com/en-us/graph/api/resources/signin?view=graph-rest-beta)

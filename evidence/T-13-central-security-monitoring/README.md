# T-13 - Emergency access alert on the central workspace

**Result: PASS** (2026-12-24 UTC). The alert on the central workspace fired after an emergency account sign-in and the email arrived.

## Objective

Move emergency access sign-in alerting to the central management workspace without a gap in monitoring. The alert on the existing lab workspace ([T-06.EA](../T-06-pilot-mfa/08-emergency-passkey-preflight.md)) stays active until this record passes.

## Readiness, 2026-12-24 UTC

| Check | Observed result |
| --- | --- |
| Sign-in log ingestion | A read-only query returned `SigninLogs` rows from the central workspace for the preceding 48 hours. |
| Saved plan | Four additions, zero changes, zero deletions: managed identity, Log Analytics Reader assignment, action group and alert rule. |

## Deployment, 2026-12-24 UTC

The first apply created the action group and then stopped with `MissingSubscriptionRegistration` for `Microsoft.ManagedIdentity`. `Microsoft.ManagedIdentity` and `Microsoft.AlertsManagement` were registered in the management subscription. A fresh plan showed three additions, and its apply reported three added, zero changed and zero destroyed.

## Acceptance checks

| ID | Check | Expected result | Result |
| --- | --- | --- | --- |
| T-13.1 | Apply the reviewed plan | Four additions in total, zero changes, zero deletions | Pass, completed in two applies |
| T-13.2 | Read back the alert rule | Enabled, severity 1, central workspace scope, linked identity and action group | Pass: Azure Resource Manager readback at 12:47 UTC, evaluation every 5 minutes over 15 minutes |
| T-13.3 | Repeat plan | No changes, exit code 0 | Pass |
| T-13.4 | Sign in with an emergency account | Sign-in row in the central workspace | Pass: Azure Portal sign-in at 12:54:07 with result 0. The second row, result 50140, is the "keep me signed in" interrupt. |
| T-13.5 | Alert instance | Central alert in Fired state after the sign-in | Pass: fired at 12:57, severity 1 |
| T-13.6 | Email delivery | Alert email received by the operator | Pass: email for the central workspace, fired time 12:57 |

## Evidence

| File | Shows |
| --- | --- |
| [Alert rule](01-alert-rule.png) | Severity 1, central workspace scope and the action group with one email action |
| [Sign-in query](02-signin-query.png) | Interactive emergency account sign-in in the central workspace |
| [Fired alerts](03-alert-fired.png) | The central and the previous alert in Fired state. The portal shows local time (UTC+1). |
| [Alert email](04-alert-email.png) | Delivered notification for the central alert |
| [Action group notification](05-action-group-notification.png) | Recipient added to the action group |

## Limitations

- One emergency account sign-in was tested.

## Retirement of the previous alert, 2026-12-24 UTC

After the checks above passed, a reviewed destroy plan for the original state key removed the four resources on the previous lab workspace: alert rule, action group, role assignment and managed identity. The apply reported four destroyed. A following plan of the central deployment showed no changes. The fired-alert capture above was taken before the removal.

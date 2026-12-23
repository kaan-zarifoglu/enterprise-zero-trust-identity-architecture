# T-06.EA — Emergency access verification

On 2026-12-23, the lab operator used separate devices for device-bound Microsoft Authenticator passkeys. The passkeys were registered by the operator.

## Preparation

| Check | Observed result |
| --- | --- |
| Tenant and pilot | Readback matched the configured lab tenant. The dedicated MFA pilot policy was in Report-only with one target group and one target application. |
| Emergency accounts | One designated account had a direct, permanent active Global Administrator assignment in Entra PIM. The second account was initially staged as a disabled, cloud-only Member. |
| Authentication policy | Entra initially showed Passkey (FIDO2) disabled with All users as the preconfigured target. Temporary Access Pass was enabled. |
| Group plan | Terraform validation passed. Plan exit 2 with exactly one addition, zero changes and zero destroys. The planned addition was a security group with the two intended emergency accounts as members. Group role assignability and mail were off. |
| Group apply and readback | Terraform reported one addition, zero changes and zero destroys. Graph matched both direct members by object ID and confirmed the expected group settings. |
| Repeat plan | Exit 0. No proposed changes. |

The Terraform resource is `azuread_group.emergency_access[0]` in the [Conditional Access root](../../terraform/stacks/03-conditional-access/README.md). Local account identifiers were compared privately.

## Passkey configuration and sign-in evidence

- Entra audit recorded successful FIDO2 enablement at 08:11:00 UTC. The enablement and the subsequent target update at 08:47:50 UTC each listed only `grp-zt-emergency-access` as the include target. The operator inspected the device-bound Authenticator profile in the portal.
- Earlier attempts returned `AADSTS135016`. At 09:05:30 UTC, Graph recorded a successful device-bound passkey step for account 01 during an Azure Portal sign-in. That event returned `50140`. Four later events succeeded within the same session and recorded authentication as previously satisfied.
- At 09:16:37 UTC, account 02 completed an interactive My Sign-ins sign-in with `Passkey (device-bound)` and error code `0`. This was before the account's Global Administrator assignment.

## Emergency role verification

At 09:26:09 UTC, the Entra audit log recorded a successful Global Administrator assignment for account 02. An Azure CLI readback confirmed direct role membership for both emergency accounts. The PIM schedule endpoint rejected the read. The PIM active assignments capture (retained privately) shows that the two emergency accounts are directly assigned and permanent.

## Conditional Access and remaining acceptance

The readback after the role assignment found three enforced Conditional Access policies. The legacy-client block directly excluded account 01. The same policy included account 02 through its broad user target, with no matching direct or group exclusion for that account. The dedicated MFA pilot policy remained in Report-only.

The legacy-client block was last modified at 09:45:49 UTC on 2026-12-23. Azure CLI readback confirmed the policy remained enabled, included All users, targeted legacy client types, and used Block access. The exclusion list contained the Terraform-managed emergency access group. Its ID was compared privately against the live group. The dedicated MFA pilot policy remained in Report-only.

The saved portal exclusion capture (retained privately) shows the enabled Block legacy authentication policy, the Block access grant control and the emergency access group under Exclude.

The emergency-account What If capture (retained privately) shows account 02 evaluated against Office 365 Exchange Online from Windows using Other clients. The Policies that will apply tab shows zero policies. The capture does not show the individual reason on the Policies that will not apply tab.

The [standard pilot What If capture](08d-legacy-auth-what-if-standard-pilot-blocked.png) changes the identity to the standard pilot while retaining Exchange Online, Windows and Other clients. Exactly one policy applies. Block legacy authentication shows Block access and state On. This is a simulated denial for the specified legacy-client sign-in.

## Monitoring preparation

The [Entra diagnostic settings capture](08e-emergency-access-entra-diagnostics-overview.png) shows an existing diagnostic setting with SignInLogs and AuditLogs enabled and a Log Analytics workspace selected as its destination. The lab will reuse this export. The capture records the export configuration. The [Log Analytics query result](08f-emergency-access-signinlogs-query-result.png) shows successful interactive sign-in records for both emergency accounts in the existing workspace. Account 02 appears at 09:16:37 UTC and account 01 at 09:15:49 UTC on 2026-12-23. The query filters on the two account object IDs, which are masked in the capture. Alert delivery is evidenced below.

## Terraform alert deployment

The operator reported a Terraform apply with four additions, zero changes and zero destroys in the [security monitoring stack](../../terraform/stacks/09-security-monitoring/). Azure CLI readback verified the enabled severity-1 rule and its workspace scope, the linked user-assigned managed identity, the identity's Log Analytics Reader assignment on that workspace, and the linked enabled action group with one email receiver. The live query contained the two intended emergency account IDs. The rule evaluates every five minutes over a fifteen-minute window and compares the matching row count to a threshold of zero using GreaterThan. Auto-mitigation was disabled at readback. The readback establishes deployed configuration. An alert instance and email delivery are separate acceptance checks.

## Alert firing and notification status

- Account 01 successfully used a device-bound passkey in an Azure Portal authentication step at 10:36:15 UTC on 2026-12-23. An interactive Azure Portal event at 10:36:17 UTC returned error code 0 with authentication previously satisfied. Graph also returned successful interactive events for account 01 at 10:42:55 and 10:43:00 UTC. No interactive event for account 02 was returned in the queried window starting at 10:20 UTC.
- The [Azure Monitor alert capture](08i-emergency-access-alert-fired.png) shows alert-zt-emergency-access-signin in Fired state, severity 1, with one matching row at threshold zero. Azure CLI readback of matching alert instances confirmed Fired at 10:43:47 UTC, within the alert evaluation window after account 01's successful sign-in. The capture reports the aggregate row count. The exact source row was not established.
- The [action group recipient verification capture](08j-emergency-access-alert-email-received.png) shows an email receiver with verification status Verified. It records verification of the recipient configuration. The received alert email is recorded below.

## Recovery drill

On 2026-12-23 at 13:54:45 UTC, account 02 completed an interactive Azure Portal sign-in to Azure Resource Manager. Azure CLI readback from Microsoft Graph beta showed error code 0 and a successful Passkey (device-bound) authentication step. The operator reported opening the Global Administrator assignments list from the emergency account session as a read-only administrative check. The sign-in result is verified independently. The administrative page view is an operator observation.

On 2026-12-23 at 14:08:34 UTC, account 01 completed an interactive Azure Portal sign-in to Azure Resource Manager. Azure CLI readback from Microsoft Graph beta showed error code 0 and a successful Passkey (device-bound) authentication step. A separate authentication step was recorded as previously satisfied. The operator reported opening the Global Administrator assignments list from the account 01 session as a read-only administrative check.

## Alert email delivery

The operator confirmed receipt of the [Azure Monitor alert email](08k-emergency-access-alert-email-received.png). The screenshot shows alert-zt-emergency-access-signin, severity Sev1, condition Fired, and the affected workspace. Azure CLI readback of Azure Monitor alert instances matched the rule and firing time at **14:08:48 UTC on 2026-12-23**, as displayed in the email. The recorded time is the alert firing time.

**Result:** PASS for the documented lab recovery tests. Both emergency accounts completed passkey sign-ins and the operator confirmed read-only administrative access in each session. The scoped Conditional Access exception, alert firing, and email delivery are evidenced.

The pilot enforcement and rollback were recorded separately in [T-06.4](09-pilot-mfa-enforcement.md).

[Microsoft Learn — Passkeys in Authenticator](https://learn.microsoft.com/en-us/entra/identity/authentication/how-to-enable-authenticator-passkey)

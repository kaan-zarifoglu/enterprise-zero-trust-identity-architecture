# T-06 — Emergency access and Conditional Access preflight

On 2026-12-22, a read-only Graph inventory checked the target group, lab application, existing policies, and direct Global Administrator role members.

| Check | Observed result | Status |
| --- | --- | --- |
| Pilot scope | One transitive member, the expected enabled pilot. The deployment administrator is outside the group. The pilot is not a direct active Global Administrator member. | PASS for checked scope |
| Existing policies | Ten policies, three enabled. None had the proposed name. None explicitly targeted the pilot group or lab app. | PASS for duplicate check |
| Recovery account candidates | Two direct active Global Administrator members were enabled cloud-only users on an onmicrosoft.com domain. One account had an emergency-access naming marker. This does not establish that either is a dedicated recovery identity. | PARTIAL |
| Permanent role assignments | Graph denied the PIM role schedule query. The legacy direct member view does not prove permanence or distinguish all eligible and indirect paths. | NOT VERIFIED |
| Operational recovery | Credential independence, coverage of exclusions from enforced restrictions, alerting and successful recovery sign-ins require separate verification by the operator. | NOT VERIFIED |
| Baseline resource attribution | The successful interactive event identifies the lab app as client and Microsoft Graph as resource. The Report-only policy is scoped to the lab app only. A matching policy result requires a separate event and resource check. | OPEN |

**Emergency access readiness is not established.** Microsoft recommends two or more dedicated emergency accounts, permanently active Global Administrator access, separate strong authentication, monitoring and periodic sign-in validation. The proposed Report-only policy will evaluate without enforcing MFA. Confirm operational recovery before any move to enforcement.

For private readiness evidence, review designated recovery accounts in Entra with the operator. Record count, role activation type, coverage of exclusions, readiness of approved authentication methods, alerting, and the date and outcome of the latest recovery tests. Publish counts and results only. Keep account identifiers and recovery material private.

## Report-only plan

The [Conditional Access root](../../../terraform/stacks/03-conditional-access/README.md) passed formatting and validation. At 18:38:01 UTC, a full plan with normal state locking returned detailed exit code 2 and `1 to add, 0 to change, 0 to destroy`. The only action was creation of `azuread_conditional_access_policy.pilot_mfa`. The checked values included the exact group object ID, exact lab application client ID, MFA as the sole grant control, and `enabledForReportingButNotEnforced`. Identifiers were compared privately.

The first backend initialization and plan created the dedicated state blob at `03-conditional-access.terraform.tfstate`. Its snapshot contained no resource instances or outputs before and after the locked plan. No policy was applied and no plan file was saved.

- [Microsoft Learn — Emergency access accounts](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/security-emergency-access)
- [Microsoft Graph — Conditional Access application targets](https://learn.microsoft.com/en-us/graph/api/resources/conditionalaccessapplications?view=graph-rest-1.0)

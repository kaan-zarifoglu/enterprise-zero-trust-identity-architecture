# Identity Governance pilot

## First access review

A one-time Microsoft Entra access review was defined of `grp-zt-ca-pilot`. A read-only Entra check on 2026-12-23 confirmed that the intended pilot is the group's sole direct member. The pilot has an active Entra ID P2 service plan. The reviewer is the separate lab account that approved the PIM activation. Its Entra ID P2 and Identity Governance service plans are both provisioned.

| Setting | Value |
| --- | --- |
| Review name | ZT Lab - CA Pilot Membership Review |
| Resource and scope | Teams + groups, only `grp-zt-ca-pilot`, all users in that group. |
| Reviewer | Separate lab approver account. |
| Schedule | One time, one day. |
| Automatic application | Off. The group scopes Conditional Access for the pilot. |
| No reviewer response | No change. |
| Reason required | On. |

## Evidence and acceptance

- The review scope and automatic application setting are captured.
- The reviewer's decision, justification and final status are recorded.
- The pilot remains the group's sole direct member after completion.

The one-time lab review passed. It was created in the Entra admin center with scope Everyone after the existing Azure CLI session received HTTP 403 when listing access review definitions through Microsoft Graph. The pilot was approved, the review reached Complete, and a subsequent Entra readback confirmed that the pilot remained the sole direct member. See the [T-08 evidence](../evidence/T-08-identity-governance-access-review/README.md).

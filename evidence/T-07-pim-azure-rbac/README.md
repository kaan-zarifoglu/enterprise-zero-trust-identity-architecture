# T-07 - Just-in-time Azure RBAC with PIM

**Result: PASS for deployment, activation policy readback, approved activation, write denial after expiry** (2026-12-23) **and write denial without an active activation** (2026-12-24).

## Objective and scope

Show that the pilot holds no standing write access and can obtain it only for a limited time, with MFA, justification and approval. The scope is the empty lab resource group `rg-zt-pim-lab` and the Tag Contributor role. [Stack 04](../../terraform/stacks/04-privileged-access/) manages the resource group, the role management policy and the eligible assignment.

| Control | Configured value |
| --- | --- |
| Eligibility | Seven days |
| Maximum activation | One hour |
| On activation | MFA, justification and approval by one designated user |
| Ticket | Not required |

## Results

| Check | Result | Evidence |
| --- | --- | --- |
| Resource group plan and apply | Pass: one addition | [Plan](02-resource-group-plan.png), [apply](03-resource-group-apply.png) |
| PIM policy plan and apply | Pass: one addition, zero changes, zero removals | [Plan](04-pim-policy-plan.png), [plan details](04b-pim-policy-plan-details.png), [apply](05-pim-policy-apply.png) |
| Activation policy readback | Pass | [Policy readback](06-pim-policy-readback.md) |
| Eligible assignment | Pass: deployment and state readback | [Deployment](07-pim-eligible-assignment.md), [pilot eligibility](08-pilot-eligible-role.png) |
| Resource group read | Denied with 401. The capture does not establish whether the role was active at that time. | [Read denied](09-resource-group-read-denied.png) |
| Approval and activation | Pass: one provisioned activation confirmed by Azure readback | [Approval form](10-pim-approval-form.png) |
| Tag write during activation | Pass | [Saved tag](11-pilot-tag-write-active.png) |
| Tag write after expiry | Pass: `AuthorizationFailed` | [Write denied](12-pilot-tag-write-denied-after-expiry.png) |
| Tag write while eligible but not activated | Pass: `AuthorizationFailed` | [Write denied](13-pilot-tag-write-denied-before-activation.png) |

Timestamps and observation details are in the [deployment record](07-pim-eligible-assignment.md).

## Limitations

- The write without an active activation was tested after the first activation had ended, not before the first activation.
- The approver is a second lab account. Independent human approval is not demonstrated.
- PIM notification delivery was not tested.
- The test covers one role on one empty resource group.

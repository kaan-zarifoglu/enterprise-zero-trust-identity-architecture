# T-07 - Tag Contributor policy verification

**PASS for policy configuration** on 2026-12-23 at 15:54:20 UTC. The [Terraform apply](05-pim-policy-apply.png) reported one addition, zero changes and zero removals.

Azure CLI queried Azure Resource Manager policy assignments at the lab resource group and followed the unique Tag Contributor match to its policy. The returned scope matched rg-zt-pim-lab.

| Activation control | Expected | Observed |
| --- | --- | --- |
| Maximum duration | One hour | PT1H |
| MFA and justification | Both required | Both enabled |
| Ticket | Optional | Ticketing disabled as a requirement |
| Approval | One designated user | Required. The sole User approver matched the configured approver and differed from the operator by object ID. |

Eligibility must expire within 365 days. Direct active assignments must expire within 180 days and require justification. All nine notification rules showed All with default recipients enabled. Delivery was not tested.

The eligibility schedule instance query returned zero direct matches for the operator and role with no next page. Activation, approval and the three tag operations remain pending. The lab separates accounts. Independent human approval remains an enterprise design objective.
# T-07 - Operator eligibility deployment

**PASS for Terraform deployment and state readback.** The operator reported a Terraform apply with one addition, zero changes, and zero removals. A subsequent `terraform state list` against the Stack 04 Azure backend confirmed `azurerm_pim_eligible_role_assignment.tag_contributor_operator`.

The applied configuration makes the lab pilot eligible for Tag Contributor at `rg-zt-pim-lab` for seven days. The [verified activation policy](06-pim-policy-readback.md) limits an approved activation to one hour.

On 2026-12-23 the lab operator reported approving the pilot's activation request and saving `zt-pim-test=active` in the Azure portal as the pilot. At 20:02 UTC an Azure readback returned one provisioned activation for the pilot, ending at 20:53 UTC. A CLI write of `zt-pim-test=after-expiry` had also succeeded while that activation was still in effect.

| Evidence | Observation |
| --- | --- |
| [Pilot eligibility](08-pilot-eligible-role.png) | The pilot's Eligible assignments tab shows direct Tag Contributor eligibility on the lab resource group. |
| [Resource group read denied](09-resource-group-read-denied.png) | The portal returned 401 for the pilot's resource group read. The capture has no visible timestamp to establish the role's activation state at the time. |
| [Approval form](10-pim-approval-form.png) | The approver's form shows the requester, role, lab scope and entered justification before submission. The provisioned activation was verified separately in Azure. |
| [Tag write during activation](11-pilot-tag-write-active.png) | The pilot's Tags page shows the saved value `zt-pim-test=active`. |
| [Tag write denied after expiry](12-pilot-tag-write-denied-after-expiry.png) | After reauthenticating following the scheduled end, the pilot attempted to merge `zt-pim-test=expiry-retest`. Azure returned `AuthorizationFailed` for `Microsoft.Resources/tags/write` on `rg-zt-pim-lab`. The screenshot shows the pilot alias, operation, scope and denial. |

**PASS for the post-expiry write denial.** The Azure activation readback established the scheduled end, and the operator captured the denied retry afterward. A write without an active activation was tested the next day.

## Write without an active activation, 2026-12-24

The operator signed in as the pilot and attempted to merge `zt-pim-test=before-activation` without activating the role. Azure returned `AuthorizationFailed` for `Microsoft.Resources/tags/write` ([screenshot](13-pilot-tag-write-denied-before-activation.png), cropped to remove a repeated copy of the error). The screenshot has no timestamp.

An Azure readback at 14:20 UTC listed one self-activation on this scope, created on 2026-12-23 at 19:49 UTC with a duration of one hour, and an eligible assignment valid until 2026-12-30. No activation was therefore active.

# 03 — Conditional Access

This root prepares `azuread_conditional_access_policy.pilot_mfa` in `pilot_mfa.tf`. Its Entra display name is `CA-ReportOnly-Pilot-Require-MFA-Pilot-Lab`. The policy evaluates the MFA control for `grp-zt-ca-pilot` when the selected target resource is `app-zt-mfa-pilot-lab`. It is fixed to Report-only. The root does not manage existing tenant policies or the underlying group and application.

| Argument | Scope |
| --- | --- |
| `state` | `enabledForReportingButNotEnforced` |
| `included_groups` | Object ID of the pilot security group |
| `included_applications` | Application (client) ID of the lab app |
| `client_app_types` | `all` for the targeted group and application |
| `built_in_controls` | `mfa` |

## Reproduce the plan

1. Deploy the foundation and verify the lab enterprise application and its group assignment. Review the pilot group's direct and transitive members before each apply. Keep administrators and emergency accounts outside the pilot population.
2. Authenticate Azure CLI in the intended lab tenant. The operator requires access to the state container and a supported Entra role for policy creation. For a live rollout, verify emergency recovery readiness before permitting an enforcement change.
3. Copy `backend.hcl.example` to ignored `backend.hcl`. Reuse the approved private identity state container with the dedicated key `03-conditional-access.terraform.tfstate`. Copy `terraform.tfvars.example` to ignored `terraform.tfvars`. Use the pilot group object ID from the foundation `security_groups` output and the lab app's Application (client) ID from its registration. This root does not read the foundation state.
4. Run `terraform init -reconfigure -backend-config=backend.hcl`, `terraform fmt -check`, `terraform validate` and `terraform plan -input=false -detailed-exitcode`. Review the plan before any apply. A first deployment should create exactly the policy above. Recheck that the scope is one group and one application, with the Report-only state and MFA as the sole grant control.

## Validation after an approved apply

1. Read the policy back in Graph or Entra. Verify its state, scope and MFA control, then run an idempotency plan.
2. Use What If with the pilot and the lab application. Repeat with an approved user outside the group, and with an alternate resource for the pilot. Record each result for this policy separately.
3. Perform an interactive test and correlate the policy's **Report-only** result with the event's target resource. The OIDC baseline identified the lab app as client and Microsoft Graph as resource. This baseline does not establish that the policy targeting the lab application will match. If it does not match, record the result and investigate a resource-targeted lab test separately.
4. Record any MFA claim or user action requirement shown by the policy. Before considering enforcement, verify two dedicated recovery identities, permanent active role assignments, independent authentication methods, exclusions from enforced restrictions, alerting and recovery exercises. See the [preflight evidence](../../../evidence/T-06-pilot-mfa/06-conditional-access-preflight.md).

- [HashiCorp AzureAD provider — Conditional Access policy](https://registry.terraform.io/providers/hashicorp/azuread/3.10.0/docs/resources/conditional_access_policy)
- [Microsoft Learn — Report-only evaluation](https://learn.microsoft.com/en-us/entra/identity/conditional-access/concept-conditional-access-report-only)

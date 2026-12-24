# Stack 09 - Security monitoring

This root alerts on interactive sign-ins by the two emergency access accounts. It owns a user-assigned identity, a Log Analytics Reader assignment on the target workspace, an email action group and a severity 1 scheduled query rule. It does not manage the workspace or the Entra diagnostic settings that export `SigninLogs`.

The rule runs every five minutes over a fifteen-minute window, so one sign-in can fire it more than once.

## Deployments

| Deployment | State key | Inputs | Status |
| --- | --- | --- | --- |
| Existing lab workspace | `09-security-monitoring.terraform.tfstate` | `terraform.tfvars` | Deployed and tested ([T-06.EA](../../../evidence/T-06-pilot-mfa/08-emergency-passkey-preflight.md)) |
| Central management workspace | `09-security-monitoring-management.terraform.tfstate` | `terraform.tfvars` plus `management.tfvars` | Deployed and tested ([T-13](../../../evidence/T-13-central-security-monitoring/)) |

The central deployment runs in parallel so that emergency access stays monitored until the new alert is verified.

## Central deployment

Before planning, confirm that `SigninLogs` arrive in the central workspace. `management.tfvars` is Git-ignored and overrides `subscription_id`, `resource_group_name`, `location` and `workspace_resource_id`. A separate `TF_DATA_DIR` keeps the backend of the existing deployment untouched.

Run from this folder in PowerShell:

```powershell
$env:TF_DATA_DIR = ".terraform/management"
terraform init -backend-config=backend.hcl -backend-config="key=09-security-monitoring-management.terraform.tfstate"
terraform plan -var-file=management.tfvars -out=central.tfplan
terraform apply central.tfplan
terraform plan -var-file=management.tfvars -detailed-exitcode
Remove-Item Env:TF_DATA_DIR
```

Review the plan before applying. A first deployment adds four resources and changes or destroys none. The subscription needs the `Microsoft.ManagedIdentity` and `Microsoft.AlertsManagement` resource providers registered. Saved plans contain sensitive values and must stay out of Git.

## Retiring the old deployment

Remove the deployment on the existing lab workspace only after every check in T-13 has passed. Review a destroy plan for the original state key first.

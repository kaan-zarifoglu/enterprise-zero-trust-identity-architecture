# Stack 05 - Identity Governance

This root manages the monthly access review definition for `grp-zt-ca-pilot` with Microsoft Graph v1.0. Use the existing group object ID from Stack 01. The [completed one-time review](../../../evidence/T-08-identity-governance-access-review/README.md) remains the manual lab run.

The review starts on the first of each month and stays open for seven days. The designated reviewer submits a decision in My Access with justification required. Automatic application, default decisions, recommendations, and email notifications are disabled for the recurring lab review.

## Plan and verify

1. Use the local `backend.hcl` and `terraform.tfvars` or copy their examples and supply lab values. Use a future first-of-month date for the first deployment. Preserve that date after deployment.
2. Authenticate the backend to the existing `tfstate-identity` container using an identity with blob data access. This stack uses `05-identity-governance.terraform.tfstate`.
3. Use a Microsoft Graph deployment identity with consent for `AccessReview.ReadWrite.All`. A delegated user also needs a supported Entra role. Verify that the deployment identity can list review definitions before applying.
4. Run `terraform init -backend-config=backend.hcl`, `terraform validate`, and `terraform plan` from this folder. For a first deployment, expect a single new review definition. Check the target group, reviewer, dates, and completion behavior.
5. After deployment, read back the definition in Entra and run a second `terraform plan -detailed-exitcode`. Exit code 0 confirms a no-change plan. If Graph normalizes the scope or reviewer query, compare the effective values before applying any proposed change.

See the [Graph create permissions](https://learn.microsoft.com/en-us/graph/api/accessreviewset-post-definitions) and the [provider issue for normalized queries](https://github.com/microsoft/terraform-provider-msgraph/issues/110).

## Lab deployment verification

On 2026-12-23 Terraform applied one addition. An app-only Microsoft Graph readback confirmed the target group, designated reviewer, monthly recurrence, seven-day duration, required justification, and disabled automatic application. The first instance was scheduled for 2027-01-01 08:00 UTC through 2027-01-08 08:00 UTC and was **NotStarted** at readback.

The initial repeat plan showed differences in the query paths and recurrence day returned by Graph. The configuration now uses the returned query paths and recurrence value. The final refreshed plan reported **No changes** with exit code 0. No second apply was needed.

## Local certificate authentication

The lab app is `zt-terraform-identity-governance`. Its public certificate is registered in Entra and its private key is in the Windows current-user Personal certificate store. The Azure backend continues to authenticate through the existing Azure CLI session.

Run these commands from this stack in PowerShell. Use the app's **Application (client) ID**.

```powershell
$clientId = '<application-client-id>'
$tenantId = (Select-String -Path .\terraform.tfvars -Pattern '^tenant_id\s*=\s*"([^"]+)"').Matches[0].Groups[1].Value
$certificates = @(Get-ChildItem Cert:\CurrentUser\My | Where-Object {
  $_.Subject -eq 'CN=zt-terraform-identity-governance' -and
    $_.HasPrivateKey -and $_.NotBefore -le (Get-Date) -and $_.NotAfter -gt (Get-Date)
})
if ($certificates.Count -ne 1) { throw 'Expected exactly one usable Stack 05 certificate.' }
$certificate = $certificates[0]

Connect-MgGraph -ClientId $clientId -TenantId $tenantId -CertificateThumbprint $certificate.Thumbprint -ContextScope Process -NoWelcome -ErrorAction Stop
try {
  $context = Get-MgContext
  if ($context.AuthType -ne 'AppOnly' -or $context.ClientId -ne $clientId) { throw 'Unexpected Graph identity.' }
  $null = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/identityGovernance/accessReviews/definitions' -ErrorAction Stop
  'Graph access review read succeeded.'
} finally {
  Disconnect-MgGraph | Out-Null
}
```

For a local Terraform plan, run the wrapper from this stack. It supplies the certificate to the Graph provider for the run, keeps backend authentication on Azure CLI, and removes the temporary bundle and credential variables afterward.

```powershell
powershell.exe -NoProfile -File .\Invoke-ReviewPlan.ps1
```


See the [Graph PowerShell certificate sign-in](https://learn.microsoft.com/en-us/powershell/microsoftgraph/authentication-commands) and the [Terraform Graph provider certificate requirements](https://registry.terraform.io/providers/microsoft/msgraph/latest/docs/guides/service_principal_client_certificate).

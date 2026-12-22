# Pilot OIDC baseline

This local ASP.NET Core app verifies an interactive Microsoft Entra sign-in for the pilot enterprise application. It listens on `https://localhost:5001` and uses the existing Web callback `https://localhost:5001/signin-oidc`.

The app uses Microsoft.Identity.Web with the authorization code flow and PKCE. It requests `openid` and `profile`. The protected page displays a fixed success message and the application name. It does not display identity claims or save tokens in the session cookie.

## Preparation

- Use a supported .NET 10 SDK and a trusted ASP.NET Core HTTPS development certificate. Run `dotnet dev-certs https --check --trust` to verify it. If needed, run `dotnet dev-certs https --trust` and accept the local certificate trust prompt.
- The app registration must be single-tenant with the Web redirect URI above. The matching enterprise application requires assignment. `grp-zt-ca-pilot` has the Default Access assignment.
- Provide the existing app's identifiers through `AzureAd__TenantId` and `AzureAd__ClientId`. For this short lab session, provide an approved, expiring credential through `AzureAd__ClientSecret` in the app process environment. Keep the value out of commands, files, shell history, screenshots and Git. Remove the credential from the app registration after testing.

Build from this directory with `dotnet restore --locked-mode` and `dotnet build --no-restore`. With the required environment variables available to the process, start with `dotnet run --no-build --no-launch-profile`.

## Pilot-only consent

After deploying the identity foundation and pilot group assignment with Terraform, run the [consent script](../../scripts/Invoke-PilotOidcConsent.ps1) from the repository root in PowerShell 7.4 or newer. Use your own lab tenant, app registration Client ID, pilot user Object ID and group Object ID. These values can be copied from the respective Entra overview pages. Keep actual identifiers out of published evidence.

Sign in to Azure CLI with the authorized lab administrator in that tenant. The administrator's delegated Microsoft Graph session needs permission to read the application, group, membership, user and grants. Creating a grant requires `DelegatedPermissionGrant.ReadWrite.All` and a supported Entra role. That administrative permission belongs to the operator's tooling. The pilot app receives only `openid` and `profile`.

```powershell
$consentInputs = @{
    TenantId          = Read-Host 'Lab tenant ID'
    ClientId          = Read-Host 'Lab application client ID'
    PilotObjectId     = Read-Host 'Pilot user object ID'
    PilotGroupObjectId = Read-Host 'Pilot group object ID'
}

./scripts/Invoke-PilotOidcConsent.ps1 @consentInputs
./scripts/Invoke-PilotOidcConsent.ps1 @consentInputs -Apply -WhatIf
```

After reviewing the preview and obtaining approval, run the same command with `-Apply` and accept the PowerShell confirmation. It creates a `Principal` grant for the specified user and verifies the result. Run the preflight again to verify an existing matching grant. The script stops when it encounters a different existing grant.

- [Microsoft Learn — Grant consent on behalf of a single user](https://learn.microsoft.com/en-us/entra/identity/enterprise-apps/grant-consent-single-user)
- [Microsoft Graph — Create a delegated permission grant](https://learn.microsoft.com/en-us/graph/api/oauth2permissiongrant-post?view=graph-rest-1.0)

## Interactive baseline

1. Open a fresh private browser window at `https://localhost:5001`. Select **Sign in with Microsoft Entra ID**, use the assigned pilot account, and record the time in UTC. If Entra requests admin consent, record the error privately and stop the test for review.
2. Verify that the app shows **OIDC sign-in succeeded**. Capture only that page if desired.
3. In a separate administrator session, open Entra ID → Monitoring & health → Sign-in logs. Filter for the application, the pilot and the test time. Open the matching interactive event and record the sign-in status, authentication requirement, authentication method and result from **Authentication Details**, plus the result from **Conditional Access**. If the event is delayed, refresh after a short wait.
4. Crop and redact account data, all identifiers, IP address, location and device details before publishing. Retain the application name, timestamp, outcome and relevant controls. Close the private browser session after recording the result.

Record the observed authentication requirement and method in [T-06](../../evidence/T-06-pilot-mfa/README.md). Treat policy evaluation and MFA enforcement as separate tests.

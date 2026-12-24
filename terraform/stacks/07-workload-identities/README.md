# Stack 07 - GitHub workload identity

This root provisions a single-tenant Entra application, its service principal, and a GitHub Actions federated credential. The trust matches the immutable OIDC subject for the repository's `zt-lab` environment. The lab tests token exchange without granting the workload Azure RBAC or Microsoft Graph application permissions.

## Plan and test

1. Use the separate backend key `07-workload-identities.terraform.tfstate`. Confirm the subject prefix with `gh api repos/<owner>/<repository>/actions/oidc/customization/sub` and append `:environment:zt-lab`.
2. Verify that the first Terraform plan contains only the application registration, service principal, and federated credential.
3. Before applying, create the GitHub environment `zt-lab` with selected deployment branches and tags. Allow only the branch `main` and no tags. After apply, configure the environment secrets `ZT_OIDC_CLIENT_ID` and `ZT_OIDC_TENANT_ID` using the respective Terraform outputs. Secrets are used so that the identifiers are masked in workflow logs.
4. Publish the workflow to `main` through the repository's normal review process. Run **Entra workload identity OIDC check** manually from `main`. The workflow verifies a service principal sign-in and requests an Azure Resource Manager token without printing it.
5. Verify the credential configuration, the successful workflow run and a refreshed Terraform plan with no changes.

See the [GitHub OIDC subject reference](https://docs.github.com/en/actions/reference/security/oidc) and [Microsoft Entra GitHub federation guide](https://learn.microsoft.com/en-us/entra/workload-id/workload-identity-federation-create-trust?pivots=identity-wif-app-reg-github-actions).

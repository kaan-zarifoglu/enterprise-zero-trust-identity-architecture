output "github_client_id" {
  description = "Client ID to set in the GitHub Actions zt-lab environment variable ZT_OIDC_CLIENT_ID."
  value       = azuread_application_registration.github_oidc_lab.client_id
}

output "github_tenant_id" {
  description = "Tenant ID to set in the GitHub Actions zt-lab environment variable ZT_OIDC_TENANT_ID."
  value       = var.tenant_id
}

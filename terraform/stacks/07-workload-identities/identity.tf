# Workload identity without client secrets, Azure roles or Graph permissions.
resource "azuread_application_registration" "github_oidc_lab" {
  display_name     = "ZT Lab - GitHub Workload Identity"
  sign_in_audience = "AzureADMyOrg"
}

resource "azuread_service_principal" "github_oidc_lab" {
  client_id = azuread_application_registration.github_oidc_lab.client_id
}

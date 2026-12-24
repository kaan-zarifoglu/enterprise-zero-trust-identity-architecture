# Trusts GitHub tokens for one exact subject: this repository and its zt-lab environment.
resource "azuread_application_federated_identity_credential" "github_main" {
  application_id = azuread_application_registration.github_oidc_lab.id
  display_name   = "github-main"
  description    = "GitHub Actions OIDC trust for the zt-lab environment restricted to main."
  issuer         = "https://token.actions.githubusercontent.com"
  audiences      = ["api://AzureADTokenExchange"]
  subject        = var.github_oidc_subject
}

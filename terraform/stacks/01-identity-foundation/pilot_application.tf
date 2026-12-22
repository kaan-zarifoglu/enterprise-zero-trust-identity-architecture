# Implement azuread_application.pilot_mfa_lab for the Conditional Access MFA lab.
# Display name: app-zt-mfa-pilot-lab
# Sign-in audience: AzureADMyOrg
# Owner: the authorised lab deployment user resolved by the existing data source.
# Web sign-in redirect URI: https://localhost:5001/signin-oidc
# The local app will use Microsoft.Identity.Web and the authorization code flow.
# Add the service principal and scoped access in a separate reviewed step.
resource "azuread_application" "pilot_mfa_lab" {
  display_name     = "app-zt-mfa-pilot-lab"
  sign_in_audience = "AzureADMyOrg"
  owners           = [data.azuread_client_config.current.object_id]
  web {
    redirect_uris = ["https://localhost:5001/signin-oidc"]
  }
}
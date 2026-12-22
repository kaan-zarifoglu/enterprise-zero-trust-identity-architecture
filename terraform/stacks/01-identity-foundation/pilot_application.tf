# Implement azuread_application.pilot_mfa_lab for the Conditional Access MFA lab.
# Display name: app-zt-mfa-pilot-lab
# Sign-in audience: AzureADMyOrg
# Owner: the authorised lab deployment user resolved by the existing data source.
# Web sign-in redirect URI: https://localhost:5001/signin-oidc
# The local app will use Microsoft.Identity.Web and the authorization code flow.
resource "azuread_application" "pilot_mfa_lab" {
  display_name     = "app-zt-mfa-pilot-lab"
  sign_in_audience = "AzureADMyOrg"
  owners           = [data.azuread_client_config.current.object_id]
  web {
    redirect_uris = ["https://localhost:5001/signin-oidc"]
  }
}

# Require explicit assignment before granting the pilot group access.
resource "azuread_service_principal" "pilot_mfa_lab" {
  client_id                    = azuread_application.pilot_mfa_lab.client_id
  account_enabled              = true
  app_role_assignment_required = true
  owners                       = [data.azuread_client_config.current.object_id]
}

resource "azuread_app_role_assignment" "pilot_mfa_lab_ca_pilot" {
  # Default access for an application with no custom app roles.
  app_role_id         = "00000000-0000-0000-0000-000000000000"
  principal_object_id = azuread_group.security_groups["ca_pilot"].object_id
  resource_object_id  = azuread_service_principal.pilot_mfa_lab.object_id
}

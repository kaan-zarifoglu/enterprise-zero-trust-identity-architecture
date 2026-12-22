# Implement azuread_user.pilot_employee as the dedicated cloud-only lab user.
# Use display name ZT Pilot Employee 01 and UPN zt-pilot-01 at the approved managed domain.
# Create the account disabled; review policy targeting and onboarding before enabling it.
# Supply the initial password through var.pilot_initial_password; never hardcode it.
# Group memberships, licences and role assignments are separate reviewed steps.
resource "azuread_user" "pilot_employee" {
  display_name            = "ZT Pilot Employee 01"
  user_principal_name     = "zt-pilot-01@${var.pilot_domain_name}"
  usage_location          = var.pilot_usage_location
  password                = var.pilot_initial_password
  mail_nickname           = "zt-pilot-01"
  account_enabled         = false
  force_password_change   = true
  disable_strong_password = false



}
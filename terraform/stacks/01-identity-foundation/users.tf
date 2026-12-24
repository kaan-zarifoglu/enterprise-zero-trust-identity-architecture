# Cloud-only pilot account. The initial password is supplied at runtime and is
# stored in Terraform state, so access to the state has to be restricted.
resource "azuread_user" "pilot_employee" {
  display_name            = "ZT Pilot Employee 01"
  user_principal_name     = "zt-pilot-01@${var.pilot_domain_name}"
  usage_location          = var.pilot_usage_location
  password                = var.pilot_initial_password
  mail_nickname           = "zt-pilot-01"
  account_enabled         = true
  force_password_change   = true
  disable_strong_password = false
}

# Implement azuread_group.license_entra_p2 as one dedicated assigned-membership group.
# Entra display name: grp-zt-license-entra-p2
# Description: Approved users entitled to Microsoft Entra ID P2 through group-based licensing.
# Use a security-enabled, non-mail-enabled, non-role-assignable group.
# Set explicit ownership to the authorised lab deployment user and keep members empty initially.
# Keep this entitlement group separate from policy-population groups and RBAC groups.
# Add the pilot directly only in the later reviewed membership step.
# Manage membership through this resource's members argument, not azuread_group_member.
resource "azuread_group" "license_entra_p2" {
  display_name     = "grp-zt-license-entra-p2"
  description      = "Approved users entitled to Microsoft Entra ID P2 through group-based licensing."
  security_enabled = true
  mail_enabled     = false
  types            = []
  owners           = [data.azuread_client_config.current.object_id]
  members = [
    azuread_user.pilot_employee.object_id
  ]
  prevent_duplicate_names = true
  assignable_to_role      = false
}

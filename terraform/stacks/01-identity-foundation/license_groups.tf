# Dedicated licence groups, kept separate from policy and RBAC groups.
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

resource "azuread_group" "license_intune_plan_1" {
  count = var.intune_plan_1_sku_id == null ? 0 : 1

  display_name            = "grp-zt-license-intune-plan1"
  description             = "Intune Plan 1 entitlement for the Windows device trust pilot."
  security_enabled        = true
  mail_enabled            = false
  owners                  = [data.azuread_client_config.current.object_id]
  members                 = [azuread_user.pilot_employee.object_id]
  prevent_duplicate_names = true
  assignable_to_role      = false
}

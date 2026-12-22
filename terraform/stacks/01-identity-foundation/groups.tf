# Implement the ordinary Entra security groups using the stable input map.
# Enroll only the dedicated pilot user in the Conditional Access population.
resource "azuread_group" "security_groups" {
  for_each                = var.security_groups
  display_name            = each.value.display_name
  description             = each.value.description
  security_enabled        = true
  mail_enabled            = false
  types                   = []
  assignable_to_role      = false
  owners                  = [data.azuread_client_config.current.object_id]
  members                 = each.key == "ca_pilot" ? [azuread_user.pilot_employee.object_id] : []
  prevent_duplicate_names = true
}

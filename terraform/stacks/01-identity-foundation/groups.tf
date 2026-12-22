# Implement the ordinary Entra security groups using the stable input map.
# Keep membership empty and avoid privileged roles or additional access grants.
resource "azuread_group" "security_groups" {
  for_each                = var.security_groups
  display_name            = each.value.display_name
  description             = each.value.description
  security_enabled        = true
  mail_enabled            = false
  types                   = []
  assignable_to_role      = false
  owners                  = [data.azuread_client_config.current.object_id]
  members                 = []
  prevent_duplicate_names = true
}

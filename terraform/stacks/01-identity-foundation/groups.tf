# Security groups for identity populations and policy targeting.
# Terraform owns the complete member list of each group.
resource "azuread_group" "security_groups" {
  for_each           = var.security_groups
  display_name       = each.value.display_name
  description        = each.value.description
  security_enabled   = true
  mail_enabled       = false
  types              = []
  assignable_to_role = false
  owners             = [data.azuread_client_config.current.object_id]
  members = compact([
    each.key == "ca_pilot" ? azuread_user.pilot_employee.object_id : null,
    each.key == "external_collaboration" ? var.external_collaboration_guest_object_id : null,
  ])
  prevent_duplicate_names = true
}

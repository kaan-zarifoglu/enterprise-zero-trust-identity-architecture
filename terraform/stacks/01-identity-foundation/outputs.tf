output "security_groups" {
  description = "Entra security group object IDs and display names keyed by stable identity foundation group keys."

  value = {
    for key, group in azuread_group.security_groups : key => {
      object_id    = group.object_id
      display_name = group.display_name
    }
  }
}

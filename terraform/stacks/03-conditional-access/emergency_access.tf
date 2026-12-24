# Group for the two emergency access accounts, protected against accidental deletion.
variable "emergency_access_member_object_ids" {
  description = "Object IDs of the two emergency access accounts. An empty set leaves the group unconfigured for a fresh lab."
  type        = set(string)
  default     = []
  nullable    = false

  validation {
    condition = (
      contains([0, 2], length(var.emergency_access_member_object_ids)) &&
      alltrue([
        for id in var.emergency_access_member_object_ids :
        can(regex("^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$", id)) && id != "00000000-0000-0000-0000-000000000000"
      ]) &&
      length(toset([for id in var.emergency_access_member_object_ids : lower(id)])) == length(var.emergency_access_member_object_ids)
    )
    error_message = "Supply exactly two distinct emergency account object IDs, or leave the set empty for a fresh lab."
  }
}

data "azuread_client_config" "current" {
  count = length(var.emergency_access_member_object_ids) == 2 ? 1 : 0
}

resource "azuread_group" "emergency_access" {
  count                   = length(var.emergency_access_member_object_ids) == 2 ? 1 : 0
  display_name            = "grp-zt-emergency-access"
  description             = "Target group for the two dedicated lab emergency access accounts."
  security_enabled        = true
  mail_enabled            = false
  assignable_to_role      = false
  prevent_duplicate_names = true
  owners                  = [data.azuread_client_config.current[0].object_id]
  members                 = var.emergency_access_member_object_ids

  lifecycle {
    prevent_destroy = true
  }
}

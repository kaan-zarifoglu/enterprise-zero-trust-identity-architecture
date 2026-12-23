variable "tenant_id" {
  description = "Microsoft Entra tenant ID for the lab."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$", var.tenant_id)) && var.tenant_id != "00000000-0000-0000-0000-000000000000"
    error_message = "Use the actual lab tenant ID."
  }
}

variable "pilot_group_object_id" {
  description = "Object ID of the identity foundation security group grp-zt-ca-pilot."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$", var.pilot_group_object_id)) && var.pilot_group_object_id != "00000000-0000-0000-0000-000000000000"
    error_message = "Use the actual object ID of grp-zt-ca-pilot."
  }
}

variable "pilot_app_client_id" {
  description = "Application (client) ID of app-zt-mfa-pilot-lab."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$", var.pilot_app_client_id)) && var.pilot_app_client_id != "00000000-0000-0000-0000-000000000000"
    error_message = "Use the actual application client ID of app-zt-mfa-pilot-lab."
  }
}

variable "pilot_mfa_enforced" {
  description = "Enable enforcement for the scoped lab MFA pilot."
  type        = bool
  default     = false
  nullable    = false
}
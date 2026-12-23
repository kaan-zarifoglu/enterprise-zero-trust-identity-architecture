variable "tenant_id" {
  description = "Microsoft Entra tenant ID for the monitoring subscription."
  type        = string
  nullable    = false
}

variable "subscription_id" {
  description = "Azure subscription ID for the monitoring resources."
  type        = string
  nullable    = false
}

variable "resource_group_name" {
  description = "Existing resource group for the monitoring resources."
  type        = string
  nullable    = false
}

variable "location" {
  description = "Azure region for the monitoring resources."
  type        = string
  nullable    = false
}

variable "workspace_resource_id" {
  description = "Azure Resource Manager ID of the existing Log Analytics workspace."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("(?i)^/subscriptions/[0-9a-f-]{36}/resourceGroups/[^/]+/providers/Microsoft\\.OperationalInsights/workspaces/[^/]+$", var.workspace_resource_id))
    error_message = "Use the full Azure resource ID of the Log Analytics workspace."
  }
}

variable "emergency_account_object_ids" {
  description = "Object IDs of the two emergency access accounts in the configured tenant."
  type        = set(string)
  nullable    = false

  validation {
    condition = (
      length(toset([for id in var.emergency_account_object_ids : lower(id)])) == 2 &&
      alltrue([
        for id in var.emergency_account_object_ids :
        can(regex("^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$", id)) && id != "00000000-0000-0000-0000-000000000000"
      ])
    )
    error_message = "Provide exactly two distinct, nonzero Entra user object IDs."
  }
}

variable "alert_email" {
  description = "Approved lab mailbox for emergency account sign-in alerts."
  type        = string
  nullable    = false
  sensitive   = true

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.alert_email))
    error_message = "Provide a valid email address for the lab alert recipient."
  }
}

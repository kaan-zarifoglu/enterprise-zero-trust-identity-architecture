variable "tenant_id" {
  description = "Microsoft Entra tenant ID for the lab."
  type        = string
  nullable    = false
}

variable "subscription_id" {
  description = "Subscription ID for the isolated PIM lab resource group."
  type        = string
  nullable    = false
}

variable "resource_group_name" {
  description = "Dedicated empty resource group for the tag test."
  type        = string
  default     = "rg-zt-pim-lab"
}

variable "location" {
  description = "Azure region for the lab resource group."
  type        = string
  nullable    = false
}

variable "operator_object_id" {
  description = "Entra user object ID of the eligible operator."
  type        = string
  nullable    = false
}

variable "approver_object_id" {
  description = "Entra user object ID of the activation approver."
  type        = string
  nullable    = false

  validation {
    condition     = lower(trimspace(var.approver_object_id)) != lower(trimspace(var.operator_object_id))
    error_message = "The operator and approver must be distinct users."
  }
}

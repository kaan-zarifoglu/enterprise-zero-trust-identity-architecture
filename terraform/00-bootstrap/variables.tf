variable "tenant_id" {
  description = "Microsoft Entra tenant ID of the authorised lab."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.tenant_id)) && var.tenant_id != "00000000-0000-0000-0000-000000000000"
    error_message = "Provide a real tenant GUID."
  }
}

variable "subscription_id" {
  description = "Subscription ID of the existing platform management subscription."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.subscription_id)) && var.subscription_id != "00000000-0000-0000-0000-000000000000"
    error_message = "Provide the existing management subscription GUID."
  }
}

variable "resource_group_name" {
  description = "Name of the existing Landing Zone state resource group."
  type        = string
  default     = "rg-alz-tfstate-weu"
  nullable    = false
}

variable "storage_account_name" {
  description = "Name of the existing, Entra-authenticated state storage account."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name)) && var.storage_account_name != "replacewithstateaccount"
    error_message = "Provide the real existing storage account name (3-24 lowercase letters/digits)."
  }
}

variable "state_container_name" {
  description = "Name of the new private state container dedicated to the identity project."
  type        = string
  default     = "tfstate-identity"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", var.state_container_name)) && !strcontains(var.state_container_name, "--") && var.state_container_name != "tfstate"
    error_message = "Use a valid container name distinct from the existing Landing Zone tfstate container."
  }
}

variable "state_writer_principal_id" {
  description = "Object (principal) ID of the explicitly authorised identity for access to the new state container."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.state_writer_principal_id)) && var.state_writer_principal_id != "00000000-0000-0000-0000-000000000000"
    error_message = "Provide the object ID of the approved state writer, not an application client ID."
  }
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID of the authorised identity lab."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.tenant_id)) && var.tenant_id != "00000000-0000-0000-0000-000000000000"
    error_message = "Provide a real tenant GUID."
  }
}

variable "security_groups" {
  description = "Non-privileged, assigned-membership security groups for lab policy targeting."
  type = map(object({
    display_name = string
    description  = string
  }))
  nullable = false

  default = {
    employees = {
      display_name = "grp-zt-employees"
      description  = "Employee identity population for lab access policies."
    }
    it_operators = {
      display_name = "grp-zt-it-operators"
      description  = "IT operations population; group membership alone grants no privileged role."
    }
    ca_pilot = {
      display_name = "grp-zt-ca-pilot"
      description  = "Controlled Conditional Access pilot population."
    }
    external_collaboration = {
      display_name = "grp-zt-external-collaboration"
      description  = "Target group for future external collaboration governance."
    }
  }

  validation {
    condition = (
      length(var.security_groups) > 0 &&
      alltrue([for group in values(var.security_groups) : can(regex("^grp-zt-[a-z0-9]+(-[a-z0-9]+)*$", group.display_name)) && trimspace(group.description) != ""]) &&
      length(distinct([for group in values(var.security_groups) : group.display_name])) == length(var.security_groups)
    )
    error_message = "Use unique lowercase grp-zt- group names and non-empty descriptions."
  }
}
variable "pilot_domain_name" {
  description = "Verified, managed Entra domain for the dedicated cloud-only pilot account; prefer the tenant onmicrosoft.com domain."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z0-9]+([.-][a-z0-9]+)*[.][a-z]{2,}$", var.pilot_domain_name))
    error_message = "Provide a lowercase verified managed domain without an @ sign or UPN prefix. Domain verification must be checked separately."
  }
}

variable "external_collaboration_guest_object_id" {
  description = "Object ID of the accepted Stack 06 lab guest to add to grp-zt-external-collaboration."
  type        = string
  default     = null

  validation {
    condition = var.external_collaboration_guest_object_id == null ? true : (
      can(regex("^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$", var.external_collaboration_guest_object_id))
    )
    error_message = "Use an Entra guest object ID in UUID format."
  }
}

variable "pilot_usage_location" {
  description = "Actual pilot user usage location as an ISO 3166-1 alpha-2 country code; required before future licence assignment."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[A-Z]{2}$", var.pilot_usage_location))
    error_message = "Provide the actual two-letter uppercase usage location. This syntax check does not validate country availability."
  }
}

variable "pilot_initial_password" {
  description = "Initial pilot password supplied privately at runtime. Sensitive CLI handling does not prevent storage in Terraform state and saved plans."
  type        = string
  sensitive   = true
  nullable    = false

  validation {
    condition     = length(var.pilot_initial_password) >= 20 && length(var.pilot_initial_password) <= 256
    error_message = "Use a unique initial password of 20 to 256 characters that also satisfies the tenant password policy."
  }
}
variable "entra_p2_sku_id" {
  description = "Product SKU ID verified as AAD_PREMIUM_P2 in the approved tenant for group-based licensing. Recheck capacity before enrolling users."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.entra_p2_sku_id)) && var.entra_p2_sku_id != "00000000-0000-0000-0000-000000000000"
    error_message = "Provide the verified P2 product SKU GUID. Syntax validation does not establish product identity or available seats."
  }
}

variable "intune_plan_1_sku_id" {
  description = "SKU ID of the enabled INTUNE_A product in this tenant. Leave null to omit pilot Intune licensing."
  type        = string
  default     = null

  validation {
    condition = var.intune_plan_1_sku_id == null ? true : (
      can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.intune_plan_1_sku_id)) &&
      var.intune_plan_1_sku_id != "00000000-0000-0000-0000-000000000000"
    )
    error_message = "Use the INTUNE_A SKU ID of an enabled subscription in the lab tenant."
  }
}

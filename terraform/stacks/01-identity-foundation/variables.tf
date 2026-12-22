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

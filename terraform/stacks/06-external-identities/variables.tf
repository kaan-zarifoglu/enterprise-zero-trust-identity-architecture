variable "tenant_id" {
  description = "Microsoft Entra tenant ID for the external identity lab."
  type        = string
  nullable    = false
}

variable "guest_email_address" {
  description = "Email address of the external test account used for the single B2B guest invitation."
  type        = string
  nullable    = false
  sensitive   = true

  validation {
    condition     = can(regex("^[^@[:space:]]+@[^@[:space:]]+[.][^@[:space:]]+$", trimspace(var.guest_email_address)))
    error_message = "Provide an email address for the lab guest."
  }
}

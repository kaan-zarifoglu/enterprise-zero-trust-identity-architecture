variable "tenant_id" {
  description = "Microsoft Entra tenant ID for the lab."
  type        = string
  nullable    = false
}

variable "graph_client_id" {
  description = "Application client ID for local Graph certificate authentication. Leave unset to use provider defaults."
  type        = string
  default     = null
}

variable "graph_client_certificate" {
  description = "Base64-encoded PKCS#12 certificate bundle for the local Graph provider."
  type        = string
  default     = null
  sensitive   = true
  ephemeral   = true
}

variable "graph_certificate_password" {
  description = "Password for the local Graph provider PKCS#12 bundle."
  type        = string
  default     = null
  sensitive   = true
  ephemeral   = true
}

variable "ca_pilot_group_object_id" {
  description = "Object ID of grp-zt-ca-pilot from the identity foundation stack."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$", var.ca_pilot_group_object_id))
    error_message = "Use the Entra group object ID in UUID format."
  }
}

variable "reviewer_object_id" {
  description = "Object ID of the designated Entra user who reviews pilot membership."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$", var.reviewer_object_id))
    error_message = "Use the reviewer's Entra user object ID in UUID format."
  }
}

variable "review_start_date" {
  description = "First day of the initial review month in YYYY-MM-DD format. Use a future date for a new review."
  type        = string
  nullable    = false

  validation {
    condition = (
      can(regex("^[0-9]{4}-(0[1-9]|1[0-2])-01$", var.review_start_date)) &&
      can(formatdate("YYYY-MM-DD", "${var.review_start_date}T00:00:00Z"))
    )
    error_message = "Use the first day of a month in YYYY-MM-DD format."
  }
}

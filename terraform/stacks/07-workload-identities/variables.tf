variable "tenant_id" {
  description = "Microsoft Entra tenant ID for the workload identity lab."
  type        = string
  nullable    = false
}

variable "github_oidc_subject" {
  description = "Exact immutable GitHub OIDC subject for the repository's zt-lab environment."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^repo:[A-Za-z0-9-]+@[0-9]+/[A-Za-z0-9_.-]+@[0-9]+:environment:zt-lab$", var.github_oidc_subject))
    error_message = "Use the repository's GitHub subject prefix with owner and repository IDs, followed by :environment:zt-lab."
  }
}

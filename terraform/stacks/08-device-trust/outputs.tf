output "device_trust_policy_id" {
  description = "Object ID of the Windows pilot report-only policy."
  value       = azuread_conditional_access_policy.pilot_device_trust.id
}

output "device_trust_policy_state" {
  description = "Conditional Access policy mode."
  value       = azuread_conditional_access_policy.pilot_device_trust.state
}

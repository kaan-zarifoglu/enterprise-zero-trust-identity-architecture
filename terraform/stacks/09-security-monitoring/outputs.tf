output "action_group_id" {
  description = "Resource ID of the emergency access action group."
  value       = azurerm_monitor_action_group.emergency_access.id
}

output "alert_identity_principal_id" {
  description = "Principal ID of the managed identity that queries the workspace."
  value       = azurerm_user_assigned_identity.emergency_access_alert.principal_id
}

output "alert_rule_id" {
  description = "Resource ID of the emergency access sign-in alert rule."
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.emergency_access_signin.id
}

# Add azurerm_monitor_scheduled_query_rules_alert_v2.emergency_access_signin here.
# Azure name: alert-zt-emergency-access-signin.
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "emergency_access_signin" {
  name                 = "alert-zt-emergency-access-signin"
  resource_group_name  = var.resource_group_name
  location             = var.location
  scopes               = [var.workspace_resource_id]
  severity             = 1
  evaluation_frequency = "PT5M"
  window_duration      = "PT15M"
  enabled              = true

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.emergency_access_alert.id]
  }

  criteria {
    query = <<-KQL
      let accounts = dynamic(${jsonencode(sort(tolist(var.emergency_account_object_ids)))});
      SigninLogs
      | where IsInteractive == true
      | where UserId in~ (accounts)
      | project TimeGenerated
    KQL

    time_aggregation_method = "Count"
    operator                = "GreaterThan"
    threshold               = 0

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  action {
    action_groups = [azurerm_monitor_action_group.emergency_access.id]
  }

  depends_on = [azurerm_role_assignment.emergency_access_log_reader]
}
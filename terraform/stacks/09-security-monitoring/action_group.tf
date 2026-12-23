# Add azurerm_monitor_action_group.emergency_access here.
# Azure name: ag-zt-emergency-access.
resource "azurerm_monitor_action_group" "emergency_access" {
  name                = "ag-zt-emergency-access"
  resource_group_name = var.resource_group_name
  short_name          = "zt-emerg"

  email_receiver {
    name                    = "lab-security-operator"
    email_address           = var.alert_email
    use_common_alert_schema = true
  }
}
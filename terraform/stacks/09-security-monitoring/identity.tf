# Add azurerm_user_assigned_identity.emergency_access_alert here.
# Azure name: id-zt-emergency-access-alert.
# Add azurerm_role_assignment.emergency_access_log_reader in this file.
resource "azurerm_user_assigned_identity" "emergency_access_alert" {
  name                = "id-zt-emergency-access-alert"
  resource_group_name = var.resource_group_name
  location            = var.location
}

resource "azurerm_role_assignment" "emergency_access_log_reader" {
  scope                = var.workspace_resource_id
  role_definition_name = "Log Analytics Reader"
  principal_id         = azurerm_user_assigned_identity.emergency_access_alert.principal_id
}
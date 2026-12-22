# Add outputs for the actual deployed state container and required backend
# configuration after implementing the managed resources. Never output keys.
output "state_resource_group_name" {
  value = data.azurerm_resources.state.resource_group_name
}

output "state_storage_account_name" {
  value = data.azurerm_resources.state.name
}

output "state_container_name" {
  value = azurerm_storage_container.identity_state.name
}

output "state_container_id" {
  value = azurerm_storage_container.identity_state.id
}

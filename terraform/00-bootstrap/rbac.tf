# Implement the state writer's least-privilege data-plane role assignment here.
# Use the new container scope and the explicitly approved principal only.
resource "azurerm_role_assignment" "identity_state_writer" {
  scope                = azurerm_storage_container.identity_state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}
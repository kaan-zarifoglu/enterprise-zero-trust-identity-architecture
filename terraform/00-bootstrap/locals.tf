locals {
  state_storage_account_id = one(data.azurerm_resources.state.resources).id
}

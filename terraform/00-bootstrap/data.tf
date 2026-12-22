# Resolve the authenticated bootstrap principal; review it before deployment.
data "azurerm_client_config" "current" {}

# Read ARM resource metadata only. The dedicated storage-account data source
# can expose access-key fields that this bootstrap does not need.
data "azurerm_resources" "state" {
  name                = var.storage_account_name
  resource_group_name = var.resource_group_name
  type                = "Microsoft.Storage/storageAccounts"

  lifecycle {
    postcondition {
      condition     = length(self.resources) == 1
      error_message = "Exactly one existing state storage account must match the configured name, group and subscription."
    }
  }
}

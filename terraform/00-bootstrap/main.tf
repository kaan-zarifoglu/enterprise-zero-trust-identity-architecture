# Private state container for the identity project inside the existing Landing Zone
# storage account. The account and the Landing Zone state container are not managed here.
resource "azurerm_storage_container" "identity_state" {
  name                  = var.state_container_name
  storage_account_id    = local.state_storage_account_id
  container_access_type = "private"

  lifecycle {
    prevent_destroy = true
  }
}

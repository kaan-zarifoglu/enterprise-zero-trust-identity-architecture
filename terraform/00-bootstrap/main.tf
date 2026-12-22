# Implement the new private identity state container here.
# Reuse local.state_storage_account_id; do not recreate or modify the account
# or the existing Landing Zone state container.
# Include protection against accidental destruction.
resource "azurerm_storage_container" "identity_state" {
  name                  = var.state_container_name
  storage_account_id    = local.state_storage_account_id
  container_access_type = "private"

  lifecycle {
    prevent_destroy = true
  }
}
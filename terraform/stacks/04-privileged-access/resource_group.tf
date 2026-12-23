# Define azurerm_resource_group.pim_lab here. Keep the group empty for the tag test.
resource "azurerm_resource_group" "pim_lab" {
  name     = var.resource_group_name
  location = var.location
}

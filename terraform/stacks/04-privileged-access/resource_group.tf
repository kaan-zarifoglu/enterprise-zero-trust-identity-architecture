# Empty resource group used as the scope for the PIM tag test.
resource "azurerm_resource_group" "pim_lab" {
  name     = var.resource_group_name
  location = var.location
}

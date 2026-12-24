# Group-based licensing. Entra provisions the member licences asynchronously,
# so no direct user licence assignments are declared.
resource "azuread_group_license" "entra_p2" {
  group_object_id = azuread_group.license_entra_p2.object_id
  sku_id          = var.entra_p2_sku_id
  disabled_plans  = []
}
resource "azuread_group_license" "intune_plan_1" {
  count = var.intune_plan_1_sku_id == null ? 0 : 1

  group_object_id = azuread_group.license_intune_plan_1[count.index].object_id
  sku_id          = var.intune_plan_1_sku_id
  disabled_plans  = []
}

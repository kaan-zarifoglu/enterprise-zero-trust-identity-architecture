# Current task: implement azuread_group_license.entra_p2.
# Target azuread_group.license_entra_p2.object_id and var.entra_p2_sku_id.
# Keep disabled_plans empty for the approved P2 product configuration.
# This file manages the licence on the group; Entra provisions member licences asynchronously.
# Do not create a direct azuread_user_license assignment for the pilot.
# Stage one empty licence group and idempotency have been verified.
# Keep the pilot disabled; membership and activation are separate reviewed steps.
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

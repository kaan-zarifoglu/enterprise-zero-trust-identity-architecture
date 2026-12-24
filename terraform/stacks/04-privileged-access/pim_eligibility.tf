# Eligible (not permanent) assignment that expires after seven days.
resource "azurerm_pim_eligible_role_assignment" "tag_contributor_operator" {
  scope              = azurerm_resource_group.pim_lab.id
  role_definition_id = data.azurerm_role_definition.tag_contributor.id
  principal_id       = var.operator_object_id
  justification      = "T-07 lab verification of time-bound Tag Contributor activation."

  schedule {
    expiration {
      duration_days = 7
    }
  }

  depends_on = [azurerm_role_management_policy.tag_contributor]
}

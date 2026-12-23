# Define azurerm_role_management_policy.tag_contributor for the lab group and require approval.
data "azurerm_role_definition" "tag_contributor" {
  name  = "Tag Contributor"
  scope = azurerm_resource_group.pim_lab.id
}

resource "azurerm_role_management_policy" "tag_contributor" {
  scope              = azurerm_resource_group.pim_lab.id
  role_definition_id = data.azurerm_role_definition.tag_contributor.id

  activation_rules {
    maximum_duration                   = "PT1H"
    require_approval                   = true
    require_justification              = true
    require_multifactor_authentication = true
    require_ticket_info                = false
    approval_stage {
      primary_approver {
        object_id = var.approver_object_id
        type      = "User"

      }
    }
  }
}

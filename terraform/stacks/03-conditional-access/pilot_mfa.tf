# MFA for the pilot group on the lab application. Report-only unless
# pilot_mfa_enforced is set.
data "azuread_group" "pilot" {
  object_id = var.pilot_group_object_id
}

data "azuread_service_principal" "lab" {
  client_id = var.pilot_app_client_id
}

resource "azuread_conditional_access_policy" "pilot_mfa" {
  display_name = "CA-ReportOnly-Pilot-Require-MFA-Pilot-Lab"
  state        = var.pilot_mfa_enforced ? "enabled" : "enabledForReportingButNotEnforced"

  conditions {
    client_app_types = ["all"]

    applications {
      included_applications = [data.azuread_service_principal.lab.client_id]
    }

    users {
      included_groups = [data.azuread_group.pilot.object_id]
    }
  }

  grant_controls {
    operator          = "OR"
    built_in_controls = ["mfa"]
  }

  lifecycle {
    precondition {
      condition     = data.azuread_group.pilot.display_name == "grp-zt-ca-pilot" && data.azuread_group.pilot.security_enabled
      error_message = "The group object ID must identify the pilot security group."
    }

    precondition {
      condition     = data.azuread_service_principal.lab.display_name == "app-zt-mfa-pilot-lab" && data.azuread_service_principal.lab.account_enabled && data.azuread_service_principal.lab.app_role_assignment_required
      error_message = "The client ID must identify the enabled lab enterprise application with assignment required."
    }
  }
}

# Compliant-device requirement for Windows sign-ins, deliberately Report-only.
data "azuread_group" "pilot" {
  object_id = var.pilot_group_object_id
}

data "azuread_service_principal" "lab" {
  client_id = var.pilot_app_client_id
}

resource "azuread_conditional_access_policy" "pilot_device_trust" {
  display_name = "CA-ReportOnly-Pilot-Require-Compliant-Windows-Device-Pilot-Lab"
  state        = "enabledForReportingButNotEnforced"

  conditions {
    client_app_types = ["all"]

    platforms {
      included_platforms = ["windows"]
    }

    applications {
      included_applications = [data.azuread_service_principal.lab.client_id]
    }

    users {
      included_groups = [data.azuread_group.pilot.object_id]
    }
  }

  grant_controls {
    operator          = "OR"
    built_in_controls = ["compliantDevice"]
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

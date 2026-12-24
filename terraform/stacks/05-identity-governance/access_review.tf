# Monthly membership review of the pilot group. Decisions are applied manually,
# because Terraform owns the group membership.
resource "msgraph_resource" "ca_pilot_membership_review" {
  url           = "identityGovernance/accessReviews/definitions"
  api_version   = "v1.0"
  update_method = "PUT"

  body = {
    displayName             = "ZT Lab - Monthly CA Pilot Membership Review"
    descriptionForAdmins    = "Recurring membership review for grp-zt-ca-pilot. Review outcomes require manual application."
    descriptionForReviewers = "Confirm whether the member still needs to participate in the Conditional Access MFA pilot. Record the reason for your decision."

    scope = {
      "@odata.type" = "#microsoft.graph.accessReviewQueryScope"
      query         = "/v1.0/groups/${var.ca_pilot_group_object_id}/transitiveMembers/microsoft.graph.user"
      queryType     = "MicrosoftGraph"
    }

    reviewers = [{
      query     = "/v1.0/users/${var.reviewer_object_id}"
      queryType = "MicrosoftGraph"
    }]

    settings = {
      autoApplyDecisionsEnabled       = false
      defaultDecisionEnabled          = false
      defaultDecision                 = "None"
      justificationRequiredOnApproval = true
      mailNotificationsEnabled        = false
      reminderNotificationsEnabled    = false
      recommendationsEnabled          = false
      instanceDurationInDays          = 7

      recurrence = {
        pattern = {
          type     = "absoluteMonthly"
          interval = 1
          # Graph uses the day in range.startDate and returns 0 here.
          dayOfMonth = 0
        }
        range = {
          type      = "noEnd"
          startDate = var.review_start_date
        }
      }
    }
  }
}

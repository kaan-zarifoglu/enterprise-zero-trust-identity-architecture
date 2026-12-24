# T-09 - Terraform-managed monthly access review

**Result: PASS for deployment, Entra readback, and a refreshed no-change plan.** Verified on 2026-12-23. The first review instance was scheduled and showed **NotStarted** at verification.

| Check | Observation | Result |
| --- | --- | --- |
| Apply the saved plan | Terraform created `msgraph_resource.ca_pilot_membership_review`. Apply summary: 1 added, 0 changed, 0 destroyed. | Pass |
| Read the deployed definition in Entra | Microsoft Graph returned `ZT Lab - Monthly CA Pilot Membership Review` with the expected `grp-zt-ca-pilot` scope and designated reviewer. | Pass |
| Verify schedule and completion settings | Monthly recurrence, seven-day duration, required justification, automatic application disabled, and default decision None. The first instance was scheduled from 2027-01-01 08:00 UTC to 2027-01-08 08:00 UTC. | Pass |
| Verify idempotency | After the local configuration was aligned with Graph's returned query paths and recurrence value, a refreshed `terraform plan -detailed-exitcode` reported no changes and exit code 0. No second apply was performed. | Pass |

## Evidence files

| Evidence | Observation |
| --- | --- |
| [Terraform apply output](01-terraform-apply.txt) | Sanitized terminal excerpt shows the creation and the summary of one addition, zero changes, and zero removals. |
| [Entra review schedule](02-entra-monthly-review-schedule.png) | Saved settings show the review name, a January 1, 2027 start, monthly recurrence, seven-day duration, and no scheduled end. |
| [Entra completion settings](03-entra-review-completion-settings.png) | Saved settings show automatic application disabled and No change if reviewers do not respond. |
| [Terraform no-change plan](04-terraform-plan-no-changes.png) | A repeat run of the certificate-authenticated wrapper in Windows PowerShell shows the review resource refresh, **No changes**, and detailed exit code **0**. |

See the [Stack 05 runbook](../../terraform/stacks/05-identity-governance/README.md) for certificate authentication and plan commands.

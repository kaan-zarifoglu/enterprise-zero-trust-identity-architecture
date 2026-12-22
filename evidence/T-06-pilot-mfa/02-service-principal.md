# T-06.SP – Pilot enterprise application

On 2026-12-22, Terraform created `azuread_service_principal.pilot_mfa_lab` for `app-zt-mfa-pilot-lab`. Microsoft Graph confirmed that the enterprise application requires assignment. It had zero incoming app-role assignments at readback. Pilot access and MFA enforcement remain untested.

## Deployment

The [configuration](../../terraform/stacks/01-identity-foundation/pilot_application.tf) belongs to the identity foundation root. Terraform 1.14.5 used the locked AzureAD provider 3.10.0 in the default workspace. Formatting and validation passed.

The approved scope was one new service principal for the existing single-tenant app, enabled and requiring assignment, with the authorised lab administrator as sole owner. The approval excluded changes to existing resources.

| UTC | Check | Observed result |
| --- | --- | --- |
| Before planning | Check for duplicate ownership | One matching app registration. Its object ID, client ID and sole owner matched the foundation state. Graph returned zero service principals for the client ID. The root managed none. |
| 17:23:17 | Full refreshed plan | Exit 2. Eight refreshes. Only the approved service principal was planned for creation. No updates or deletions. |
| 17:23:24 | Interactive apply preview | The same 1/0/0 plan, resource address, client ID, sole owner and both flags matched before confirmation. |
| 17:23:28 | Apply | Exit 0. One added, zero changed, zero destroyed. No diagnostics. |

## Microsoft Graph readback

At 17:24:23 UTC, the readback filtered `/servicePrincipals` by the registration's `appId`, then queried the resulting object's `owners` and `appRoleAssignedTo` relationships. Identifiers were compared privately.

| Control | Expected | Observed | Result |
| --- | --- | --- | --- |
| Application identity | One service principal in the lab tenant for the existing client ID | One object of type `Application` named `app-zt-mfa-pilot-lab`. The client ID and home tenant matched. | PASS |
| Sign-in configuration | Enabled and assignment required | `accountEnabled = true` and `appRoleAssignmentRequired = true` | PASS |
| Ownership | Only the authorised lab administrator | One owner matching the signed-in lab user and the app registration's sole owner | PASS |
| Assignment boundary | No access assignments in this step | Zero incoming app-role assignments | PASS |
| Terraform ownership | A single managed instance at the approved address | The persisted service principal object ID, client ID and owner matched Graph. | PASS |

## Idempotency and state comparison

The acceptance criterion for resource idempotency was a complete refreshed plan with exit 0 and no additions, updates, removals or imports.

- **17:24:41 UTC – PASS for resource idempotency.** `terraform plan -json -input=false -detailed-exitcode -no-color -lock-timeout=30s` returned exit 0. All nine refreshes completed, including the service principal and pilot user. There were zero additions, updates, removals, imports or diagnostics. Terraform also emitted one change or drift event.
- **17:25:30 UTC – Event review.** A second full plan returned exit 0 with zero planned changes and zero diagnostics. The event was a `resource_drift` update on the service principal.
- **17:25:45 and 17:26:38 UTC – State difference observed.** Two `terraform plan -refresh-only -detailed-exitcode` checks returned exit 2. Only `alternative_names` and `notification_email_addresses` differed. Both were null in persisted state. Graph returned empty collections for both, and the refresh-only preview represented each as `[]`. No refresh-only apply was performed. Exact state parity remains open.

The original pilot input was supplied to Terraform in process memory. No saved plan, raw state, credential, directory identifier or raw command output is included in this report.

The next access check requires a separately reviewed group assignment. T-06.3 and T-06.4 still require policy evaluation and sign-in evidence.

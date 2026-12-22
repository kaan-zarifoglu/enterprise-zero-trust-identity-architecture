# T-06.AA — Pilot group assignment

On 2026-12-22, Terraform assigned `grp-zt-ca-pilot` to `app-zt-mfa-pilot-lab` with Default Access. The [identity foundation configuration](../../terraform/stacks/01-identity-foundation/pilot_application.tf) manages the assignment at `azuread_app_role_assignment.pilot_mfa_lab_ca_pilot`.

| UTC | Check | Observed result |
| --- | --- | --- |
| Before apply | Duplicate and membership preflight | Graph returned no incoming app-role assignments and no custom app roles. The target security group contained exactly the intended pilot as a direct member. No app-role assignment was managed in the foundation state. |
| 17:34:26 | Full Terraform plan | Exit 2. Nine resources refreshed. Exactly one create, with the expected group, resource service principal and Default Access role. |
| 17:34:41 | Interactive apply preview | The resource address, planned identifiers and 1/0/0 counts matched the approved plan. |
| 17:34:48 | Apply | Exit 0. One added, zero changed, zero destroyed. No diagnostics. |
| 17:35:22 | Microsoft Graph and state readback | Exactly one incoming assignment. It links the expected group to the intended service principal with Default Access. The assignment identifier, principal, role and resource matched state. The enterprise application was enabled and still required assignment. The pilot remained the group's only direct member. |
| 17:35:38 | Idempotency | Exit 0. Ten refresh completions, including the new assignment. Zero additions, updates, removals, imports, drift events or diagnostics. |

**Result:** PASS for group assignment, Terraform ownership and resource idempotency. An interactive OIDC sign-in and Conditional Access policy evaluation remain separate tests.

After the assignment apply, persisted state and Graph both returned empty collections for the two fields noted in the [service principal evidence](02-service-principal.md). A separate refresh-only plan still returned exit 2. Its JSON output at 17:37:22 UTC contained no planned resource changes, drift events or diagnostics. The cause of that exit code remains unverified. Only the regular plan is used for resource idempotency acceptance.

The repeat plan used Terraform 1.14.5 and AzureAD provider 3.10.0. The original pilot input was passed in process memory. This record includes no raw output, directory identifiers, raw state or credentials.

## Optional portal screenshots

Open Microsoft Entra admin center → Entra ID → Enterprise apps → All applications → `app-zt-mfa-pilot-lab`.

1. In **Users and groups**, capture the application name and the full assignment list. Keep the `grp-zt-ca-pilot` row, the Group type and the Default Access role visible. Suggested file name `03a-pilot-group-assignment.png`.
2. In **Properties**, capture **Assignment required? Yes** and **Enabled for users to sign-in? Yes** in the same frame if possible. Suggested file name `03b-assignment-required.png`.

Crop to the relevant pane and redact tenant, client and object IDs, personal identifiers, account details and identifying URL segments before publishing. Retain the application and group display names. If a capture is added, record its UTC capture date and link it here. Screenshot collection is pending.

- [Microsoft Learn — Manage users and groups assignment](https://learn.microsoft.com/en-us/entra/identity/enterprise-apps/assign-user-or-group-access-portal)
- [Microsoft Learn — Restrict application access](https://learn.microsoft.com/en-us/entra/identity-platform/howto-restrict-your-app-to-a-set-of-users)

# T-12 | Windows device trust

**Closed · Passed on 2026-12-24 UTC.** The [test procedure](../../terraform/stacks/08-device-trust/README.md) covers report-only evaluation for the pilot lab app.

Terraform validated the configuration and resolved the pilot group and lab service principal. The initial plan proposed one report-only policy with the compliantDevice grant control for Windows and no other changes.

The pilot has Entra ID P2 and an active Intune Plan 1 user license through the dedicated pilot license group. Intune automatic enrollment is scoped to selected groups, including the pilot license group.

## Deployment verification | 2026-12-23 UTC

Terraform excerpts

```text
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
No changes. Your infrastructure matches the configuration.
```

The refreshed plan returned exit code 0. Microsoft Graph returned the following policy created at 23:43:50 UTC.

| Property | Observed value |
| --- | --- |
| Policy | CA-ReportOnly-Pilot-Require-Compliant-Windows-Device-Pilot-Lab |
| State | enabledForReportingButNotEnforced |
| Group | grp-zt-ca-pilot |
| Application | app-zt-mfa-pilot-lab |
| Platform | Windows |
| Grant control | compliantDevice |

The group and application identifiers matched the stack inputs. This verifies configuration only.

## Managed Windows sign-in | 2026-12-24 UTC

| Evidence | Observed result |
| --- | --- |
| [Lab app confirmation](01-lab-app-oidc-sign-in.png) | OIDC sign-in succeeded in app-zt-mfa-pilot-lab |
| [Pilot sign-in event](02-entra-managed-pilot-sign-in.png) | ZT Pilot Employee 01, interactive sign-in succeeded at 01:37:45 UTC |
| [Device information](03-entra-managed-device-compliance.png) | Windows, Edge, Azure AD joined, Managed Yes, Compliant Yes |
| [Report-only result](04-entra-managed-report-only-success.png) | The RequireCompliantDevice grant control returned Report-only: Success |
| [Windows join status](05-windows-entra-join-status.png) | AzureAdJoined Yes |
| [Policy inventory](06-entra-device-trust-report-only-policy.png) | Device-trust policy in Report-only mode |
| [Pilot policy scope](07-entra-device-trust-pilot-scope.png) | The policy targets grp-zt-ca-pilot |

Microsoft Graph confirmed the matching pilot and lab application event, successful sign-in, and managed and compliant device signals. The Entra portal screenshot records the report-only policy result.

## Unmanaged Windows sign-in | 2026-12-24 UTC

| Evidence | Observed result |
| --- | --- |
| [Pilot sign-in event](08-entra-unmanaged-pilot-sign-in.png) | ZT Pilot Employee 01, interactive sign-in succeeded at 01:55:48 UTC |
| [Device information](09-entra-unmanaged-device-compliance.png) | Windows, Chrome, Managed No, Compliant No |
| [Report-only result](10-entra-unmanaged-report-only-failure.png) | The RequireCompliantDevice grant control returned Report-only: Failure |

Microsoft Graph confirmed the interactive pilot sign-in to app-zt-mfa-pilot-lab at 01:55:48 UTC with a successful sign-in result. The Entra portal screenshot records the report-only policy result.

## Conclusion

The same pilot and lab application produced Report-only: Success on the managed, compliant VM and Report-only: Failure on the unmanaged Windows computer. Both sign-ins succeeded. The managed run used Edge and the unmanaged run used Chrome. This comparison validates the observed device signals and policy evaluation in report-only mode. Enforcement was outside the test scope.

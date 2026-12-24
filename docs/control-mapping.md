# Control mapping

Self-assessment of this lab against the [Microsoft cloud security benchmark](https://learn.microsoft.com/en-us/security/benchmark/azure/overview) (MCSB) v1, as of 2026-12-24. Microsoft publishes v2 as a preview; control IDs and titles here follow v1.

This mapping is not an audit or a compliance statement. It lists the controls the project touches, not the whole benchmark, and each status applies to the lab scope only.

| Status | Meaning |
| --- | --- |
| Demonstrated | Implemented and verified for the stated lab scope |
| Partial | Some of the control is in place or tested; the note names the limit |
| Not covered | Relevant to the project but not implemented or tested |

## Identity management

Benchmark: [identity management](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-identity-management)

| Control | Status | In this lab | Evidence |
| --- | --- | --- | --- |
| IM-1 Use centralized identity and authentication system | Partial | Lab identities and groups in Microsoft Entra ID; disabling other local authentication was not assessed | [T-02](../evidence/T-02-identity-foundation/) |
| IM-2 Protect identity and authentication systems | Partial | Emergency accounts with passkeys and sign-in alert; no Identity Secure Score or Identity Protection work | [T-06](../evidence/T-06-pilot-mfa/), [T-13](../evidence/T-13-central-security-monitoring/) |
| IM-3 Manage application identities securely and automatically | Demonstrated | Federated GitHub workload identity without a client secret; managed identity for the alert rule | [T-11](../evidence/T-11-workload-identity-oidc/), [T-13](../evidence/T-13-central-security-monitoring/) |
| IM-6 Use strong authentication controls | Partial | Authenticator onboarding, device-bound passkeys for emergency accounts, pilot MFA enforced once and then returned to Report-only | [T-05](../evidence/T-05-pilot-authentication-onboarding/), [T-06](../evidence/T-06-pilot-mfa/) |
| IM-7 Restrict resource access based on conditions | Partial | MFA and compliant-device Conditional Access policies, both Report-only | [T-06](../evidence/T-06-pilot-mfa/), [T-12](../evidence/T-12-device-trust/) |
| IM-8 Restrict the exposure of credentials and secrets | Partial | No pipeline client secret; secret scan in CI. No Key Vault in this lab | [T-11](../evidence/T-11-workload-identity-oidc/), [CI](../.github/workflows/terraform-ci.yml) |

## Privileged access

Benchmark: [privileged access](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-privileged-access)

| Control | Status | In this lab | Evidence |
| --- | --- | --- | --- |
| PA-1 Separate and limit highly privileged/administrative users | Partial | Pilot holds no standing write access on the test scope; two emergency accounts keep permanent Global Administrator. The lab operator keeps elevated root-scope access, accepted for this private lab | [T-01](../evidence/T-01-state-backend-isolation/), [T-06](../evidence/T-06-pilot-mfa/), [T-07](../evidence/T-07-pim-azure-rbac/) |
| PA-2 Avoid standing access for user accounts and permissions | Demonstrated | PIM eligibility with MFA, justification, approval and expiry, for one role on one resource group | [T-07](../evidence/T-07-pim-azure-rbac/) |
| PA-3 Manage lifecycle of identities and entitlements | Partial | Group membership and B2B invitation in Terraform; no entitlement management or deprovisioning workflow | [T-02](../evidence/T-02-identity-foundation/), [T-10](../evidence/T-10-b2b-guest-onboarding/) |
| PA-4 Review and reconcile user access regularly | Partial | One-time review completed; monthly review deployed, first instance due in January 2027 | [T-08](../evidence/T-08-identity-governance-access-review/), [T-09](../evidence/T-09-terraform-monthly-access-review/) |
| PA-5 Set up emergency access | Demonstrated | Two accounts, recovery sign-ins verified, sign-in alert tested with one sign-in on the central workspace | [T-06](../evidence/T-06-pilot-mfa/), [T-13](../evidence/T-13-central-security-monitoring/) |
| PA-7 Follow just enough administration (least privilege) principle | Demonstrated | Narrow built-in roles (Tag Contributor, Log Analytics Reader) scoped to single resources or containers | [T-01](../evidence/T-01-state-backend-isolation/), [T-07](../evidence/T-07-pim-azure-rbac/), [T-13](../evidence/T-13-central-security-monitoring/) |

## Logging and threat detection

Benchmark: [logging threat detection](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-logging-threat-detection)

| Control | Status | In this lab | Evidence |
| --- | --- | --- | --- |
| LT-2 Enable threat detection for identity and access management | Partial | Alert for interactive emergency account sign-ins only | [T-13](../evidence/T-13-central-security-monitoring/) |
| LT-3 Enable logging for security investigation | Partial | Entra sign-in log export to Log Analytics, configured manually | [T-13](../evidence/T-13-central-security-monitoring/) |
| LT-5 Centralize security log management and analysis | Partial | Sign-in logs in the central workspace; SIEM onboarding is not part of this project | [T-13](../evidence/T-13-central-security-monitoring/) |

## DevOps security, backup and recovery

Benchmark: [devops security](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-devops-security), [backup recovery](https://learn.microsoft.com/en-us/security/benchmark/azure/mcsb-backup-recovery)

| Control | Status | In this lab | Evidence |
| --- | --- | --- | --- |
| DS-3 Secure DevOps infrastructure | Partial | Actions pinned to commits, minimal workflow permissions, environment secrets, main-only deployment branch. Off-branch denial not tested | [T-11](../evidence/T-11-workload-identity-oidc/) |
| DS-4 Integrate static application security testing into DevOps pipeline | Partial | Terraform misconfiguration and secret scanning; no code analysis of the sample app | [CI](../.github/workflows/terraform-ci.yml) |
| BR-4 Regularly test backup | Partial | One older Terraform state version restored to a test key once; no recurring schedule | [T-01](../evidence/T-01-state-backend-isolation/) |

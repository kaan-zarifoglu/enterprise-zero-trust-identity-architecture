# Security evidence

Each record states its scope, expected outcome, actual outcome and limitations. A PASS applies only to the scope described in the linked record.

| ID | Subject | Summary |
| --- | --- | --- |
| [T-01](T-01-state-backend-isolation/) | State backend boundary | Deployed and idempotent. Effective cross-container isolation unverified |
| [T-02](T-02-identity-foundation/) | Identity foundation groups | Pass |
| [T-03](T-03-pilot-identity-readiness/) | Pilot identity readiness | Account and privilege review. Readiness items followed up in T-04 to T-06 |
| [T-04](T-04-group-based-licensing/) | Group-based P2 licensing | Pass |
| [T-05](T-05-pilot-authentication-onboarding/) | Authentication onboarding | Activation and registration pass. Two policy checks partial |
| [T-06](T-06-pilot-mfa/) | Pilot MFA and emergency access | Enforcement, rollback, recovery drill and alert pass. Report-only evaluation partial |
| [T-07](T-07-pim-azure-rbac/) | PIM for Azure RBAC | Pass. Denial before activation unverified |
| [T-08](T-08-identity-governance-access-review/) | One-time access review | Pass |
| [T-09](T-09-terraform-monthly-access-review/) | Monthly access review in Terraform | Deployment pass. First instance not started at verification |
| [T-10](T-10-b2b-guest-onboarding/) | B2B guest onboarding | Pass |
| [T-11](T-11-workload-identity-oidc/) | GitHub OIDC workload identity | Pass |
| [T-12](T-12-device-trust/) | Windows device trust | Pass in Report-only. Enforcement not tested |
| [T-13](T-13-central-security-monitoring/) | Emergency access alert on the central workspace | Pass. Previous alert not yet retired |

## Publication rules

Store only reviewed, sanitised evidence in the versioned project. Use a unique test identifier, date, scope, expected outcome and actual outcome for each record. Keep raw sign-in logs, identifiers, credentials, personal information and unreviewed screenshots out of Git.

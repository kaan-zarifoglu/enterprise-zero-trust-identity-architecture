# Roadmap

An item is complete only when its implementation and, where applicable, its evidence exist.

## Completed

- [x] Terraform state boundary ([T-01](../evidence/T-01-state-backend-isolation/))
- [x] Identity groups, pilot identity and licensing ([T-02](../evidence/T-02-identity-foundation/) to [T-04](../evidence/T-04-group-based-licensing/))
- [x] Authentication onboarding and pilot MFA test ([T-05](../evidence/T-05-pilot-authentication-onboarding/), [T-06](../evidence/T-06-pilot-mfa/))
- [x] Just-in-time Azure RBAC ([T-07](../evidence/T-07-pim-azure-rbac/))
- [x] One-time and monthly access reviews, deployment ([T-08](../evidence/T-08-identity-governance-access-review/), [T-09](../evidence/T-09-terraform-monthly-access-review/))
- [x] B2B guest onboarding ([T-10](../evidence/T-10-b2b-guest-onboarding/))
- [x] GitHub workload identity federation ([T-11](../evidence/T-11-workload-identity-oidc/))
- [x] Device trust evaluation in Report-only ([T-12](../evidence/T-12-device-trust/))
- [x] Emergency sign-in alert on the central workspace ([T-13](../evidence/T-13-central-security-monitoring/))
- [x] Architecture overview, diagram pack, decision records and risk register

## Before publication

- [x] Review older screenshots and Git history for identifiers
- [x] Add CI for Terraform format, validation and security scanning ([workflow](../.github/workflows/terraform-ci.yml))
- [x] Map controls to the Microsoft cloud security benchmark ([control mapping](control-mapping.md))
- [x] Tidy working instructions in evidence records and scaffold comments in Terraform

## Open verification

- [ ] First monthly access review instance, 2027-01-01 to 2027-01-08
- [x] Tag write denial without an active PIM activation ([T-07](../evidence/T-07-pim-azure-rbac/))
- [x] Restore of an older state version ([T-01](../evidence/T-01-state-backend-isolation/06-state-restore-test.md))
- [x] Cross-container state isolation for a container-scoped user ([T-01](../evidence/T-01-state-backend-isolation/07-cross-container-access-test.md))

## Not planned

- Fresh MFA challenge under an enforced policy. Enforcement and rollback passed in [T-06](../evidence/T-06-pilot-mfa/09-pilot-mfa-enforcement.md), where an existing MFA claim satisfied the requirement.

## Possible extensions

- [ ] Authentication methods as code, or remove the empty `02-authentication` root
- [ ] Recurring review for external identities
- [ ] Phishing-resistant MFA for privileged activation

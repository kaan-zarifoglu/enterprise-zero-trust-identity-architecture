# Enterprise Zero Trust Identity Architecture

**Microsoft Entra ID · Zero Trust · IAM · Terraform · Identity Governance**

> Independent Cloud Security Engineering portfolio. Identity foundation, pilot MFA, emergency access, just-in-time Azure RBAC, access reviews, B2B onboarding, workload identity federation and device trust evaluation are implemented and tested within a small lab scope. See the [limitations](#limitations-and-open-work).

## Overview

This project designs and validates a Zero Trust identity architecture for a fictional enterprise: least privilege, strong authentication, Conditional Access, privileged access, identity governance and workload identities. Each control is backed by a dated [evidence record](evidence/) that states what was tested and what was not.

It builds on the [Enterprise Azure Secure Landing Zone](https://github.com/kaan-zarifoglu/enterprise-azure-secure-landing-zone) and reuses its backend storage account with a separate identity state container.

Start with the [architecture overview](docs/architecture/overview.md) or the [diagram pack](docs/architecture/diagrams/).

![Zero Trust identity overview](docs/architecture/diagrams/01-identity-overview.png)

## Implemented controls

| Area | What was built and verified | Current state | Evidence |
| --- | --- | --- | --- |
| Terraform state | Separate private identity state container with container-scoped role assignment | Deployed. Denial tested for a container-scoped user; operator account not isolated | [T-01](evidence/T-01-state-backend-isolation/) |
| Identity foundation | Four security groups with explicit ownership and a dedicated cloud-only pilot user | Deployed | [T-02](evidence/T-02-identity-foundation/), [T-03](evidence/T-03-pilot-identity-readiness/) |
| Licensing | Group-based Entra ID P2 assignment with inherited provisioning | Deployed | [T-04](evidence/T-04-group-based-licensing/) |
| Authentication onboarding | Pilot activation and Microsoft Authenticator registration | Completed. Some policy checks partial | [T-05](evidence/T-05-pilot-authentication-onboarding/) |
| Conditional Access MFA | Policy for one pilot group and one lab app, live enforced sign-in and Terraform rollback | **Report-only** after the test | [T-06](evidence/T-06-pilot-mfa/) |
| Emergency access | Two emergency accounts with device-bound passkeys, recovery drill, sign-in alert with email delivery | Tested | [T-06.EA](evidence/T-06-pilot-mfa/08-emergency-passkey-preflight.md), [T-13](evidence/T-13-central-security-monitoring/) |
| Privileged access | PIM eligibility for Tag Contributor with MFA, approval and one-hour maximum | Tested, including denial after expiry | [T-07](evidence/T-07-pim-azure-rbac/) |
| Identity governance | One-time access review completed. Monthly review defined in Terraform | First monthly instance starts 2027-01-01 | [T-08](evidence/T-08-identity-governance-access-review/), [T-09](evidence/T-09-terraform-monthly-access-review/) |
| External identities | B2B guest invitation, redemption and group membership | Deployed | [T-10](evidence/T-10-b2b-guest-onboarding/) |
| Workload identity | GitHub Actions sign-in to Entra ID with OIDC and no client secret | Passed. No Azure RBAC or Graph application permissions granted by the stack | [T-11](evidence/T-11-workload-identity-oidc/) |
| Device trust | Compliant-device policy compared on a managed and an unmanaged Windows device | **Report-only** by design | [T-12](evidence/T-12-device-trust/) |

## Terraform roots

Each root has its own state key.

| Root | Purpose |
| --- | --- |
| [00-bootstrap](terraform/00-bootstrap/) | State container and access |
| [01-identity-foundation](terraform/stacks/01-identity-foundation/) | Groups, pilot user, licensing, lab application |
| [03-conditional-access](terraform/stacks/03-conditional-access/) | Pilot MFA policy and emergency access group |
| [04-privileged-access](terraform/stacks/04-privileged-access/) | PIM policy and eligible assignment |
| [05-identity-governance](terraform/stacks/05-identity-governance/) | Monthly access review |
| [06-external-identities](terraform/stacks/06-external-identities/) | B2B invitation |
| [07-workload-identities](terraform/stacks/07-workload-identities/) | GitHub federated credential |
| [08-device-trust](terraform/stacks/08-device-trust/) | Device compliance policy (report-only) |
| [09-security-monitoring](terraform/stacks/09-security-monitoring/) | Emergency access sign-in alert |

`02-authentication` is a placeholder. Authentication method settings were configured and checked manually.

## Limitations and open work

- This is a single-pilot lab. Results do not establish tenant-wide enforcement.
- Cross-container state isolation was [tested with a container-scoped user](evidence/T-01-state-backend-isolation/07-cross-container-access-test.md); the operator account holds broader roles and is not isolated. State restore was tested [once, for one older version](evidence/T-01-state-backend-isolation/06-state-restore-test.md).
- The enforced MFA test was satisfied by an existing MFA claim. No new challenge was observed.
- MFA and device compliance policies are currently Report-only.
- The emergency access alert is verified on the central management workspace ([T-13](evidence/T-13-central-security-monitoring/)). The earlier alert on a lab workspace was retired after that test.
- The alert evaluates a 15-minute window every five minutes, so one sign-in can fire it more than once.
- The elevated-access warning noted in [T-01](evidence/T-01-state-backend-isolation/) still needs a review.
- The [control mapping](docs/control-mapping.md) is a self-assessment of the controls this lab touches, not an audit of the whole benchmark.
- [Terraform CI](.github/workflows/terraform-ci.yml) runs static checks only: format, validation, misconfiguration and secret scanning. It does not plan or apply, so drift and runtime behaviour are not checked.

## Repository layout

| Directory | Purpose |
| --- | --- |
| [apps/oidc-baseline](apps/oidc-baseline/) | Local ASP.NET Core sign-in app used for the policy tests |
| [docs](docs/) | Architecture, decision records, control mapping, risk register and roadmap |
| [terraform](terraform/) | Independently managed Terraform roots |
| [tests](tests/) | Reserved for validation procedures and queries |
| [evidence](evidence/) | Dated, sanitised verification records |
| [scripts](scripts/) | Scoped validation and operational utilities |
| [.github/workflows](.github/workflows/) | Terraform CI and workload identity OIDC check |

## Scope and responsible use

This repository is an independent lab, not production infrastructure. Planned capabilities are not evidence of implemented controls. Tenant-wide security changes require explicit scope, a recovery plan, and reviewed changes. Never publish credentials, Terraform state or raw identity telemetry.

See [Security and Responsible Use](SECURITY.md), [MIT License](LICENSE), and [Third-party Notice](NOTICE.md).

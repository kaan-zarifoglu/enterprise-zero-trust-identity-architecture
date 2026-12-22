# Enterprise Zero Trust Identity Architecture

**Microsoft Entra ID · Zero Trust · IAM · Terraform · Identity Governance**

> Independent Cloud Security Engineering portfolio | State bootstrap, identity groups, pilot activation and authentication onboarding, and group-based P2 licensing implemented with scoped verification. Conditional Access enforcement, privileged access and governance workflows remain planned.

## Overview

This project will design and validate a Zero Trust identity architecture for a fictional enterprise, with emphasis on least privilege, secure authentication, Conditional Access, privileged access, identity governance and workload identities.

It builds on the [Enterprise Azure Secure Landing Zone](https://github.com/kaan-zarifoglu/enterprise-azure-secure-landing-zone). The lab reuses the existing backend storage account with a separate identity state container. Bootstrap, identity foundation and group-based P2 licensing have scoped evidence; effective cross-container access isolation, backup recovery and enforcement of pilot MFA remain unverified.

## Repository layout

| Directory | Purpose |
| --- | --- |
| [docs](docs/) | Requirements, architecture, decisions and control traceability |
| [terraform](terraform/) | Planned independently managed Terraform roots |
| [tests](tests/) | Security validation procedures and supporting queries |
| [evidence](evidence/) | Dated, sanitised verification records |
| [scripts](scripts/) | Scoped validation and operational utilities |
| `.github/workflows/` | Reserved for future CI workflows |

## Scope and responsible use

This repository is an independent lab, not production infrastructure. Planned capabilities are not evidence of implemented controls. Tenant-wide security changes require explicit scope, a recovery plan, and reviewed changes. Never publish credentials, Terraform state or raw identity telemetry.

See [Security and Responsible Use](SECURITY.md), [MIT License](LICENSE), and [Third-party Notice](NOTICE.md).

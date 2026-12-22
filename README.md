# Enterprise Zero Trust Identity Architecture

**Microsoft Entra ID � Zero Trust � IAM � Terraform � Identity Governance**

> Independent Cloud Security Engineering portfolio | Planning and repository foundation | No identity controls deployed or validated in this repository yet.

## Overview

This project will design and validate a Zero Trust identity architecture for a fictional enterprise, with emphasis on least privilege, secure authentication, Conditional Access, privileged access, identity governance and workload identities.

It builds on the [Enterprise Azure Secure Landing Zone](https://github.com/kaan-zarifoglu/enterprise-azure-secure-landing-zone). The existing platform and tenant will be reviewed before reuse. Deployment boundaries, available licences, recovery paths, and Terraform state ownership must be agreed before changes are made.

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

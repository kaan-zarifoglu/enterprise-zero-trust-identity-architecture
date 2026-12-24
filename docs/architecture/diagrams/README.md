# Architecture diagram pack

Snapshot of the lab as of 2026-12-24. The diagrams summarise what the [evidence records](../../../evidence/) support and do not claim more than those records.

Editable source: **Enterprise Zero Trust Identity Architecture - Architecture Pack** (Lucidchart). The native document is the editable master; the PNG files are static, version-controlled exports. The owner keeps the access-controlled link in the ignored file `source.local.md`. No public Lucid sharing link was created.

## Index

| View | PNG export | Evidence |
| --- | --- | --- |
| Zero Trust identity overview | [01](01-identity-overview.png) | [T-01 to T-13](../../../evidence/) |
| Access decisions | [02](02-access-decisions.png) | [T-06](../../../evidence/T-06-pilot-mfa/), [T-07](../../../evidence/T-07-pim-azure-rbac/), [T-12](../../../evidence/T-12-device-trust/) |
| Emergency access monitoring | [03](03-emergency-access-monitoring.png) | [T-06](../../../evidence/T-06-pilot-mfa/), [T-13](../../../evidence/T-13-central-security-monitoring/) |
| Workload identity and Terraform state | [04](04-workload-identity-and-state.png) | [T-01](../../../evidence/T-01-state-backend-isolation/), [T-11](../../../evidence/T-11-workload-identity-oidc/) |

## Review and maintenance

- Change the Lucid document first, then export the affected page again.
- Keep tenant, subscription, user and client IDs, email addresses, Terraform state and raw outputs out of the diagrams.
- Mark controls that run in Report-only as such.

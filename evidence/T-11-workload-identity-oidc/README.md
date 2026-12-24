# T-11 | Workload identity federation

**Closed · Passed on 2026-12-23 UTC.** GitHub Actions authenticated to Microsoft Entra ID from the `zt-lab` environment on `main` without a client secret.

## Current evidence

- [Application registration](01-entra-app-registration.png) identifies the existing lab application.
- [Configuration checks](02-configuration-checks.txt) record the Terraform update, clean follow-up plan, Entra credential and GitHub settings.
- [Entra federated credential](03-entra-zt-lab-federated-credential.png) shows the GitHub issuer, environment `zt-lab` and token exchange audience.
- [GitHub variables](04-github-zt-lab-environment-variables.png) shows both identifiers scoped to `zt-lab` and an empty repository variable list. The branch policy is recorded in the configuration checks.
- [Workflow history](05-github-actions-main-run-2.png) shows the second successful manual run on `main`.
- [Job output](06-run-2-oidc-token-verification.png) confirms OIDC sign-in and token acquisition in run 2.

## Execution record

[Run 2](https://github.com/kaan-zarifoglu/enterprise-zero-trust-identity-architecture/actions/runs/51463426110) completed successfully at 23:27:21 UTC. The [workflow at the tested commit](https://github.com/kaan-zarifoglu/enterprise-zero-trust-identity-architecture/blob/bde2682cd0b371c7d2fcd3798f869e7ba70de474/.github/workflows/workload-identity-oidc.yml) checked the service principal identity and requested an ARM token with output suppressed.

Selected log lines from job 159034282626 with numeric subject IDs redacted

```text
23:27:15Z subject claim - repo:kaan-zarifoglu@<owner-id>/enterprise-zero-trust-identity-architecture@<repository-id>:environment:zt-lab
23:27:18Z Entra OIDC sign-in and token acquisition succeeded.
```

GitHub restricts deployments to the branch `main`. Entra matches the environment subject. The credential retained the name `github-main` to preserve its object ID. The branch restriction was verified by configuration readback only. No off-branch deployment or Azure resource access was tested.

## Historical baseline

The [original screenshots](baseline/) document the branch credential, repository variables and [run 1](https://github.com/kaan-zarifoglu/enterprise-zero-trust-identity-architecture/actions/runs/51458886285) before migration. They are retained for comparison only.

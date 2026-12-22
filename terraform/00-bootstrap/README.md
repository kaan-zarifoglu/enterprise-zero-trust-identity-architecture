# 00 - Bootstrap

## Purpose

Prepare an isolated Terraform state boundary for the identity architecture before initialising any operational root.

## Proposed lab design

- Review the existing Landing Zone management subscription, storage account, network restrictions, recovery settings and access assignments.
- Prefer reusing the existing storage account with a separate private state container and dedicated state keys for this project, subject to access and lifecycle validation.
- Reference the existing platform resources as data; do not declare a second Terraform resource for the same storage account or resource group.
- Use Microsoft Entra ID authentication and least-privilege container-scoped access. Keep the existing platform security controls intact.
- Decide who owns the new container and its role assignments before deployment. Document bootstrap-state recovery and prevent accidental deletion of shared infrastructure.
- If the existing backend cannot safely provide the required separation, evaluate a dedicated backend instead.

## Acceptance criteria

- Existing platform inventory and backend accessibility verified.
- Bootstrap ownership and state recovery decisions documented.
- Reviewed Terraform plan contains only authorised additions and no destructive changes to the first project.
- New state boundary verified before initialising the operational stacks.

## Status

Bootstrap configuration contains the private container, container-scoped role assignment, provider settings, input variables and metadata-only lookup. Deployment succeeded according to the operator-provided apply result. Live container metadata and local Terraform state checks corroborate the new boundary. See [T-01](../../evidence/T-01-state-backend-isolation/README.md). Configuration validation and the operator-provided repeat plan passed (detailed exit code 0). Effective cross-container access isolation and backup recovery remain unverified; see T-01 for limitations and follow-up.

The bootstrap initially uses local state, which must be protected and backed up. No remote backend is configured here until the independent state boundary is ready. The shared storage account and its existing container remain owned by Project 01.

Copy the example variables to an ignored local terraform.tfvars file. Run the initial bootstrap only with the approved lab user in the intended tenant; the role assignment resolves the current authenticated principal through data.azurerm_client_config.current.object_id. Review the resolved principal in the plan before applying. Future automated deployments must use explicitly selected, separately scoped identities. The storage account ID is exposed as local.state_storage_account_id.

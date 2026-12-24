# 00 - Bootstrap

## Purpose

Prepare an isolated Terraform state boundary for the identity architecture before initialising any operational root.

## Design

- The existing Landing Zone storage account is reused, with a separate private container and dedicated state keys for this project.
- Existing platform resources are referenced as data and never declared a second time.
- Access uses Microsoft Entra ID authentication with a role scoped to the new container.
- This root owns the container and its role assignment; the container is protected against accidental deletion.

## Acceptance criteria

- Existing platform inventory and backend accessibility verified.
- Bootstrap ownership and state recovery decisions documented.
- Reviewed Terraform plan contains only authorised additions and no destructive changes to the first project.
- New state boundary verified before initialising the operational stacks.

## Status

Bootstrap configuration contains the private container, container-scoped role assignment, provider settings, input variables and metadata-only lookup. Deployment succeeded according to the operator-provided apply result. Live container metadata and local Terraform state checks corroborate the new boundary. See [T-01](../../evidence/T-01-state-backend-isolation/README.md). Configuration validation and the operator-provided repeat plan passed (detailed exit code 0). Effective cross-container access isolation and backup recovery remain unverified; see T-01 for limitations and follow-up.

The bootstrap initially uses local state, which must be protected and backed up. No remote backend is configured here until the independent state boundary is ready. The shared storage account and its existing container remain owned by Project 01.

Copy the example variables to an ignored local terraform.tfvars file. Run the initial bootstrap only with the approved lab user in the intended tenant; the role assignment resolves the current authenticated principal through data.azurerm_client_config.current.object_id. Review the resolved principal in the plan before applying. Future automated deployments must use explicitly selected, separately scoped identities. The storage account ID is exposed as local.state_storage_account_id.

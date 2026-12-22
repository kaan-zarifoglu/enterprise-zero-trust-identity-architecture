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

Scaffold prepared: provider settings, input variables, metadata-only data lookup and implementation placeholders are present. No managed resource has been declared or deployed.

The bootstrap initially uses local state, which must be protected and backed up. No remote backend is configured here until the independent state boundary is ready. The shared storage account and its existing container remain owned by Project 01.

Copy the example variables to an ignored local terraform.tfvars file and explicitly select the approved state writer. The storage account ID is exposed to the resource implementation as local.state_storage_account_id. Complete main.tf, rbac.tf and outputs.tf before deployment.

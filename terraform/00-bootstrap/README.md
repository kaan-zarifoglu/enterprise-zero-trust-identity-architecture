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

Planning only. No Terraform configuration or Azure resources have been created by this stack.

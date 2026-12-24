# ADR 0005: Just-in-time Azure RBAC with approval

**Status:** Accepted (lab), documented 2026-12-24

## Context

Standing write access increases the damage a compromised account can do.

## Decision

Make the pilot eligible, not active, for Tag Contributor on an empty lab resource group. Activation requires MFA, justification and approval and lasts at most one hour.

## Consequences

- No standing write access for the pilot.
- Activation adds a delay and depends on an available approver.
- The approver is a second lab account, so independent approval is not demonstrated.

## Evidence

[T-07](../../evidence/T-07-pim-azure-rbac/)

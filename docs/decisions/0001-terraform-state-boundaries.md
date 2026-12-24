# ADR 0001: Separate Terraform state per root in the existing backend

**Status:** Accepted (lab), documented 2026-12-24

## Context

The Landing Zone already provides a hardened storage account for Terraform state. Identity resources have a different lifecycle and blast radius.

## Decision

Reuse the storage account with a separate private container for identity state. Each root has its own state key.

## Consequences

- A change in one root cannot modify the resources of another.
- Values such as the pilot initial password remain in state and must be treated as sensitive.
- Identity-level isolation between containers is not verified.

## Evidence

[T-01](../../evidence/T-01-state-backend-isolation/)

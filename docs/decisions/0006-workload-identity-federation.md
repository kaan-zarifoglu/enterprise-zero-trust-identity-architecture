# ADR 0006: GitHub OIDC federation instead of client secrets

**Status:** Accepted (lab), documented 2026-12-24

## Context

Stored client secrets can leak and must be rotated.

## Decision

Trust GitHub OIDC tokens only for the zt-lab environment of this repository, with the environment restricted to main.

## Consequences

- No long-lived secret is stored in GitHub.
- The trust depends on the GitHub environment protection settings.
- The workload has no Azure RBAC or Graph application permissions from this stack.

## Evidence

[T-11](../../evidence/T-11-workload-identity-oidc/)

# ADR 0004: Separate groups for population, policy targeting and licensing

**Status:** Accepted (lab), documented 2026-12-24

## Context

One group used for several purposes makes a membership change grant more than intended.

## Decision

Use distinct security groups for population, Conditional Access targeting and each licence. Terraform owns their full member lists.

## Consequences

- A membership change has one predictable effect.
- Manual membership changes are reverted by the next apply.
- Access reviews do not auto-apply results; a removal has to be made in Terraform.

## Evidence

[T-02](../../evidence/T-02-identity-foundation/), [T-04](../../evidence/T-04-group-based-licensing/), [T-08](../../evidence/T-08-identity-governance-access-review/)

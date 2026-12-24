# ADR 0007: Move alerting to the central workspace with a parallel cutover

**Status:** Accepted (lab), documented 2026-12-24

## Context

The first alert ran on a lab workspace. Replacing it in place would have left emergency accounts unmonitored during the change.

## Decision

Deploy a second copy on the central management workspace with its own state key, verify it end to end, then destroy the old one.

## Consequences

- Monitoring had no planned gap.
- Both alerts fired for one sign-in during the overlap.
- The central deployment needs management.tfvars and its state key on every run.

## Evidence

[T-13](../../evidence/T-13-central-security-monitoring/)

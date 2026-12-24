# ADR 0002: Roll out Conditional Access to a pilot group in Report-only mode first

**Status:** Accepted (lab), documented 2026-12-24

## Context

A wrong Conditional Access policy can lock users and administrators out of the tenant.

## Decision

Scope each new policy to one pilot group and one lab application, start in Report-only, enforce only for a planned test and roll back with Terraform.

## Consequences

- Impact of a mistake stays limited to the pilot.
- The policies do not protect other users or applications, and both are currently Report-only.

## Evidence

[T-06](../../evidence/T-06-pilot-mfa/), [T-12](../../evidence/T-12-device-trust/)

# ADR 0003: Two emergency accounts with passkeys and sign-in alerting

**Status:** Accepted (lab), documented 2026-12-24

## Context

Policy or authentication failures must not remove all administrative access. Emergency accounts are powerful and attractive targets.

## Decision

Keep two cloud-only accounts with permanent Global Administrator, device-bound passkeys, a dedicated group excluded from the blocking policy, and a severity 1 alert on every interactive sign-in.

## Consequences

- Access remains possible when regular sign-in fails.
- Standing privilege is accepted for these two accounts and offset by monitoring.
- Recovery needs periodic testing.

## Evidence

[T-06.EA](../../evidence/T-06-pilot-mfa/08-emergency-passkey-preflight.md), [T-13](../../evidence/T-13-central-security-monitoring/)

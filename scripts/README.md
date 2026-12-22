# Operational helpers

## Invoke-IdentityIdempotencyCheck.ps1

Run one normal refreshed speculative plan against terraform/stacks/01-identity-foundation and publish a sanitised status/count report instead of a screenshot containing IDs.

### Prerequisites and permissions

- Windows PowerShell 5.1+ or PowerShell 7, Terraform on PATH, initialised identity root and valid ignored local inputs/backend configuration.
- The approved Azure CLI session and the same provider/backend read permissions used for an ordinary plan. Terraform may lock the remote state; this is not an Azure configuration deployment.
- The same pilot initial password used for apply, entered interactively. Do not pass it on the command line. The helper does not retrieve the password from state.

### Usage

From the repository root:

```powershell
& .\scripts\Invoke-IdentityIdempotencyCheck.ps1
```

From the identity foundation stack:

```powershell
& ..\..\..\scripts\Invoke-IdentityIdempotencyCheck.ps1
```

Optional report destination under the repository evidence directory:

```powershell
& .\scripts\Invoke-IdentityIdempotencyCheck.ps1 -EvidenceFolder T-04-group-based-licensing -ReportName 08-group-licensing-idempotency.txt
```

Run the script with the call operator (&), not by dot-sourcing it. Its default report is evidence/T-04-group-based-licensing/08-group-licensing-idempotency.txt. If a report exists, a UTC suffix preserves the previous result. The script locates the stack from its own location, independent of the current directory.

### Privacy and side effects

The child runs terraform plan -json -input=false -detailed-exitcode -no-color with default refresh. Only the child environment receives the privately entered password. Inherited TF_CLI_ARGS/TF_CLI_ARGS_plan overrides are removed and Terraform debug logging is disabled for that child; the caller environment is preserved. No apply, saved binary plan or raw-output file is requested.

Raw stdout/stderr are captured in memory and never echoed or included in the report. An allowlist publishes only fixed context, Terraform version, numeric counts, UTC time and status. Resource IDs, UPNs, attribute values and diagnostic messages are not published. Failures are reported generically; if necessary, diagnose privately with the ordinary plan command. The helper is an idempotency check, not a plan-review replacement.

The password exists in plaintext in the child process environment and .NET strings during execution; this is not a guarantee of memory erasure. It remains in existing Terraform state and historical state versions under the lab credential design. Ordinary backend locking and local Terraform cache activity can still occur. Third-party providers and crash behaviour are outside the report formatter's control.

### Result interpretation

- PASS / helper exit 0: Terraform exit 0, supported JSON UI v1, valid zero-change summary, no error diagnostics, no unparsed output and no stderr. No-change resource counts alone cannot pass an output-only diff.
- FAIL / helper exit 2: Terraform detected changes. Do not automatically apply.
- ERROR / helper exit 1: the plan failed or its result could not be verified. No missing output is treated as a passed check.

Counts of -1 mean no valid change summary was available. Warning counts are retained; warnings are not automatically errors. Reports prove only this root's idempotency at execution time, not live licence provisioning, effective access, sign-in readiness or unrelated stacks.

### Validation performed

PowerShell syntax parsing passed. Five offline tests exercised a valid no-change stream, suppression of sentinel private messages, a resource change, an output-only change, malformed output and stderr handling (privacy checks share the valid-stream case). The operator subsequently ran the helper against the live stack with the private password. The reviewed T-04/08-group-licensing-idempotency.txt records Terraform exit 0, zero planned changes and Result PASS. That live result is separate from the offline tests.

References:
- https://developer.hashicorp.com/terraform/internals/machine-readable-ui
- https://developer.hashicorp.com/terraform/cli/commands/plan

# Stack 08 | Windows device trust

This stack owns one report-only Conditional Access policy. It reads the pilot group and lab service principal from stack 01 by ID. Stack 03 continues to own MFA. The Windows restriction keeps other platforms outside this experiment.

Use the example files to prepare private backend.hcl and terraform.tfvars. Reuse the tenant, group and application identifiers from stack 03. Keep the state key 08-device-trust.terraform.tfstate separate.

Run terraform init -backend-config=backend.hcl, terraform validate and terraform plan. Review the scope before applying. This stack does not enroll devices or create Intune compliance policies.

## T-12 validation

1. After deployment, verify the policy mode, Windows platform, grp-zt-ca-pilot and app-zt-mfa-pilot-lab in Entra. Confirm a repeat plan exits with code 0.
2. Sign in to the lab app as the pilot from an unmanaged Windows device. Record the sign-in time, target resource, device compliance signal and this policy's report-only result. A missing compliance claim should produce Report-only: Failure. Record the actual sign-in outcome separately.
3. Treat Not applied as inconclusive for that test. Check the target resource and detected platform. For a scope control, repeat from a non-Windows platform and expect Not applied.
4. Only claim positive compliance validation after a separately verified compliant Windows device returns Report-only: Success. Confirm licensing and enrollment first.
5. Save redacted evidence without account identifiers, IP addresses, device IDs or tokens. No enforcement is part of T-12.

[Microsoft report-only results](https://learn.microsoft.com/en-us/entra/identity/conditional-access/concept-conditional-access-report-only)

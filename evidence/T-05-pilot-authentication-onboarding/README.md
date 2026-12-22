# T-05 - Pilot Authentication Onboarding

The pilot is an enabled Microsoft Entra Member with a group-provisioned Entra ID P2 entitlement. See [T-04](../T-04-group-based-licensing/README.md) for licence and membership verification. The operator registered Microsoft Authenticator in a private browser session. The operator confirmed a fresh sign-in without TAP and removal of the temporary pass. The final post-activation plan verified idempotency with zero planned changes and exit code 0.

Recorded (UTC): 2026-12-22 15:05:24

## Conditional Access baseline

The read-only Microsoft Graph inventory returned ten Conditional Access policies. The enabled All users policy covers All resources and blocks Exchange ActiveSync and Other clients. Its explicit user and group exclusions do not match the pilot or the pilot's current group membership. The user also falls into the configured All users scope of a separate Register security information policy with an MFA grant control, a location condition and Report-only state.

The official Graph What If endpoint evaluated each scenario with the pilot's current memberships, Windows and Browser. Location, device state and risks were unspecified.

| Scenario | Observed result |
| --- | --- |
| Windows Azure Service Management API | Zero applicable policies among ten evaluated. The enabled All users legacy-client block was out of scope because of the client app condition. |
| Register security information | The MFA registration policy applied in Report-only mode. A separate Report-only MFA policy returned insufficient information. The enabled legacy-client block was out of scope because of the client app condition. |

The simulation has no live sign-in evidence and does not model every authentication dependency or enrolment condition.

## Onboarding verification

| Test ID | Objective | Actual result | Status |
| --- | --- | --- | --- |
| T-05.1 | Read the enabled All users policy and determine its scope for a pilot browser sign-in. | Legacy-client block configured and excluded by the Browser condition in What If. | PASS |
| T-05.2 | Review Conditional Access for security information registration. | Portal-equivalent Graph simulation matched a Report-only MFA policy. Full location-specific and first-sign-in behavior still requires validation. | PARTIAL |
| T-05.3 | Identify usable onboarding methods and current registrations. | The operator confirmed the tenant settings. Security info shows Microsoft Authenticator for MFA push and lists a Temporary Access Pass for the pilot. Full policy targeting and TAP usage are unverified. | PARTIAL |
| T-05.4 | Verify the actual onboarding flow and registered method. | Graph confirms the account is enabled and shows a recent successful interactive sign-in. The operator confirmed a separate sign-in without TAP, no push and TAP removal. The earlier Security info view confirms registration. | PASS |
| T-05.5 | Verify Terraform idempotency after activation and onboarding. | The repeat with the original Terraform input records seven refresh completions, zero changes or imports, exit code 0 and PASS. See the final report below. | PASS |

## Portal readback

1. Open Entra ID > Authentication methods > Policies. Inspect Microsoft Authenticator and Temporary Access Pass. Record Enabled status, inclusion and exclusion scope, and whether the pilot or its current group is covered.
2. Open Entra ID > Users > ZT Pilot Employee 01 > Authentication methods. Record the registered method types. A credential or contact detail must never appear in public evidence.
3. Review Security Defaults and applicable MFA settings before selecting a first-sign-in flow. If using a location-sensitive scenario, re-evaluate What If with the intended sign-in context. Final deployment and sign-in are separate tasks.

Save optional sanitised captures as 01-authentication-method-policy.png and 02-pilot-registered-methods.png. A short sanitised text readback is sufficient for the portal settings. Preserve the existing pilot licence and Conditional Access evidence.

## Pilot activation and first sign-in

Use Microsoft Authenticator as the durable method. Confirm that its allowed mode supports the intended registration, and inspect any exclusions. For a TAP bootstrap, confirm the enabled TAP policy includes the actual pilot through All users or its current licensing group and that no exclusion matches. A tenant-wide Enabled flag alone does not establish pilot eligibility. If TAP coverage is unavailable, review the initial-password registration path before changing method policy scope.

1. In users.tf, the operator changes account_enabled to true in azuread_user.pilot_employee. Run terraform fmt and terraform validate. Review a refreshed plan using the original configured initial-password input. Expect exactly one in-place user update, with only account_enabled changing from false to true. Stop for unexpected changes. The operator runs apply after review.
2. With the admin session, open the pilot user's Authentication methods page and issue one short-lived, single-use TAP if pilot targeting and policy settings allow it and the operator is ready to register. Treat the displayed code as a credential. Keep it out of Terraform, public evidence, screenshots and chat.
3. In a separate private browser window, visit https://mysignins.microsoft.com/security-info. Sign in as the pilot with the TAP and register Microsoft Authenticator using the work or school account flow. Follow the portal prompts. Keep the QR code and secrets private.
4. Sign out and open a fresh pilot session without the TAP. Use the registered method if prompted and record which methods the sign-in logs actually show. Verify any first password change separately, since authenticating with TAP does not replace the pilot's password. The original Terraform input and a later user-managed sign-in password serve different purposes. Do not put a new user-managed password into Terraform to make a plan pass. Check any password-related diff before applying.
5. Verify the registration in the admin portal. Record only the method type, timestamp and observed sign-in result. An Authenticator registration does not by itself establish MFA enforcement. Delete the TAP once it is no longer needed if it is still listed and record the disposition without recording the credential.
6. Run the existing sanitised idempotency helper after the activation apply. Use the T-05 evidence folder and the report name below to preserve prior checkpoints.

From the identity foundation root:

```powershell
& ..\..\..\scripts\Invoke-IdentityIdempotencyCheck.ps1 -EvidenceFolder T-05-pilot-authentication-onboarding -ReportName 03-pilot-activation-idempotency.txt
```

Record what happens in the actual onboarding flow before marking T-05.4 PASS. The operator retains the admin session during the pilot test. This step covers the pilot account and its methods. The existing Conditional Access baseline remains the starting point for a separate pilot enforcement test.

## Activation and registration checkpoint

- The operator reported successful Terraform apply and registration in a private browser session. The local Terraform diff changes only account_enabled to true.
- Microsoft Graph confirms the account is enabled and its user type is Member.
- The operator-provided Security info view shows Microsoft Authenticator registered for MFA push and lists a Temporary Access Pass. The source image contains a partial UPN and is retained outside the public evidence. The view does not identify which method was used to sign in or establish a completed password change.
- The Graph authentication-method query was denied by the existing delegated session. The scoped sign-in log query returned zero records over its two-hour window at review time. It did not independently verify the interactive session or MFA usage.
- The operator subsequently confirmed a successful sign-in without TAP, no push challenge and TAP removal. A follow-up Graph read shows a successful interactive sign-in in the review window. Authentication details were unavailable and the TAP method endpoint was denied by the delegated session. The operator report supplies the method and TAP-removal observations. MFA enforcement remains a separate test.

## Post-onboarding repeat plan

[03-pilot-activation-idempotency.txt](03-pilot-activation-idempotency.txt) records one planned resource update, zero additions, removals or imports, seven refresh completions and Terraform detailed exit code 2. Terraform completed with zero error diagnostics. The report intentionally contains counts only.

The operator confirmed the required password change during onboarding and entered the new sign-in password in the first helper run. The follow-up Graph read also showed a recent password-change timestamp. With AzureAD provider 3.10.0, changing the configured password can produce a password update in the plan. The count-only report cannot confirm the exact attribute. The first report is retained as historical evidence. The operator reran the helper with the original Terraform password input. The [final repeat report](03-pilot-activation-idempotency-20261222T152130757Z.txt) records exit code 0, seven refresh completions, zero resource changes or imports, zero diagnostics or unparsed events and Result PASS. This verifies Terraform idempotency for the current root configuration. MFA enforcement remains a separate test.

## References

- https://learn.microsoft.com/en-us/entra/identity/conditional-access/what-if-tool
- https://learn.microsoft.com/en-us/graph/api/conditionalaccessroot-evaluate?view=graph-rest-1.0
- https://learn.microsoft.com/en-us/entra/identity/authentication/howto-authentication-temporary-access-pass

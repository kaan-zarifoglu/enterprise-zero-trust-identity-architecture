# Terraform

The [bootstrap root](00-bootstrap/) manages the project state boundary. The deployed [identity foundation](stacks/01-identity-foundation/) manages the pilot identity, groups and lab enterprise application. The [Conditional Access root](stacks/03-conditional-access/) prepares the pilot MFA policy in Report-only mode and uses a separate state key.

Every root uses its own state key. Existing Landing Zone resources are referenced, never managed a second time. Only configuration and provider lock files are committed; variable values, plans and state stay private.

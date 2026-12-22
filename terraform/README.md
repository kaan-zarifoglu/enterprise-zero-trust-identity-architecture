# Terraform

The [bootstrap root](00-bootstrap/) manages the project state boundary. The deployed [identity foundation](stacks/01-identity-foundation/) manages the pilot identity, groups and lab enterprise application. The [Conditional Access root](stacks/03-conditional-access/) prepares the pilot MFA policy in Report-only mode and uses a separate state key.

Before writing a root module, confirm the applicable identity licences, access permissions, provider capabilities, backend design and the ownership boundary with the existing Landing Zone. Use distinct state keys; reuse of platform resources must not create duplicate Terraform ownership.

Only intentional Terraform configurations and provider lock files belong in Git. Real variable values, plans and state must remain private.

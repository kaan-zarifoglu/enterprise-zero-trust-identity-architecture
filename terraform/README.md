# Terraform

The stack directories reserve independent root-module boundaries. No providers, backend configuration or resources have been implemented yet.

Before writing a root module, confirm the applicable identity licences, access permissions, provider capabilities, backend design and the ownership boundary with the existing Landing Zone. Use distinct state keys; reuse of platform resources must not create duplicate Terraform ownership.

Only intentional Terraform configurations and provider lock files belong in Git. Real variable values, plans and state must remain private.

# Stack 06 - External identities

This root prepares a Microsoft Entra B2B invitation for one external lab account. It omits the invitation message, so Entra does not send an invitation email. The guest can redeem the invitation privately before access is assigned.

Stack 01 manages the full member list for `grp-zt-external-collaboration`. After redemption, make any lab membership change in Stack 01 so that its group configuration remains authoritative.

## Lab verification

1. Configure the separate Azure backend and supply an external test account you control in the Git-ignored `terraform.tfvars`. Confirm that the address is not already present in the lab tenant and that the deployment account can invite guests.
2. Run `terraform init -backend-config=backend.hcl`, `terraform validate`, and `terraform plan` from this folder. The first plan should show one invitation and no group or role changes.
3. After apply, verify the expected guest object and its pending invitation state in Entra. Open `terraform output -raw guest_redeem_url` only in a private session and redeem it as the external test account.
4. Verify accepted invitation state, user type Guest, and absence of unexpected memberships or assignments. Run a refreshed Terraform plan to verify there are no outstanding changes.

Keep the redemption link, full email address, and Terraform state private. The sensitive outputs are stored in the remote state.

See the [AzureAD invitation resource](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/invitation) and [Microsoft Entra B2B invitation workflow](https://learn.microsoft.com/en-us/entra/external-id/customize-invitation-api).

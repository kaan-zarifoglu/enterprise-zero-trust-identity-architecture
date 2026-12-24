# T-10 - Entra B2B lab guest onboarding

**Result: PASS.** The guest redeemed the invitation, Entra returned `Accepted`, and the refreshed Stack 06 plan had zero changes.

| Check | Result | Observation |
| --- | --- | --- |
| Plan one invitation | Pass | Stack 06 planned one creation, `azuread_invitation.lab_guest`, with zero changes and zero deletions. |
| Apply the invitation | Pass | The operator reported one addition, zero changes, and zero deletions. Terraform masked the guest object ID and redemption URL in the terminal output. |
| Verify the guest before redemption | Pass | [Entra guest overview](01-entra-guest-created.png) shows **ZT Lab B2B Guest 01** as a Guest with zero group memberships, applications, assigned directory roles, and assigned licenses shown in the overview. A read-only Entra check on 2026-12-23 at 22:10:57 UTC matched the guest to the Stack 06 output and confirmed `PendingAcceptance` and an enabled account. |
| Redeem the invitation and verify acceptance | Pass | A read-only Entra check on 2026-12-23 at 22:26:50 UTC matched the Stack 06 guest ID and reported `Guest`, `Accepted`, an enabled account, and zero group memberships. |
| Verify the post-redemption plan | Pass | The refreshed Stack 06 plan reported 0 additions, 0 changes, and 0 deletions. Terraform detailed exit code was 0. |

The invitation resource omits the message block. Keep the guest email, full object ID, and redemption URL private.

## Follow-up - external collaboration group membership

**Result: PASS.** On 2026-12-23 the saved Stack 01 plan changed only the member list of `grp-zt-external-collaboration`, adding the accepted lab guest to an empty group.

| Evidence | Observation |
| --- | --- |
| [Stack 01 apply output](02-stack-01-membership-apply.txt) | The saved-plan apply reported 0 additions, 1 change, and 0 deletions. |
| [Entra direct members](03-entra-external-collaboration-direct-member.png) | The unfiltered **Direct members** tab shows one member, **ZT Lab B2B Guest 01**. The guest email is redacted. A separate Entra readback at 22:42:17 UTC matched the guest object ID. |
| [Stack 01 refreshed plan output](04-stack-01-plan-no-changes.txt) | The post-apply plan reported 0 additions, 0 changes, and 0 deletions with detailed exit code 0. |

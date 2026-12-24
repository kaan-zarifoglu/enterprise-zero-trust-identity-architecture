# T-08 - Conditional Access pilot membership review

**Result: PASS.** The one-time review reached **Complete**, the pilot's approval was recorded, and a subsequent Entra readback confirmed unchanged direct membership.

| Check | Result | Evidence |
| --- | --- | --- |
| Create a one-time review for `grp-zt-ca-pilot` with scope Everyone | Pass | [Review overview](01-access-review-created-everyone.png) |
| Verify the review started | Pass | [Access reviews list](04-access-review-active.png) shows the review as Active. |
| Verify automatic application is disabled and the no-response outcome is No change | Pass | [Completion settings](06-review-completion-settings.png) shows **Disable** for automatic application and **No change** if reviewers do not respond. |
| Verify the pilot is listed as a review subject | Pass | [My Access review subject](02-pilot-listed-as-review-subject.png) shows ZT Pilot Employee 01 in the review. |
| Verify the saved approval | Pass | [Review results](05-pilot-approved-in-results.png) shows **Approved** for ZT Pilot Employee 01 and identifies the reviewer. |
| Document the approval rationale | Captured before submission | [Approval form](03-pilot-approval-form-with-justification.png) shows the entered justification. The Results capture shows the saved outcome. |
| Verify the final review status | Pass | [Access reviews list](07-access-review-completed.png) shows **Complete** for the review of `grp-zt-ca-pilot`. |
| Verify the pilot remains the group's sole direct member after completion | Pass | An Entra CLI readback at **2026-12-23 21:04:59 UTC**, after inspecting the completion capture, matched the pilot's object ID and found one direct member, ZT Pilot Employee 01. The [group membership screenshot](08-pilot-direct-membership.png) also shows the pilot as the sole direct member. |

The initial overview shows the review period of 2026-12-23 through 2026-12-24 and **Not started** with zero users at the time of capture. The later My Access capture confirms the pilot was included.

The approval rationale was to retain the pilot's group membership for the remainder of the lab so the pilot can complete Conditional Access MFA validation.

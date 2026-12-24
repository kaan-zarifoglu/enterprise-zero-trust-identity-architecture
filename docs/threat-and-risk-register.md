# Threat and risk register

Lab assessment as of 2026-12-24. Likelihood and impact are qualitative judgements for this lab scenario, not measurements.

| ID | Risk | Likelihood | Impact | Existing treatment | Residual gap and next action |
| --- | --- | --- | --- | --- | --- |
| R-01 | Password theft leads to account takeover | Medium | High | MFA policy tested with enforcement | Policy is Report-only. Enforce after a fresh MFA challenge test |
| R-02 | Sign-in from an unmanaged device | Medium | Medium | Compliant-device policy evaluated | Report-only. Plan enforcement |
| R-03 | Standing privilege is abused | Medium | High | PIM eligibility with approval and expiry | Covers one role. The operator keeps elevated root-scope access, accepted for this private lab |
| R-04 | No separation of duties between deployer, approver and reviewer | High | Medium | Separate lab accounts | One person operates them. Needs independent people in production |
| R-05 | Loss of all administrative access | Low | High | Two emergency accounts with passkeys, recovery drill | Repeat the drill on a schedule |
| R-06 | Misuse of an emergency account goes unnoticed | Low | High | Severity 1 alert on the central workspace | Depends on a log export configured outside Terraform and on ingestion delay |
| R-07 | Sensitive values in Terraform state are read | Low | High | Private container, Entra authentication, storage firewall | Denial tested for a container-scoped user; the operator account holds broader roles |
| R-08 | State is lost or corrupted | Low | High | Separate state keys in the Landing Zone backend | Version restore tested to a separate key; soft-delete recovery not tested |
| R-09 | Guest keeps access after it is no longer needed | Medium | Medium | Explicit group membership | No recurring review of the external group |
| R-10 | Denied review result is not applied | Medium | Medium | Manual application by design | Define an owner and deadline for applying results |
| R-11 | Insecure Terraform change reaches the tenant | Medium | High | Manual plan review; CI validation and security scan | CI does not plan or apply, and its rules mainly cover Azure infrastructure |
| R-12 | Local Graph certificate on the operator workstation is misused | Low | Medium | Certificate in the user store, temporary export removed after each run | Define rotation and removal |
| R-13 | Credential leak from CI | Low | High | OIDC federation without client secret | Off-branch denial not tested |

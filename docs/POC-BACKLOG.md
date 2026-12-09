# OCI Landing Zone POC — Backlog

## IAM CI/CD and Governance

- [ ] **GitHub Environment approval:** Introduce protected GitHub Environment `oci-iam-approval` with required reviewers for independent approval of privileged IAM deployments.
- [ ] **Multi-person approval:** Introduce separation of duties so the workflow initiator cannot approve their own deployment.
- [ ] **IAM request audit trail:** Retain request metadata, plan reports, approver identity and deployment results for audit.
- [ ] **Plan artifact protection:** Define secure artifact retention and access controls for saved OpenTofu plans.
- [ ] **IAM role expansion:** Add application-scoped roles and approved permission sets with strict compartment boundaries.
- [ ] **Existing-user onboarding:** Support adding existing OCI IAM users to approved groups.
- [ ] **Policy management pipeline:** Introduce controlled CI/CD management of approved IAM policies.
- [ ] **Identity Domain integration:** Integrate user lifecycle with the corporate Identity Domain and SSO/MFA platform.

## Production Readiness

- [ ] Replace long-lived OCI API signing credentials with a suitable short-lived authentication mechanism.
- [ ] Implement independent approval for privileged changes.
- [ ] Add automated policy-as-code and security scanning.
- [ ] Add deployment failure notifications and audit reporting.

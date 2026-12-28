# ADR 0003 — OCI Governance Compute Quota Baseline

- **Status:** Accepted — implemented
- **Date:** 2026-12-10
- **Decision owners:** OCI Landing Zone POC team
- **Related implementation:** `stacks/20-governance`

## 1. Context

The OCI Enterprise Landing Zone POC requires governance controls that help prevent uncontrolled resource consumption within application compartments.

Compute quotas provide a tenancy-level governance mechanism to restrict the amount of selected Compute resources that can be provisioned within designated compartments.

For the initial POC, the objective is to demonstrate compartment-specific Compute limits without introducing an unnecessarily complex quota model.

The existing Core Landing Zone connectivity test VM uses the shape `VM.Standard.E2.1.Micro`. This provides an existing Compute shape that can be used as the initial governance baseline.

## 2. Decision

The initial POC introduced OCI Compute quota policies for the following legacy application compartments. These compartments were created during the earlier POC/IAM design and are not part of the subsequently adopted target environment hierarchy:

| Target compartment | Compute shape | Maximum instance count |
|---|---|---:|
| APP-DEV-CMP (`ocipoc-app-dev-cmp`) | VM.Standard.E2.1.Micro | 2 |
| APP-TEST-CMP (`ocipoc-app-test-cmp`) | VM.Standard.E2.1.Micro | 4 |

The quota policy is managed through OpenTofu in `stacks/20-governance` and was successfully deployed through the protected governance apply workflow (run `48512915717`). This records the historical POC deployment; it does not establish the target quota policy for the root-level DEV, NONPROD or PROD compartments.

## 3. Scope

The initial historical POC implementation covers:

- A shape-specific `compute-core` quota using `standard-e2-micro-core-count` for `VM.Standard.E2.1.Micro`.
- Separate limits for APP-DEV-CMP and APP-TEST-CMP.
- Infrastructure as Code management through OpenTofu.
- Automated validation and plan generation through GitHub Actions.
- Reviewer approval before applying quota policy changes.
- Documentation of the quota configuration and deployment evidence.

## 4. Important clarification

The deployed control is a **shape-specific core-count quota**, not a generic instance-count quota or a universal OCPU limit. Its targets are legacy POC compartments and must not be treated as the approved quota scope for future onboarding. The OCI shape data source reports `VM.Standard.E2.1.Micro` with `ocpus = 1` and the supported quota name `standard-e2-micro-core-count`. The quota family is `compute-core`.

The deployed baseline was originally applied to `ocipoc-poc-cmp:ocipoc-app-dev-cmp` (value 2) and `ocipoc-poc-cmp:ocipoc-app-test-cmp` (value 4). The repository configuration has now been updated to the target paths `poc-cmp:ocipoc-app-dev-cmp` and `poc-cmp:ocipoc-app-test-cmp` to follow the approved in-place rename of the POC parent compartment. Governance plan workflow run `48562094186` completed successfully; this is plan/validation evidence only, not an apply. Apply the quota statement update after the parent compartment has been renamed, then verify the live policy paths. This limits the selected E2.1.Micro quota dimension; it does not constrain other Compute shapes. Do not describe this as a universal four-instance ceiling.

## 5. Implementation ownership

The `stacks/20-governance` stack owns governance quota policies.

The implementation must:

- Use the existing governance remote state.
- Preserve the existing `poc-governance` defined tag namespace and six tag definitions.
- Avoid modifying Core Landing Zone foundation IAM policies.
- Avoid modifying the seven application IAM policies owned by `stacks/66-iam-policies`.
- Avoid changing existing Compute resources or moving resources between compartments.
- Keep quota policy changes separate from application IAM role permissions.

## 6. Deployment controls

The quota implementation will use the existing governance CI/CD controls:

1. Validate OpenTofu configuration and governance policy rules.
2. Generate an OpenTofu plan.
3. Review the proposed quota policy statements and target compartments.
4. Require approval through the protected `governance-apply` GitHub Environment.
5. Apply the exact approved plan.
6. Verify the deployed quota policies and record the workflow run.

No quota policy is deployed without an explicit reviewed and approved plan. The initial deployment completed successfully: 1 resource added, 0 changed, 0 destroyed.

Deployment evidence:
- Workflow run: `48512915717`
- Policy name: `poc-governance-compute-quotas`
- Quota OCID: `ocid1.quota.oc1..aaaaaaaascqtn2xddsl542uu6mliy5jewba2i5dkj6d5xxvhugp6bfyc7zzq`
- Quota family/name: `compute-core` / `standard-e2-micro-core-count`

## 7. Live configuration verification

The deployed OCI quota policy was queried on 2026-12-10. Its active statements confirm:

- APP-DEV-CMP: quota value 2.
- APP-TEST-CMP: quota value 4.

This live configuration is the implemented baseline. The original 4/4 value in the initial decision table was not the value ultimately applied to APP-DEV-CMP; the decision record is corrected here to match the deployed policy.

## 8. Relationship to the target compartment architecture

The approved target organizational model uses `poc-cmp`, `dev-cmp`, `nonprod-cmp` and `prod-cmp` directly beneath the tenancy root. The four existing root-level OCI compartments are approved for in-place renaming to those names while preserving their current OCIDs. The legacy `ocipoc-app-dev-cmp` and `ocipoc-app-test-cmp` compartments remain beneath the renamed parent `poc-cmp`; their own names and OCIDs are not changed by this activity.

The governance configuration now expresses the quota paths as `poc-cmp:ocipoc-app-dev-cmp` and `poc-cmp:ocipoc-app-test-cmp`, retaining values 2 and 4. Workflow run `48562094186` successfully completed governance validation and plan generation. The quota policy has not been applied by that run. Coordinate the apply after the parent compartment rename, using the reviewed governance plan process, and verify the live quota statements. This change does not authorize new workloads or IAM policies to target the legacy application compartments. Their retirement or migration remains a separate activity requiring dependency inventory and explicit approval.

## 9. Limitations and future enhancements

The initial POC is intentionally limited to one Compute shape.

Future enhancements may include:

- Additional Compute shape quotas.
- OCPU and memory quota controls where supported.
- Block Volume and other service quotas.
- Environment-specific quota profiles.
- Centralized quota reporting and compliance checks.
- Quota exception and approval workflows.

## 10. Expected outcome

The initial POC demonstrated independently managed Compute consumption guardrails in the legacy APP-DEV-CMP and APP-TEST-CMP compartments. A future environment-based quota baseline must be designed separately for the target hierarchy.

For the historical POC baseline, APP-DEV-CMP has a quota value of two and APP-TEST-CMP has a quota value of four for the `VM.Standard.E2.1.Micro` shape-specific core-count quota. This is not a guarantee of a universal maximum instance count across all shapes.

This is an initial governance control, not a complete production capacity-management strategy.
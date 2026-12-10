# ADR 0003 — OCI Governance Compute Quota Baseline

- **Status:** Accepted — implementation pending
- **Date:** 2026-12-10
- **Decision owners:** OCI Landing Zone POC team
- **Related implementation:** `stacks/20-governance`

## 1. Context

The OCI Enterprise Landing Zone POC requires governance controls that help prevent uncontrolled resource consumption within application compartments.

Compute quotas provide a tenancy-level governance mechanism to restrict the amount of selected Compute resources that can be provisioned within designated compartments.

For the initial POC, the objective is to demonstrate compartment-specific Compute limits without introducing an unnecessarily complex quota model.

The existing Core Landing Zone connectivity test VM uses the shape `VM.Standard.E2.1.Micro`. This provides an existing Compute shape that can be used as the initial governance baseline.

## 2. Decision

The POC will introduce OCI Compute quota policies for the following application compartments:

| Target compartment | Compute shape | Maximum instance count |
|---|---|---:|
| APP-DEV-CMP (`ocipoc-app-dev-cmp`) | VM.Standard.E2.1.Micro | 4 |
| APP-TEST-CMP (`ocipoc-app-test-cmp`) | VM.Standard.E2.1.Micro | 4 |

The quota policies will be managed through OpenTofu in the existing `stacks/20-governance` stack.

The governance pipeline will follow the existing plan-and-approval deployment model.

## 3. Scope

The initial implementation covers:

- Compute instance-count quotas for the selected E2.1.Micro shape.
- Separate limits for APP-DEV-CMP and APP-TEST-CMP.
- Infrastructure as Code management through OpenTofu.
- Automated validation and plan generation through GitHub Actions.
- Reviewer approval before applying quota policy changes.
- Documentation of the quota configuration and deployment evidence.

## 4. Important clarification

The approved limit is an **instance-count limit**, not a general OCPU limit.

OCI Compute quotas are resource- and shape-specific. Limiting the number of E2.1.Micro instances does not automatically limit other Compute shapes or establish a universal OCPU ceiling.

Additional shape and resource quotas may be considered in a later iteration.

The exact OCI quota identifier and statement syntax must be verified against OCI's supported quota definitions before implementation.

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

No quota policy will be deployed without an explicit reviewed and approved plan.

## 7. Limitations and future enhancements

The initial POC is intentionally limited to one Compute shape.

Future enhancements may include:

- Additional Compute shape quotas.
- OCPU and memory quota controls where supported.
- Block Volume and other service quotas.
- Environment-specific quota profiles.
- Centralized quota reporting and compliance checks.
- Quota exception and approval workflows.

## 8. Expected outcome

The POC will demonstrate that application compartments have independently managed Compute consumption guardrails.

APP-DEV-CMP and APP-TEST-CMP will each have a maximum of four `VM.Standard.E2.1.Micro` instances under the approved quota policy baseline.

This is an initial governance control, not a complete production capacity-management strategy.
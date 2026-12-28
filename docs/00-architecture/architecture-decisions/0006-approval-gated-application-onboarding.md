# ADR-0006: Approval-Gated Application Onboarding Provisioning

- **Status:** Accepted
- **Date:** 2026-12-17
- **Decision owners:** Landing Zone platform team

## Context

The repository now supports a self-service application onboarding intake flow. A requester submits a GitHub Issue Form; automation generates a versioned Landing Zone request manifest, opens a pull request and validates the generated manifest. PR #7 (source issue #6) was merged after successful validation and a passing 35-test onboarding suite.

The intake workflow intentionally does not provision OCI resources. The next capability must translate a merged request into infrastructure while preserving separation of duties, explicit approvals, existing stack ownership and independent OpenTofu state.

The repository already uses separate plan and reviewer-approved apply workflows for governance and IAM. The onboarding provisioning lifecycle should follow the same safety principles rather than introduce a one-step issue-to-apply workflow.

## Decision

Adopt a staged, approval-gated onboarding architecture:

1. **Request intake:** GitHub Issue Form → generated YAML → pull request → automated validation → merge. This stage has no OCI provisioning permissions.
2. **Plan:** a separate platform-controlled workflow selects a merged manifest, revalidates it and generates a saved OpenTofu plan for the target stack.
3. **Review:** publish the plan and associate it with the exact request identifier, source commit and workflow run.
4. **Apply:** a separate workflow requires approval through a protected GitHub Environment, verifies the reviewed plan provenance and applies that exact plan.
5. **Verify:** capture resource identifiers and deployment evidence for subsequent stages.

The first provisioning implementation will be the **application compartment factory**. It will create application child compartments beneath the existing environment root selected by the request:

| Request environment | Existing parent compartment |
|---|---|
| POC | `poc-cmp` |
| Dev | `dev-cmp` |
| NonProd | `nonprod-cmp` |
| Prod | `prod-cmp` |

The four environment root compartments are existing tenancy resources and are not to be recreated by the application factory.

Application networking, IAM and governance remain separate deployment stacks with independent remote states and explicit ownership. The orchestration layer may sequence these stacks but must not combine their resources into one state.

## Safety constraints

- A request submission or PR merge must never trigger an OCI apply.
- Planning and applying must be separate workflow stages.
- Apply must use the exact reviewed saved plan, not silently generate a new plan.
- The apply workflow must verify the plan's source commit, request identity and workflow provenance.
- Protected GitHub Environment approval is mandatory before apply.
- Production requester authorization and Prod-specific approval policy must be implemented and tested before production use.
- Existing Core Landing Zone resources, shared networking, IAM policies, quota statements and legacy application compartments must not be silently moved, imported, replaced or deleted.
- The legacy `ocipoc-app-dev-cmp` and `ocipoc-app-test-cmp` compartments are excluded from new onboarding.
- Partial failures must not trigger automatic destructive rollback; recovery requires a separately reviewed action.
- No stack may take ownership of resources already managed by another stack without an explicit migration decision.

## Consequences

### Positive

- Request intake remains low privilege and safe to expose to application requesters.
- Platform reviewers can inspect infrastructure changes before approval.
- The exact reviewed plan is the artifact applied, improving auditability and reducing plan/apply drift.
- Independent state boundaries preserve existing stack ownership and enable staged delivery.
- The design supports later addition of spoke networking, IAM and governance without coupling them into the first factory implementation.

### Trade-offs

- The workflow is more complex than a single automated apply.
- Saved-plan artifact retention, provenance checks and stale-plan handling must be implemented.
- Production authorization and reviewer policy require explicit configuration and testing.
- Partial deployment recovery needs documented operational procedures.

## Implementation status at decision time

- **Implemented:** issue intake, manifest generation, PR creation and automated validation.
- **Verified:** PR #7 merged; workflow run `50079898308` passed generated-manifest validation and 35 onboarding tests.
- **Not implemented:** compartment factory, onboarding plan workflow, protected onboarding apply workflow, application networking orchestration and post-deployment verification.

This ADR records the approved direction; it does not claim the provisioning pipeline is already deployed.


## Implementation checkpoint — 2026-12-18

The application compartment stack and plan-only workflow have now been implemented and verified. GitHub Actions run 50248538359 (job 154978021873) succeeded on main at commit b474c911ea8945986af8fca265c77328495950aa.

The workflow resolved request GH-6, validated its merged manifest, exported the trusted environment root IDs from Stack 15, generated Stack 16 inputs, initialized the request-specific remote state, verified request identity, generated a saved plan and uploaded the plan artifact. The plan for onboarding-smoke-test-2-dev-cmp under dev-cmp is 1 to add, 0 to change, 0 to destroy. The uploaded artifact includes the binary plan, readable plan, metadata and lockfile; it expires 2026-12-19 07:30:51 UTC.

The workflow's missing Python dependency was resolved by pinning jsonschema 4.23.0 alongside PyYAML 6.0.2.

This verifies planning and artifact publication only. It does not mean the application compartment exists in OCI. The apply workflow remains to be implemented and tested, including protected-environment approval, exact saved-plan provenance, source/request identity, freshness and artifact checks. Production requester authorization and Prod-specific approval policy remain prerequisites before production use.

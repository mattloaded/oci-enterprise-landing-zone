# OCI Enterprise Landing Zone — Onboarding and Provisioning Architecture

**Status:** Proposed Architecture  
**Phase:** Phase 11 — End-to-End Landing Zone Provisioning and Onboarding  
**Date:** 2026-12-10

## 1. Purpose

This document defines the proposed architecture for automating OCI Enterprise Landing Zone provisioning through configuration-driven GitHub Actions workflows.

The objective is to allow the platform team to onboard new environments and applications using a standardized request, validated configuration, controlled infrastructure plans and approval-based deployment.

The implementation will reuse the existing Oracle Core Landing Zone foundation and independently managed OpenTofu stacks.

This is a POC-first design. Automation will be introduced incrementally without changing existing OCI infrastructure until the relevant plans are reviewed and approved.

## 2. Architecture principles

1. Use configuration-driven onboarding rather than manually maintaining environment-specific Terraform inputs.
2. Reuse Oracle Core Landing Zone and existing modules wherever practical.
3. Preserve independent OpenTofu state ownership.
4. Keep shared hub networking separate from application spoke networking.
5. Require validation before plan generation.
6. Require explicit approval before infrastructure changes.
7. Never silently move existing resources between compartments.
8. Keep IAM and governance ownership boundaries intact.
9. Support repeatable onboarding and safe retries.
10. Treat decommissioning and destructive changes as separate approval-controlled operations.

## 3. Compartment hierarchy and ownership

### 3.1 Target hierarchy

The approved organizational model uses environment compartments directly beneath the tenancy root.

```text
OCI Tenancy Root
|
+-- poc-cmp
|
+-- dev-cmp
|
+-- nonprod-cmp
|
+-- prod-cmp
|
+-- Shared platform compartments
    |
    +-- Existing network and platform services
```

The actual shared platform compartments remain independently managed according to their existing ownership and state boundaries.

**Approved naming migration for this POC:** The four existing root-level OCI compartments are approved for in-place renaming to `poc-cmp`, `dev-cmp`, `nonprod-cmp` and `prod-cmp`, preserving their existing OCIDs. The migration uses the existing `15-compartments` state key and explicit moved blocks for Terraform address changes. No compartment replacement or destruction is authorized.

### 3.2 Legacy POC application compartments

The following compartments were created during an earlier implementation stage:

- ocipoc-app-dev-cmp
- ocipoc-app-test-cmp

They were originally created beneath the POC compartment and were used for early application IAM, networking and governance experiments. During the approved rename, the parent becomes `poc-cmp`; the two nested legacy compartments retain their existing names and OCIDs.

The organizational model subsequently changed to the root-level POC, DEV, NONPROD and PROD environment hierarchy.

Consequently:

- These two application compartments are legacy POC resources.
- They are not part of the target compartment hierarchy.
- New application onboarding must not create or depend on them.
- They must not be used as the default destinations for future application IAM or governance policies.
- Existing resources, IAM policies, quota statements and state references must be inventoried before any retirement or migration.
- Their deletion is not included in the initial onboarding automation.

### 3.3 Target ownership model

| Component | Ownership |
|---|---|
| POC, DEV, NONPROD, PROD compartments | Compartment foundation |
| Shared network compartment | Platform/network team |
| Hub VCN and DRG | Platform/network team |
| Application VCNs and spokes | Application/environment onboarding |
| IAM groups and policies | Separate IAM stacks |
| Governance tags and quotas | Governance stack |

## 4. Existing OpenTofu state boundaries

The onboarding architecture must preserve the current state separation.

| Stack | Responsibility |
|---|---|
| `stacks/15-compartments` | Environment compartment foundation |
| `stacks/10-core` | Core Landing Zone and existing network foundation |
| `stacks/20-governance` | Governance tags and compute quota policies |
| Existing IAM stacks | Platform IAM, application IAM and IAM policy management |

The onboarding workflow will orchestrate these independent stacks. It must not combine their resources into a single OpenTofu state.

Each stack must retain its own backend configuration, plan artifact and deployment approval.

Any future change in resource ownership must be handled through an explicit state migration and reviewed plan.

## 5. Configuration-driven onboarding

The onboarding request is the primary input to the provisioning workflow.

Current files:

- `schemas/landing-zone-request.schema.json`
- `config/onboarding/poc-landing-zone.yaml`
- `scripts/validate_landing_zone_request.py`
- `tests/onboarding/`

The request defines:

- Tenancy region and service label.
- Approved compartment hierarchy.
- Hub networking mode: create or reuse.
- Application network CIDRs and subnet definitions.
- Identity profile.
- Governance profile.
- Approved quota configuration.
- Optional security service configuration.

The current request schema and sample are an initial POC implementation. They must be aligned with the corrected compartment hierarchy before they become provisioning inputs.

In particular, the legacy APP-DEV and APP-TEST compartment references must be removed from the target onboarding configuration.

## 6. Proposed provisioning workflow

The end-to-end workflow will follow this sequence.

### Step 1 — Request submission

A platform administrator or authorized requester submits a version-controlled Landing Zone request.

### Step 2 — Configuration validation

The validation workflow checks:

- JSON Schema compliance.
- Compartment naming and duplicate names.
- Parent-child hierarchy.
- CIDR uniqueness and subnet containment.
- Region and network configuration.
- Approved governance and identity profiles.
- Quota configuration and compartment references.

No OCI infrastructure changes occur during this stage.

### Step 3 — Preflight checks

The workflow verifies existing OCI dependencies where appropriate:

- Tenancy and region availability.
- Existing compartment inventory.
- Existing hub and DRG.
- CIDR conflicts with existing networks.
- Required permissions.
- Existing resources and ownership.

### Step 4 — Compartment provisioning

The compartment factory adopts the four existing root-level compartments through explicit state address moves and renames them in place to the approved names. It must preserve all four existing OCIDs and must not replace or destroy the compartments. The two legacy nested application compartments remain managed separately and unchanged.

It must support:

- Parent and child compartment definitions.
- Standard tags.
- Existing compartment detection.
- Idempotent behavior.
- Parent-child relationship verification.

The target hierarchy is POC, DEV, NONPROD and PROD directly beneath the tenancy root.

### Step 5 — Hub provisioning or insertion

The workflow supports two modes:

**Create:** Provision a new shared hub using approved network inputs.

**Reuse:** Discover and validate an existing hub and register it as the shared network foundation for the new onboarding request.

Hub insertion must account for DRG ownership, VCN attachments, route tables, gateways and shared network security controls.

For the current POC, reuse the existing hub unless a separately approved architecture change requires otherwise.

### Step 6 — Application spoke onboarding

Application onboarding provisions the required application VCNs, subnet tiers, DRG attachments, route tables and security configuration.

Each application must be mapped to its approved environment compartment.

New application resources must not use the legacy APP-DEV or APP-TEST compartments.

### Step 7 — IAM integration

The workflow consumes approved identity inputs and invokes the existing IAM automation.

IAM provisioning remains independently state-managed.

It must not overwrite existing platform IAM or unrelated application IAM resources.

### Step 8 — Governance integration

The workflow applies the approved governance baseline, including tagging and applicable quota configuration.

Governance must target the corrected compartment hierarchy and approved workload scope.

Cloud Guard remains disabled in the current POC baseline unless explicitly enabled through a separate reviewed change.

### Step 9 — Post-provision verification

The workflow verifies:

- Compartment hierarchy.
- Network and DRG attachments.
- Subnet and route configuration.
- IAM groups and policy scope.
- Governance policy and quota configuration.
- Deployment outputs and resource identifiers.

A deployment summary is retained for audit and handoff.

## 7. Pipeline approval and safety model

The pipeline will separate validation, planning and applying.

```text
Onboarding Request
       |
       v
Schema and Semantic Validation
       |
       v
OCI Preflight Checks
       |
       v
Generate Stack-Specific Plans
       |
       v
Reviewer Approval
       |
       v
Apply Approved Stack Plans
       |
       v
Post-Deployment Verification
       |
       v
Deployment Summary
```

Each stack must generate and retain its own reviewed plan artifact.

The apply workflow must use the exact approved plan artifact rather than silently generating a different plan.

GitHub protected environments will be used for approval-controlled deployment.

No infrastructure change may be performed solely because a request passed validation.

## 8. Failure handling and idempotency

The orchestration workflow must account for partial deployment.

- Record the completion status of each stack.
- Preserve stack-specific deployment outputs.
- Allow safe retries after identifying the failed stage.
- Avoid recreating resources already owned by another stack.
- Never automatically destroy successfully provisioned resources following a later-stage failure.
- Require explicit approval for cleanup or rollback operations.

## 9. Implementation roadmap

The implementation will proceed incrementally.

| Step | Work item |
|---|---|
| 1 | Document and approve onboarding architecture |
| 2 | Correct compartment hierarchy in onboarding request |
| 3 | Update validation rules and test fixtures |
| 4 | Map request fields to existing OpenTofu stacks |
| 5 | Implement compartment factory pipeline |
| 6 | Implement hub reuse and insertion workflow |
| 7 | Implement application spoke onboarding |
| 8 | Integrate IAM and governance pipelines |
| 9 | Add approval-controlled orchestration |
| 10 | Add post-deployment verification and operational documentation |

## 10. Out of scope for the initial POC

- Automatic migration of existing OCI resources.
- Automatic deletion of legacy APP-DEV and APP-TEST compartments.
- Combining existing OpenTofu states.
- Automatic production deployment without approval.
- Automatic Cloud Guard enablement.
- Destructive rollback or decommissioning without separate approval.

## 11. Acceptance criteria

The architecture will be considered implemented when an authorized requester can submit a valid Landing Zone request and the controlled pipeline can:

1. Validate the request.
2. Provision the approved environment compartments.
3. Reuse or provision the approved shared hub.
4. Onboard application spokes.
5. Apply the approved IAM and governance baselines.
6. Verify the deployed resources.
7. Retain plans, approvals, outputs and deployment evidence.

All operations must preserve existing state boundaries and resource ownership.

---

**Document status:** Proposed architecture for Phase 11. This document describes the intended design, not a claim that end-to-end provisioning has already been implemented.

## 12. Implementation checkpoint — 2026-12-17

### Implemented

The request-intake portion of this architecture is now implemented:

- GitHub Issue Form for one application per request.
- Issue-to-YAML generator with controlled defaults.
- Automated pull request creation.
- PR validation of generated manifests and onboarding tests.
- Smoke-test PR #7 merged to `main` (merge commit `d5a9d5df5967fbec90c3150feb92f57100ad9071`).
- Successful PR workflow run `50079898308`; generated manifest validation passed and all 35 onboarding tests passed.

This is an intake milestone only. It does not provision OCI resources.

### Approved next-stage implementation order

1. **Application compartment factory:** create a dedicated stack that creates application child compartments under existing `poc-cmp`, `dev-cmp`, `nonprod-cmp` or `prod-cmp` roots according to the validated request.
2. **Plan workflow:** select a merged manifest, revalidate it, generate a saved plan and publish the plan plus source/request metadata for review.
3. **Approval-gated apply:** use a separate workflow and protected GitHub Environment; verify that the saved plan belongs to the reviewed source commit and apply that exact artifact.
4. **Application networking stack:** only after the compartment factory contract and outputs are stable, create spoke VCNs/subnets and attach them to the approved shared hub.
5. **IAM and governance integration:** reuse existing pipelines and policies within their current ownership boundaries.

### Non-negotiable controls

- Merging a request must never trigger an apply.
- The plan and apply stages must be separate.
- Apply must use the exact reviewed saved plan, not a newly generated plan.
- Each stack keeps its own remote state and explicit resource ownership.
- The four environment root compartments are pre-existing foundations; the application factory creates children only.
- Legacy `ocipoc-app-dev-cmp` and `ocipoc-app-test-cmp` are excluded from new onboarding.
- Existing Core Landing Zone, networking, IAM and governance resources must not be silently moved, imported, replaced or deleted.
- Partial failure must not trigger automatic destructive rollback.
- Production requester authorization and Prod-specific approval policy must be implemented and tested before production use.

**Document status:** Intake architecture implemented; provisioning architecture approved as the next direction but not yet implemented.


## 13. Implementation checkpoint — 2026-12-18: application compartment plan

The application-compartment planning stage is now implemented and has passed a real GitHub Actions run. Run 50248538359 (job 154978021873) completed successfully on main at commit b474c911ea8945986af8fca265c77328495950aa.

The workflow uses the validated merged manifest and trusted environment compartment IDs exported from Stack 15. It generates request-specific Stack 16 inputs, initializes a separate backend state key for the request, verifies immutable request identity, generates a saved plan and uploads the plan plus readable output, metadata and lockfile.

For GH-6 (onboarding-smoke-test-2), the plan targets onboarding-smoke-test-2-dev-cmp under dev-cmp and reports 1 to add, 0 to change, 0 to destroy. Artifact application-compartment-plan-50248538359 (ID 17203869061) expires 2026-12-19 07:30:51 UTC.

The workflow's CI dependency installation now pins PyYAML 6.0.2 and jsonschema 4.23.0. All plan workflow steps completed, including artifact upload.

**Deployment status:** plan generated successfully; no apply was run and no OCI application compartment was created by this workflow. The approval-gated apply workflow and its protected-environment, reviewer, provenance and stale-plan controls remain to be implemented and verified.

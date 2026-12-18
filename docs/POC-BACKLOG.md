# OCI Landing Zone POC — Backlog

## 1. IAM Pipeline Architecture

Build three independent IAM pipelines with separate responsibilities, validation, permissions and OpenTofu state boundaries.

### 1.1 Platform IAM Self-Service Pipeline

- [x] Initial platform IAM user creation through GitHub Actions.
- [x] Assign users to approved platform IAM groups.
- [x] Predefined platform role selection.
- [x] OpenTofu plan artifact generation and separate apply workflow.
- [x] Remote state tracking and post-apply plan verification.
- [x] Dedicated Platform IAM workflow naming and source-workflow validation.
- [x] Protected GitHub Environment approval for apply.
- [ ] Support onboarding existing OCI IAM users.
- [ ] Support approved platform group membership changes.
- [ ] Expand platform role catalog with controlled permission sets.
- [ ] Enforce platform-only access boundaries.
- [ ] Add request metadata and deployment audit records.

### 1.2 Application IAM Self-Service Pipeline

- [x] Create separate application IAM request workflow.
- [x] Support application selection as a workflow input (APP-DEV and APP-TEST; legacy POC scope only).
- [x] Define developer, operator and read-only application roles.
- [x] Manage application-specific group memberships for existing OCI users.
- [x] Create six application-specific IAM groups.
- [x] Separate plan and reviewer-approved apply workflows.
- [x] Enforce selected application role and membership inputs.
- [x] Use dedicated remote state.
- [ ] Support additional user lifecycle operations.
- [ ] Prevent cross-application access through automated policy tests.
- [ ] Add request metadata and deployment audit records.

Architecture note:
APP-DEV-CMP and APP-TEST-CMP are legacy application compartments created during the original POC/IAM implementation beneath POC-CMP. The target organizational model is now four environment compartments directly beneath the tenancy root: POC, DEV, NONPROD and PROD. The legacy application compartments are not target destinations for new onboarding. Existing IAM policies, quota statements, workloads and state references must be inventoried before any migration or retirement; no automatic deletion or movement is authorized.

### 1.3 OCI IAM Policy Management Pipeline

- [x] Create a separate OpenTofu IAM policy management stack.
- [x] Manage OCI IAM policies through OpenTofu.
- [x] Maintain policy definitions as code in Git.
- [x] Separate APP-DEV and APP-TEST application role policies (legacy POC policy scope; do not extend for new onboarding).
- [x] Create a separate shared network-use policy in TOP-CMP.
- [x] Use separate remote state ownership.
- [x] Generate plan artifacts and require reviewer approval before apply.
- [x] Successfully deploy seven policies.
- [ ] Introduce a centrally maintained approved policy template and permission catalog.
- [ ] Support controlled policy retirement and lifecycle management.
- [ ] Validate policy statements against custom approved rules.
- [ ] Reject unauthorized tenancy-wide permissions.
- [ ] Detect wildcard and excessive permissions.
- [ ] Detect unauthorized cross-application and platform access.
- [ ] Keep existing Core Landing Zone foundation policies untouched.

Known POC limitation:
The shared network policy grants both application developer groups use virtual-network-family in NETWORK-CMP. This is broader than narrowly scoped network-use permissions and is not strict network isolation. It does not grant network administration. Narrow the policy for production.

## 2. Governance Policy Pipeline

Dedicated stack: stacks/20-governance

The governance stack has separate state and deployment ownership. It must not recreate or overwrite Core Landing Zone foundation IAM policies or the seven application IAM policies managed by stacks/66-iam-policies.

### 2.1 Initial POC capabilities

- [x] Create the OCI defined tag namespace `poc-governance`.
- [x] Define six standard governance tag keys: Environment, Application, Owner, CostCenter, ManagedBy and DataClassification.
- [ ] Configure defined tag defaults on selected compartments.
- [x] Deploy the initial shape-specific Compute quota policy for `VM.Standard.E2.1.Micro` in legacy APP-DEV-CMP and APP-TEST-CMP; this is historical POC scope, not the target environment quota design.
- [ ] Assess Cloud Guard configuration and prerequisites.
- [ ] Review Cloud Guard plan and impact before enabling or changing it.
- [ ] Implement governance configuration validation in CI/CD.
- [ ] Add separate plan and reviewer-approved apply workflows.
- [ ] Document governance exceptions and approval requirements.

Deployment evidence:
- Defined-tag namespace and six tag definitions deployed in run `48491217435`.
- Compute quota policy deployed in run `48512915717` (1 added, 0 changed, 0 destroyed). Its original live OCI statements used parent path `ocipoc-poc-cmp`, with values 2 for legacy APP-DEV-CMP and 4 for legacy APP-TEST-CMP. The repository configuration now uses `poc-cmp` as the parent path. Governance plan/validation run `48562094186` succeeded; the quota update is not yet applied and will follow the in-place parent rename.

Quota limitation:
This is a shape-specific core-count quota for `VM.Standard.E2.1.Micro`, not a universal OCPU ceiling or a limit on other shapes.

Tagging approach:
Preserve existing freeform tags. Introduce defined tags as an additional governance standard; do not force a disruptive migration of existing resources during the POC.

Cloud Guard approach:
Cloud Guard is disabled in the current Core LZ configuration. Assess the tenancy configuration and required permissions first. Any enablement or configuration change must be separately planned and approved.

### 2.2 Future governance and security controls

- [ ] Evaluate OCI Security Zones for restricted workloads.
- [ ] Implement OPA/Conftest governance rules.
- [ ] Integrate Checkov and evaluate custom OCI checks.
- [ ] Add scheduled governance compliance checks.
- [ ] Add governance reporting and exception tracking.
- [ ] Evaluate additional OCI-native security and governance capabilities.

Security Zones caution:
Treat Security Zones as an assessment first. Their restrictions can affect existing resources and should not be enabled without an impact review.

## 3. Central IAM Role and Policy Catalog

- [ ] Create a central catalog of approved platform roles.
- [ ] Create a central catalog of approved application roles.
- [ ] Maintain reusable policy templates.
- [ ] Define approved OCI services, resource types, verbs and permission scopes.
- [ ] Define restricted and prohibited policy patterns.
- [ ] Define platform, application and shared-resource boundaries.
- [ ] Ensure all three pipelines consume consistent catalog definitions.
- [ ] Prevent application pipelines from modifying platform role definitions.
- [ ] Introduce versioning and review controls for catalog changes.

Suggested repository structure:

```text
policies/
├── catalog/
│   ├── platform/
│   └── applications/
├── rules/
│   ├── allowed-permissions.yaml
│   ├── restricted-statements.yaml
│   └── policy-scope-rules.yaml
└── tests/
    ├── positive/
    └── negative/
```

## 4. IAM Policy-as-Code and Security Scanning

### Initial security controls

- [ ] Validate policy syntax and structure.
- [ ] Introduce custom OCI IAM policy statement validation.
- [ ] Detect wildcard permissions and `all-resources` grants.
- [ ] Detect overly broad `manage` permissions.
- [ ] Detect tenancy-wide grants where compartment scope is required.
- [ ] Detect unauthorized cross-application access.
- [ ] Detect application roles with platform-level privileges.
- [ ] Add positive and negative policy test cases.

### Future security tooling

- [ ] Integrate Checkov for Terraform/OpenTofu security scanning.
- [ ] Evaluate Checkov custom checks for OCI IAM resources.
- [ ] Integrate OPA/Conftest for organization-specific policy-as-code enforcement.
- [ ] Block deployments when mandatory security rules fail.
- [ ] Support warning-only findings for explicitly approved exceptions.
- [ ] Scan policy changes in pull requests, not only during deployment workflows.
- [ ] Add scheduled security and policy compliance scans.
- [ ] Evaluate OCI-native security and governance capabilities for additional visibility.

**Security principle:** Checkov alone must not be treated as comprehensive OCI IAM policy validation. Dedicated OCI IAM policy parsing and custom rules are required.

## 5. Common CI/CD Governance Controls

- [ ] Use separate workflow permissions and least-privilege execution identities.
- [ ] Validate all workflow inputs against approved catalogs.
- [ ] Separate plan generation from apply.
- [ ] Retain reviewed plan artifacts securely.
- [ ] Validate the source commit associated with every plan.
- [ ] Introduce protected GitHub Environment approval for privileged deployments.
- [ ] Introduce independent approval and separation of duties.
- [ ] Retain requester, approver, commit, plan and deployment metadata.
- [ ] Add deployment failure notifications.
- [ ] Add post-deployment verification.
- [ ] Add drift detection and reporting.

## 6. Existing IAM and Identity Integration

- [ ] Preserve existing Core Landing Zone IAM foundation groups and policies.
- [ ] Avoid recreating or importing existing foundation resources unnecessarily.
- [ ] Integrate user lifecycle with the corporate OCI Identity Domain.
- [ ] Treat SSO and MFA as integrations with the existing corporate identity platform.
- [ ] Replace long-lived OCI API signing credentials with a suitable short-lived authentication mechanism.

## 7. Implementation Order

1. Stabilize the initial Platform IAM Self-Service pipeline.
2. Complete Application IAM Self-Service.
3. Complete the independent OCI IAM Policy Management pipeline.
4. Implement the Governance Policy pipeline in stacks/20-governance, including defined tags and the initial Compute quota baseline.
5. Assess Cloud Guard configuration and prerequisites; review impact before any enablement.
6. Introduce custom OCI IAM policy validation.
7. Integrate Checkov and OPA/Conftest.
8. Add independent approvals, audit reporting and scheduled governance scans.
9. Build parameterized application onboarding for Hub-and-Spoke network deployments.
10. Rename the four existing root-level environment compartments in place under the approved migration plan, preserving their OCIDs; keep the two legacy nested application compartments unchanged and separately assess any future migration.

## 8. Design Principles

- Platform IAM, Application IAM and IAM Policy Management remain separate pipelines.
- Governance Policy has its own stack and state boundary.
- All pipelines use approved, centrally maintained role and policy definitions.
- No arbitrary policy statements from self-service workflow inputs.
- Application teams cannot grant themselves platform privileges or access to other applications.
- Shared network permissions must be explicitly documented and narrowed for production.
- Existing Core Landing Zone foundation policies remain owned by the Core LZ stack.
- Every infrastructure change requires plan review and explicit approval.
- SSO and MFA integrate with the existing corporate identity platform rather than being recreated by this POC.
- POC shortcuts and known limitations must be documented rather than presented as production-ready controls.

## 9. End-to-End Landing Zone Provisioning and Onboarding Pipeline

Objective: provide a repeatable, approval-controlled onboarding path so a new
application Landing Zone can be provisioned from approved configuration rather
than requiring operators to manually run individual stacks.

### 9.1 Compartment factory

- [x] Define the initial versioned onboarding input schema and POC request sample.
- [ ] Align the request schema, sample and tests to the target root-level POC/DEV/NONPROD/PROD compartment hierarchy.
- [ ] Define environment templates for the approved target hierarchy.
- [ ] Create only the approved target environment compartments and any explicitly approved children through a dedicated pipeline; do not recreate legacy APP-DEV or APP-TEST compartments.
- [ ] Validate compartment hierarchy, naming, tags, ownership and idempotency.
- [ ] Publish compartment OCIDs as verified outputs for downstream stacks.

### 9.2 Hub Landing Zone provisioning/insertion

- [ ] Create a dedicated pipeline to provision the shared Hub Landing Zone or register/attach an approved existing hub.
- [ ] Automate hub VCN, DRG, gateways, route tables, attachments, shared subnets and security dependencies as applicable.
- [ ] Validate region, CIDR plan, routing dependencies and shared-network ownership.
- [ ] Publish hub and DRG identifiers for application onboarding.

### 9.3 Application/spoke onboarding

- [ ] Create application/spoke compartments and VCN/subnet tiers from approved templates.
- [ ] Attach each spoke to the approved shared hub/DRG.
- [ ] Apply approved route tables, NSGs and service connectivity.
- [ ] Validate CIDR uniqueness, isolation and permitted connectivity.
- [ ] Integrate application IAM groups/policies, governance tags and quota profiles.

### 9.4 Orchestration and deployment safety

- [ ] Orchestrate the compartment, hub, spoke, IAM and governance pipelines in dependency order.
- [ ] Keep independent OpenTofu state boundaries and stack ownership.
- [ ] Validate all request inputs and generate separate plans per stack.
- [ ] Retain exact plan artifacts and require protected GitHub Environment approval before apply.
- [ ] Add post-deployment verification, outputs, audit metadata and deployment summary.
- [ ] Handle retries and partial failures safely; do not automatically destroy successfully created infrastructure.
- [ ] Document controlled change, expansion and decommission workflows; destructive teardown requires separate approval.

Target compartment model:
`poc-cmp`, `dev-cmp`, `nonprod-cmp` and `prod-cmp` are the approved names for the four direct children of the tenancy root. The four existing OCI compartments will be renamed in place, preserving their existing OCIDs; replacement and destruction are out of scope. `ocipoc-app-dev-cmp` and `ocipoc-app-test-cmp` remain legacy POC compartments with unchanged names and OCIDs beneath the renamed `poc-cmp` parent, and are excluded from new onboarding. Their retirement or migration requires dependency inventory and separate approval.

Target sequence:
Request → input validation → compartment hierarchy → hub provisioning or
registration → application spoke onboarding → IAM/governance baselines →
verification and handoff.


## 10. Checkpoint update — 2026-12-17

### 10.1 Application onboarding intake — completed

- [x] Publish the GitHub Issue Form for one application per request.
- [x] Generate a request-specific YAML manifest from the issue submission.
- [x] Open a pull request containing the generated manifest.
- [x] Validate generated request manifests in GitHub Actions.
- [x] Run positive and negative onboarding unit tests in CI.
- [x] Merge smoke-test PR [#7](https://github.com/mattloaded/oci-enterprise-landing-zone/pull/7) after successful PR validation.

Verification evidence:

- PR #7 merged to `main` on 2026-12-17; merge commit: `d5a9d5df5967fbec90c3150feb92f57100ad9071`.
- PR validation run: `50079898308`.
- Generated request: `config/onboarding/requests/issue-6-onboarding-smoke-test-2-dev.yaml`.
- The generated manifest passed the standalone Landing Zone request validator.
- Onboarding test suite passed: 35 tests.
- The intake workflow only generates and validates configuration and opens a PR. It does not authenticate to OCI, run OpenTofu, or provision resources.

This status supersedes earlier backlog statements that the Issue Form and generator were still pending.

### 10.2 Next implementation — approval-gated provisioning

The next work item is the application compartment factory, not direct end-to-end provisioning.

1. Define a dedicated OpenTofu stack for application child compartments, with independent remote state and explicit ownership.
2. Map each request environment to its existing root compartment: POC → `poc-cmp`, Dev → `dev-cmp`, NonProd → `nonprod-cmp`, Prod → `prod-cmp`.
3. Build a plan workflow that consumes only a merged request manifest and produces a saved plan artifact.
4. Require review of the plan and protected GitHub Environment approval before apply.
5. Apply only the exact saved plan associated with the reviewed commit; verify commit identity, artifact integrity/availability and workflow provenance.
6. Keep application networking in a separate stack and implement it only after compartment-factory outputs and contracts are stable.
7. Integrate IAM and governance through their existing ownership boundaries; do not silently import, move, replace or delete legacy resources.

### 10.3 Explicit non-goals for the next step

- Do not create or rename the four tenancy-root environment compartments.
- Do not use legacy `ocipoc-app-dev-cmp` or `ocipoc-app-test-cmp` for new requests.
- Do not modify existing IAM policies, quota statements, Core Landing Zone resources or network resources as a side effect.
- Do not let request submission or PR merge trigger an OCI apply.
- Do not combine compartment, network, IAM and governance resources into one OpenTofu state.
- Do not perform automatic destructive rollback after partial deployment; recovery must be explicit and reviewed.

Production requester authorization, Prod-specific approval policy and the exact GitHub Environment reviewer configuration remain to be designed and tested before production use.


## 2026-12-18 checkpoint — application compartment plan pipeline

The dedicated application compartment stack and plan-only workflow are now implemented. The successful verification run is 50248538359 (job 154978021873) on main, commit b474c911ea8945986af8fca265c77328495950aa.

For request GH-6, the workflow generated a saved plan for onboarding-smoke-test-2-dev-cmp under dev-cmp. The plan reports 1 create, 0 updates and 0 destroys. The artifact application-compartment-plan-50248538359 contains the binary plan, human-readable plan, metadata and lockfile. It expires after one day (2026-12-19 07:30:51 UTC).

The workflow successfully resolved the manifest, revalidated/generated inputs, exported trusted Stack 15 environment compartment IDs, initialized the request-specific Stack 16 backend, checked immutable request identity, generated the saved plan and uploaded the artifact. The missing CI dependency was corrected by pinning jsonschema 4.23.0 alongside PyYAML 6.0.2.

**Important:** This is plan-only evidence. No OCI application compartment was created. The approval-gated apply workflow, protected-environment reviewer configuration and exact-plan provenance/freshness checks remain outstanding. The next backlog item is to implement and test those controls before considering an apply.

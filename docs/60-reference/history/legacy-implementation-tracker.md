# OCI Enterprise Landing Zone — Implementation Tracker

## 1. Project objective

Build a reusable OCI Enterprise Landing Zone using Oracle's
Core Landing Zone implementation as the foundation.

The solution will provide:

- Standardized OCI tenancy and compartment foundations
- Isolated hub-and-spoke networking
- Centralized governance and security controls
- Platform and application landing zones
- Centralized IAM and identity lifecycle automation
- Golden Image Factory for approved hardened images
- Git-based Infrastructure as Code and CI/CD
- Policy as Code and automated security validation

## 2. Project principles

1. Reuse Oracle's upstream Core Landing Zone implementation.
2. Pin upstream dependencies to a known release.
3. Keep reusable modules separate from deployment stacks.
4. Isolate OpenTofu state by stack and environment.
5. Apply least privilege and separation of duties.
6. Use environment-specific configuration rather than long-lived branches.
7. Require plan review and explicit approval before infrastructure changes.
8. Do not store credentials, private keys or state files in Git.
9. Distinguish implemented capabilities from planned capabilities.

## 3. Repository strategy

- Repository: `oci-enterprise-landing-zone`
- Default branch: `main`
- Deployment model: Monorepo for POC
- Environment configuration: `config/<environment>/`
- Reusable components: `modules/`
- Independent deployment units: `stacks/`
- IaC CLI: OpenTofu
- CI/CD: GitHub Actions
- Upstream foundation: Oracle Core Landing Zone v1.6.1

Future production repositories may be separated from this monorepo
after the POC architecture and module boundaries are stable.

## 4. Implementation status

Status definitions:

- NOT STARTED: Work has not begun.
- IN PROGRESS: Implementation is underway.
- BLOCKED: Waiting for a dependency or decision.
- VALIDATION: Implementation exists but requires verification.
- COMPLETED: Implementation and verification are complete.
- DEFERRED: Intentionally postponed.

### Phase 0 — Repository foundation

Status: IN PROGRESS

- [x] Create GitHub repository.
- [x] Establish main branch.
- [x] Create initial README.
- [x] Establish repository folder structure.
- [ ] Complete versions.yaml.
- [ ] Complete CODEOWNERS.
- [ ] Complete repository strategy ADR.
- [ ] Complete implementation tracker.
- [ ] Validate .gitignore.
- [ ] Remove temporary diagnostic files.
- [ ] Commit and push the clean repository baseline.

Exit criteria:
Repository structure is complete, documented and clean.

### Phase 1 — Toolchain and upstream integration

Status: VALIDATION

- [x] Install Git and GitHub CLI workflow prerequisites.
- [x] Install OpenTofu CLI (tested: v1.13.11).
- [x] Configure OCI CLI.
- [x] Configure OCI API-key authentication for local administration.
- [x] Clone Oracle Core Landing Zone.
- [x] Check out Oracle Core Landing Zone v1.6.1.
- [x] Run OpenTofu initialization without backend in a clean temporary copy.
- [x] Run OpenTofu validation successfully.
- [ ] Record exact local OCI CLI and supporting tool versions.
- [ ] Integrate pinned upstream source into the project.
- [ ] Validate module inputs and outputs.
- [ ] Establish repeatable dependency initialization.

OpenTofu compatibility evidence:

- OpenTofu: `1.13.11`, Windows amd64.
- Upstream root requirement: `>= 1.4.0`.
- OCI provider: `9.15.0` from the local lockfile copied into the test copy; upstream-tag lockfile provenance remains to be confirmed.
- Initialization: `tofu init -backend=false -lockfile=readonly` — successful after enabling Git for Windows long paths (`core.longpaths=true`).
- Validation: `tofu validate` — successful.
- Scope limitation: This verifies root-configuration initialization and validation only. It does not verify remote backend behavior, tenancy-specific planning, OCI deployment, CI authentication or production readiness.

Exit criteria:
The project consumes a pinned and validated Oracle implementation
through the selected OpenTofu CLI.

### Phase 2 — Bootstrap and state management

Status: NOT STARTED

- [ ] Define bootstrap architecture.
- [ ] Design an end-to-end Landing Zone Provisioning pipeline with approved configuration inputs and environment profiles.
- [ ] Define dependency ordering and orchestration across tenancy, compartment, hub/network, governance and application stacks.
- [ ] Define state storage and access model.
- [ ] Define state isolation by stack and environment.
- [ ] Define CI identity and authentication model.
- [ ] Evaluate OCI Workload Identity Federation.
- [ ] Implement local bootstrap workflow.
- [ ] Validate state recovery and access restrictions.

Exit criteria:
A secure and repeatable bootstrap process is available.

### Phase 3 — Core landing zone and compartment foundation

Status: IN PROGRESS

- [x] Create POC parent compartment under the tenancy root.
- [x] Create legacy POC application compartments (APP-DEV and APP-TEST) beneath POC; retained as historical resources, not part of the target hierarchy.
- [x] Create DEV, NONPROD and PROD environment compartments under the tenancy root.
- [x] Apply baseline freeform tags to the new environment compartments.
- [x] Isolate compartment deployment in the dedicated `stacks/15-compartments` OpenTofu stack and remote state.
- [ ] Build a parameterized compartment-factory pipeline to create the approved parent and pre-populated child-compartment hierarchy.
- [ ] Validate compartment names, parent-child relationships, tags, ownership and idempotency before apply.
- [ ] Define and validate final ownership/mapping of existing Core LZ shared compartments.
- [ ] Define platform and application compartment access boundaries.
- [x] Establish initial platform IAM foundation groups and policies through the Core LZ.
- [x] Deploy application IAM groups and the initial application policy set through separate pipelines.
- [ ] Complete governance controls and validate policy boundaries.
- [ ] Assess and plan any required moves of existing workload resources into the new compartments.

Deployment evidence (2026-12-09):

- `tofu validate` succeeded in `stacks/15-compartments`.
- Reviewed plan showed exactly 6 creates, 0 changes and 0 destroys.
- Apply completed successfully: 6 compartments added, 0 changed, 0 destroyed.
- The stack uses a separate remote state key: `landing-zone/15-compartments/terraform.tfstate`; the Core LZ state was not modified.
- Existing resources have not been moved. Resource ownership changes and associated IAM policy updates remain separate work.

Compartment factory migration evidence (2026-12-10):

- Refactored `stacks/15-compartments` to use stable logical keys: `poc`, `dev`, `nonprod`, and `prod`.
- Updated the four existing root-level compartment names in place; no compartment was recreated or destroyed.
- Compartment apply workflow run `48566370808` completed successfully: 0 added, 4 changed, 0 destroyed.
- All four original compartment OCIDs were preserved.
- Existing remote state key `landing-zone/15-compartments/terraform.tfstate` was retained.
- The two legacy nested application compartments remain unchanged and managed by the compartment stack.
- IAM and application policy references were reviewed. Existing references to the legacy application compartments and separate Core Landing Zone compartments remain valid.

Verified root-level environment compartment mapping:

| Logical key | Compartment name | Preserved OCID |
|---|---|---|
| `poc` | `poc-cmp` | `ocid1.compartment.oc1..aaaaaaaa2o5khjugnu4zs4vvamnzmnvtkpppxghiwgmjfvx6shlav2samfbq` |
| `dev` | `dev-cmp` | `ocid1.compartment.oc1..aaaaaaaa6wrdwrf7omws6wpjrjvqibb4izxhacrtkluvolgavmrcxay7wgbq` |
| `nonprod` | `nonprod-cmp` | `ocid1.compartment.oc1..aaaaaaaa5j7eivwwyc3fo3izb6cujjfrvo5suoyrae6gxxadgtw3jhisdcia` |
| `prod` | `prod-cmp` | `ocid1.compartment.oc1..aaaaaaaasp7r2dcouxyh4mztcwdacgnnnossvej4yinrnkax5gq6dsezre5a` |

The OCIDs are unchanged from before the rename. The names and logical keys are aligned with the onboarding contract.

Exit criteria:
Core tenancy foundations are deployed and verified, with
compartment ownership and access boundaries defined.

### Phase 4 — Hub-and-spoke networking

Status: IN PROGRESS — DEPLOYED, VALIDATION REMAINS

Implemented topology:

- Hub VCN: 10.10.0.0/16
- App-Dev VCN: 10.20.0.0/16
- App-Test VCN: 10.30.0.0/16
- Shared DRG and hub/spoke attachments
- Private web, application and database subnets in the spokes
- Service Gateway connectivity where configured
- Centralized egress through an Ubuntu VM network virtual appliance (NVA)
- NVA performs IPv4 forwarding and SNAT for spoke egress
- Spoke default routes use the DRG and centralized hub routing
- No Bastion or jump host
- No per-spoke NAT Gateway

Implementation notes:

- Hub and spoke network resources are currently owned in NETWORK-CMP.
- The Ubuntu NVA is a network appliance for centralized egress, not a Bastion host.
- Existing resource migration to the new application compartments is deferred until after the demo.
- Centralized flow-log resources have been configured, but successful delivery of log records to Object Storage has not yet been verified.

Remaining validation:

- [ ] Verify end-to-end spoke-to-internet egress through the NVA.
- [ ] Verify spoke isolation and permitted east-west paths.
- [ ] Verify route tables, DRG route distributions and NSGs.
- [ ] Verify flow-log delivery and retention behavior.
- [ ] Document operational recovery and NVA availability considerations.

Exit criteria:
The deployed topology and its routing/security behavior are tested
and documented.

### Phase 5 — Governance and security

Status: IN PROGRESS — TAGGING AND COMPUTE QUOTA DEPLOYED; CLOUD GUARD ASSESSMENT NEXT

Dedicated implementation stack: stacks/20-governance

Initial POC scope:

- [x] Create the OCI defined tag namespace `poc-governance`.
- [x] Define six standard governance tag keys: Environment, Application, Owner, CostCenter, ManagedBy and DataClassification.
- [ ] Configure defined tag defaults on selected compartments.
- [x] Deploy the initial shape-specific Compute quota policy for `VM.Standard.E2.1.Micro` in the legacy APP-DEV-CMP and APP-TEST-CMP compartments (historical POC baseline; not the target governance scope).
- [ ] Assess Cloud Guard configuration, prerequisites and current tenancy state.
- [ ] Review the Cloud Guard impact and plan before enabling or changing it.
- [x] Implement governance configuration validation and plan/apply CI/CD.
- [ ] Add OPA/Conftest policy checks.
- [ ] Add Checkov scanning and evaluate custom checks.
- [ ] Assess Security Zones for restricted workloads before any adoption.

Deployment evidence (2026-12-10):

- Defined-tag namespace and six tag definitions deployed successfully through run `48491217435` (7 added, 0 changed, 0 destroyed).
- Shape-specific Compute quota deployed successfully through run `48512915717` (1 added, 0 changed, 0 destroyed).
- Quota family/name: `compute-core` / `standard-e2-micro-core-count`; quota value 2 in legacy APP-DEV-CMP and 4 in legacy APP-TEST-CMP (verified from live OCI quota policy statements on 2026-12-10).
- The quota statements use the renamed parent path `poc-cmp`, while retaining the legacy child compartment names.
- Governance plan workflow run `48566842995` completed successfully with no changes. The deployed infrastructure matches the current governance configuration; no governance apply was necessary.
- Quota OCID: `ocid1.quota.oc1..aaaaaaaascqtn2xddsl542uu6mliy5jewba2i5dkj6d5xxvhugp6bfyc7zzq`.

Governance boundaries and limitations:

- The deployed quota is shape-specific and is not a universal Compute OCPU ceiling or a limit on other shapes.
- The governance stack must not recreate or overwrite Core Landing Zone foundation IAM policies.
- The governance stack must not take ownership of the seven application IAM policies already deployed by the separate IAM Policy Management stack.
- Existing freeform tags remain in place; defined tags will be introduced as an additional standard.
- Security Zones are an assessment item, not an automatic deployment, because their restrictions may affect existing resources.
- Cloud Guard is disabled in the current Core LZ configuration; any enablement must be reviewed as a distinct, approved change.

Exit criteria:
Governance policies are documented, tested and enforced
at the intended hierarchy levels through an approval-controlled pipeline.

### Phase 6 — Platform landing zone

Status: IN PROGRESS

- [x] Deploy shared Core LZ compartments and shared networking foundation.
- [x] Deploy centralized logging and service connector resources.
- [ ] Build a Hub Landing Zone deployment pipeline to provision or attach the shared hub foundation and its required network components.
- [ ] Add controlled hub insertion/registration into the end-to-end Landing Zone deployment workflow, including DRG, attachments, route tables and shared services as applicable.
- [ ] Define platform service ownership and operational boundaries.
- [ ] Complete monitoring and alerting architecture.
- [ ] Validate log delivery and operational alerting.
- [ ] Document shared security services and support procedures.

Exit criteria:
A repeatable platform landing zone deployment is available and
its shared services are operationally validated.

### Phase 7 — Application landing zone

Status: IN PROGRESS

- [x] Deploy initial App-Dev and App-Test VCNs and subnet tiers for the original POC network demonstration; their future compartment placement must follow the corrected environment model.
- [x] Establish application-specific IAM groups and role assignments.
- [ ] Implement parameterized application onboarding for new Hub-and-Spoke environments.
- [ ] Build an application onboarding pipeline that consumes approved compartment, network, IAM and governance inputs.
- [ ] Automate spoke VCN/subnet creation and attachment to the approved shared hub/DRG through the pipeline.
- [ ] Validate network CIDR uniqueness, route/DRG dependencies, security boundaries and environment-specific configuration before apply.
- [ ] Define application-specific governance and network attachment inputs.
- [ ] Validate the end-to-end application onboarding workflow.
- [ ] Revisit resource migration into the new application compartments after the demo.

Exit criteria:
Applications can be onboarded through a standardized process.

### Phase 8 — Centralized IAM pipelines

Status: COMPLETED — INITIAL POC IMPLEMENTATION

#### Platform IAM Self-Service

- [x] Implement user creation through GitHub Actions.
- [x] Assign users to approved platform IAM groups.
- [x] Implement predefined platform role selection.
- [x] Separate plan and apply workflows.
- [x] Generate and retain reviewed OpenTofu plan artifacts.
- [x] Verify remote state after deployment with a fresh no-drift plan.
- [x] Protect apply through a GitHub Environment with reviewer approval.
- [ ] Support existing-user onboarding and additional lifecycle operations.

#### Application IAM Self-Service

- [x] Implement a separate application IAM request workflow.
- [x] Support the original APP-DEV and APP-TEST selections (legacy POC IAM scope; future requests must select approved environment compartments).
- [x] Define developer, operator and read-only application roles.
- [x] Create six application-specific IAM groups for the original APP-DEV and APP-TEST scope (legacy POC implementation).
- [x] Assign existing OCI users to approved application groups.
- [x] Separate validation, plan and reviewer-approved apply workflows.
- [x] Use a dedicated remote state.
- [ ] Add further request metadata, lifecycle operations and security validation.

#### OCI IAM Policy Management

- [x] Implement a separate OpenTofu policy-management stack.
- [x] Create six application role policies scoped to legacy APP-DEV-CMP and APP-TEST-CMP (existing deployed policies; do not extend this scope for new onboarding).
- [x] Create a separate shared network-use policy in TOP-CMP.
- [x] Use dedicated remote state and plan artifact.
- [x] Protect apply through a GitHub Environment with reviewer approval.
- [x] Successfully deploy seven policies.
- [ ] Implement custom OCI IAM policy statement validation.
- [ ] Detect wildcard, excessive and unauthorized cross-scope permissions.

Known POC limitation:

The shared network policy grants both application developer groups use virtual-network-family in NETWORK-CMP. This is broader than a narrowly scoped network-use permission and does not provide strict network isolation. It does not grant network administration. Production implementation should narrow this permission to the required network resources and actions.

Identity integration boundary:

OCI legacy IAM user creation and group membership do not provision Identity Domain login, corporate SSO or MFA. SSO and MFA remain integration points with the existing corporate identity platform and are intentionally outside this POC's implementation scope.

Exit criteria:
Platform IAM, Application IAM and IAM Policy Management are independently
controlled, reviewed, validated and auditable.

### Phase 9 — Golden Image Factory

Status: NOT STARTED

- [ ] Define approved image catalogue.
- [ ] Define image hardening baseline.
- [ ] Define image build pipeline.
- [ ] Define vulnerability scanning.
- [ ] Define image compliance checks.
- [ ] Define image approval and publication workflow.
- [ ] Define approved image OCID distribution.
- [ ] Restrict workload provisioning to approved images.
- [ ] Define image patching and retirement lifecycle.

Exit criteria:
Only approved and validated images are available
for supported workload provisioning workflows.

### Phase 11 — End-to-end Landing Zone provisioning and onboarding pipelines

Status: IN PROGRESS — REQUEST CONTRACT, VALIDATION AND ISSUE-TO-PR INTAKE COMPLETED; PROVISIONING NOT STARTED

Objective:
Make new Landing Zone onboarding repeatable and largely self-service through
approved GitHub Actions workflows, with OpenTofu stacks remaining independently
owned and independently state-managed.

Planned capabilities:

- [x] Define the versioned Landing Zone request contract (`landingzone.oci/v1alpha1`) and POC sample.
- [x] Define the JSON Schema with strict object shapes, fixed root names, environment enum, CIDR syntax, hub create/reuse conditional fields, subnet tiers and governance quota structure.
- [x] Implement the Python semantic validator for compartment hierarchy, environment-parent/suffix mapping, unique application names and compartment assignment, CIDR containment/overlap, and approved quota references.
- [x] Add positive and negative onboarding fixtures and automated unit tests.
- [x] Add GitHub Actions validation for pull requests, pushes affecting onboarding files and manual dispatch; validation does not require OCI credentials and does not provision OCI.
- [x] Build a GitHub Issue Form for one application onboarding request per issue.
- [x] Generate a request-specific YAML file from the issue form and open a pull request; keep the existing POC sample as a stable validation fixture.
- [ ] Add platform review and explicit production approval controls before any production plan/apply.
- [ ] Implement a dedicated application compartment-factory stack and approval-gated pipeline to create application child compartments beneath the correct environment root.
- [ ] Implement a Hub Landing Zone pipeline for hub provisioning or controlled insertion into an existing tenancy foundation.
- [ ] Orchestrate hub networking dependencies, including VCN, DRG, attachments, route tables, gateways, shared subnets and required security controls.
- [ ] Implement an application/spoke onboarding pipeline that creates application compartments, VCNs and subnet tiers and attaches them to the approved hub.
- [ ] Integrate IAM group/policy, tagging, quota and other governance baselines into the onboarding sequence.
- [ ] Add preflight checks for naming, CIDR overlap, region subscription, compartment parentage, permissions and required configuration.
- [ ] Generate separate plans per stack, retain exact reviewed plan artifacts and require protected-environment approval before each apply.
- [ ] Preserve stack-level remote-state isolation and explicit ownership boundaries; do not combine unrelated stacks into one state.
- [ ] Add post-deployment verification, outputs/IDs, deployment summary and audit metadata.
- [ ] Add safe retry/idempotency behavior and failure handling for partially completed onboarding.
- [ ] Document onboarding, change, expansion and decommission workflows; destructive teardown must require separate explicit approval.

Target compartment hierarchy:

- `poc-cmp`, `dev-cmp`, `nonprod-cmp` and `prod-cmp` are the approved names for the four direct children of the tenancy root. The existing four OCI compartments were successfully renamed in place in workflow run `48566370808`, preserving all four OCIDs.
- The two legacy compartments `ocipoc-app-dev-cmp` and `ocipoc-app-test-cmp` remain unchanged beneath `poc-cmp`. They are not part of the target four-compartment factory contract and must not be used for new onboarding.
- Governance quota statements now target the renamed parent path. Governance plan run `48566842995` confirmed no changes were required.
- The separate Oracle Core Landing Zone hierarchy, including its existing shared compartments and networking foundation, remains under its existing ownership. The `ocipoc` Core LZ service label is unchanged.
- Do not delete or migrate legacy compartments/resources until IAM policies, quota statements, workloads and OpenTofu state references have been inventoried and a separate approved retirement/migration plan exists.

Current onboarding intake target:
GitHub Issue Form → generated request YAML → pull request → schema and semantic
validation → platform review/approval → stack-specific OpenTofu plans → protected,
approved applies → post-deployment verification and handoff.

The GitHub Issue Form and generator are implemented. PR #7 (source issue #6) was merged to `main` on 2026-12-17 after its generated manifest passed validation and the onboarding test suite. The intake workflow creates a request-specific YAML file and PR; it does not provision OCI. One application per issue remains the initial design to keep ownership, review and audit scope clear.

Production exposure and requester authorization remain policy decisions to resolve before production use. The Issue Form itself cannot enforce team membership; any author/team restriction must be implemented and tested in automation before the workflow is treated as a production control.

Design constraints:
- Reuse Oracle Core Landing Zone and existing stacks/modules wherever practical.
- Keep the POC implementation minimal; introduce orchestration incrementally.
- Keep hub/shared-network ownership separate from application spoke ownership.
- Do not silently move existing resources or change existing IAM ownership.
- Every apply remains plan-reviewed and approval-controlled.

Exit criteria:
A new application Landing Zone can be onboarded from a reviewed configuration
through a controlled pipeline, with compartments, hub connectivity, network,
IAM and governance baselines created and independently verifiable.

### Phase 10 — CI/CD and production readiness

Status: NOT STARTED

- [ ] Implement GitHub Actions validation.
- [ ] Implement OpenTofu formatting and validation checks.
- [ ] Implement Checkov and policy checks.
- [ ] Implement plan generation and review.
- [ ] Implement protected deployment environments.
- [ ] Implement short-lived OCI CI authentication.
- [ ] Validate state security and recovery.
- [ ] Document operational procedures.
- [ ] Complete architecture and security documentation.

Exit criteria:
The deployment lifecycle is repeatable, controlled and auditable.

## 5. POC demonstration scope

The initial demonstration should focus on:

1. Repository structure and architecture.
2. Oracle Core Landing Zone integration.
3. Compartment hierarchy and remote state isolation.
4. Hub-and-spoke networking with centralized NVA egress design.
5. Platform IAM Self-Service.
6. Application IAM Self-Service.
7. OCI IAM Policy Management.
8. Governance Policy pipeline as it is implemented and verified.
9. Golden Image Factory architecture and production roadmap.

Only verified capabilities should be presented as implemented.
Items still under design or validation must be identified accordingly.

## 6. Deployment safety

- Never commit OCI credentials or private keys.
- Never commit OpenTofu state.
- Review every OpenTofu plan before deployment.
- Do not run `tofu apply` without explicit approval.
- Validate route tables, DRG attachments and NSG rules.
- Keep POC and production configuration separate.
- Record significant architecture decisions in docs/adr/.

## 7. Change log

| Date | Change |
|------|--------|
| 2026-12-05 | Established consolidated implementation roadmap and repository strategy |
| 2026-12-05 | Recorded successful OpenTofu 1.13.11 initialization and validation of Oracle Core Landing Zone v1.6.1 root configuration |

| 2026-12-09 | Renamed both Platform IAM workflows and verified matching concurrency groups plus the approved-apply source workflow path |
| 2026-12-09 | Successfully ran the renamed Platform IAM plan workflow; existing test-user and group membership refreshed with no infrastructure changes |
| 2026-12-09 | Deployed and verified Platform IAM Self-Service plan/apply workflows with protected approval |
| 2026-12-09 | Deployed Application IAM Self-Service with six application groups and approved APP-DEV/APP-TEST memberships |
| 2026-12-09 | Deployed seven OCI IAM policies through the independent IAM Policy Management pipeline |
| 2026-12-09 | Recorded the dedicated stacks/20-governance implementation scope and governance pipeline roadmap |
| 2026-12-09 | Created and applied six environment compartments through the dedicated OpenTofu stack with a separate remote state; plan and apply showed 6 adds, 0 changes and 0 destroys |
| 2026-12-10 | Deployed the `poc-governance` defined-tag namespace and six tag definitions through the protected governance pipeline |
| 2026-12-10 | Deployed shape-specific `VM.Standard.E2.1.Micro` Compute quota policy for APP-DEV-CMP (2) and APP-TEST-CMP (4); Cloud Guard assessment is next |
| 2026-12-10 | Added Phase 11 roadmap for end-to-end Landing Zone provisioning and onboarding pipelines covering compartment hierarchy, hub provisioning/insertion, spoke onboarding, IAM, governance and controlled orchestration |
| 2026-12-10 | Documented the corrected root-level POC/DEV/NONPROD/PROD compartment model and classified APP-DEV/APP-TEST compartments as legacy POC resources pending dependency review and approved retirement/migration planning |
| 2026-12-10 | Approved in-place rename of the four root-level environment compartments with OCIDs preserved; updated governance quota paths and passed preparation plan/validation workflow run `48562094186` (subsequently superseded by completed rename and clean governance verification) |
| 2026-12-10 | Completed in-place rename of four root-level environment compartments through workflow run `48566370808` (0 added, 4 changed, 0 destroyed); preserved all OCIDs and verified governance alignment with clean plan run `48566842995` |
| 2026-12-11 | Completed onboarding request contract, strict JSON Schema, Python semantic validation, positive/negative fixtures and GitHub Actions validation workflow; latest local verification passed 14/14 onboarding tests and the standalone request validator |
| 2026-12-11 | Confirmed onboarding UX direction: GitHub Issue Form → generated request YAML → PR → validation → platform approval → separately approved stack plans/applies; Issue Form and generator remain pending |


## 12. Session checkpoint — 2026-12-17

Completed since the previous checkpoint:

- [x] Implemented the application onboarding GitHub Issue Form and issue-to-YAML generator.
- [x] Implemented automated PR validation of generated onboarding request manifests.
- [x] Added regression coverage for optional subnet responses and generator/validator behavior.
- [x] Merged PR [#7](https://github.com/mattloaded/oci-enterprise-landing-zone/pull/7) into `main` (merge commit `d5a9d5df5967fbec90c3150feb92f57100ad9071`).
- [x] Verified PR workflow run `50079898308`: generated manifest validation passed and all 35 onboarding tests passed.
- [x] Confirmed the intake workflow does not contain OCI provisioning or OpenTofu apply steps.

Current boundary:

The merged onboarding capability ends at a validated, reviewed and merged request manifest. No OCI compartments, VCNs, subnets, IAM policies or governance resources are provisioned by this intake workflow.

Next approved implementation sequence:

1. Define and implement a dedicated application compartment factory with its own OpenTofu stack and remote state.
2. Build a plan workflow that consumes a merged request and creates a saved, reviewable plan.
3. Build a separate apply workflow that applies only the exact reviewed plan after protected GitHub Environment approval.
4. Add application networking/spoke provisioning as a separate stack after the compartment factory contract is stable.
5. Integrate IAM and governance baselines without taking ownership of existing legacy resources.

The application compartment factory must create application child compartments under exactly one of the approved roots (`poc-cmp`, `dev-cmp`, `nonprod-cmp`, `prod-cmp`) according to the request environment. Do not create new root compartments, do not use legacy `ocipoc-app-dev-cmp` or `ocipoc-app-test-cmp` for new onboarding, and do not migrate or delete existing resources as part of this work.

The approved orchestration model keeps stack states and ownership separate. Planning is a separate action from request merge; applying requires approval and must use the exact saved plan associated with the reviewed source commit. Failed or partial onboarding must not trigger automatic destructive rollback.


## 2026-12-18 checkpoint — application compartment planning

The first provisioning slice has been implemented and its plan workflow has completed successfully. This is a plan-generation milestone only; no OCI application compartment has been created.

Implemented in this slice:

- Dedicated stacks/16-application-compartments OpenTofu stack with its own request-specific remote state.
- Request input generator that revalidates the merged onboarding manifest and maps the application to one of the four trusted environment root compartment IDs exported from Stack 15.
- Immutable request identity check before planning; request IDs use GH-<issue-number> and are not reusable for another application.
- Plan-only GitHub Actions workflow at .github/workflows/application-compartment-plan.yml, supporting automatic manifest-merge detection and manual retry by request ID.
- Saved plan, readable plan output, request/source metadata and lockfile uploaded as a workflow artifact.
- Python CI dependencies pinned to PyYAML 6.0.2 and jsonschema 4.23.0.

Verification evidence — 2026-12-18:

- Workflow run 50248538359, job 154978021873, completed successfully on main at commit b474c911ea8945986af8fca265c77328495950aa.
- Request: GH-6; application: onboarding-smoke-test-2; target child compartment: onboarding-smoke-test-2-dev-cmp; parent environment: dev-cmp.
- OpenTofu plan: 1 to add, 0 to change, 0 to destroy.
- Artifact: application-compartment-plan-50248538359 (artifact ID 17203869061); includes the saved plan, plan text, metadata and lockfile. The artifact is temporary and expires 2026-12-19 07:30:51 UTC.
- The run completed request resolution, dependency installation, Stack 15 remote-state initialization and trusted compartment ID export, Stack 16 generation/format/validation, request-specific backend initialization, immutable identity check, plan generation, metadata generation and artifact upload.

Remaining before any application compartment is provisioned:

- Implement and verify the separate reviewer-approved apply workflow.
- Configure and test the protected GitHub Environment and required reviewers.
- Verify plan artifact provenance, source SHA, request identity, freshness and artifact availability at apply time; apply only the exact saved plan.
- Execute a controlled apply only after the apply workflow and approval controls have been reviewed and explicitly approved.

Do not interpret a successful plan as an applied OCI change. The current checkpoint does not establish that the application compartment exists in OCI.

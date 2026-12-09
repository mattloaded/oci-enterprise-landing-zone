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
- [ ] Define state storage and access model.
- [ ] Define state isolation by stack and environment.
- [ ] Define CI identity and authentication model.
- [ ] Evaluate OCI Workload Identity Federation.
- [ ] Implement local bootstrap workflow.
- [ ] Validate state recovery and access restrictions.

Exit criteria:
A secure and repeatable bootstrap process is available.

### Phase 3 — Core landing zone

Status: IN PROGRESS

- [x] Create POC parent compartment under the tenancy root.
- [x] Create POC application compartments (APP-DEV and APP-TEST) beneath POC.
- [x] Create DEV, NONPROD and PROD environment compartments under the tenancy root.
- [x] Apply baseline freeform tags to the new environment compartments.
- [x] Isolate compartment deployment in the dedicated `stacks/15-compartments` OpenTofu stack and remote state.
- [ ] Define and validate final ownership/mapping of existing Core LZ shared compartments.
- [ ] Define platform and application compartment access boundaries.
- [ ] Configure core IAM foundations.
- [ ] Configure core governance controls.
- [ ] Validate policies and permissions.
- [ ] Assess and plan any required moves of existing workload resources into the new compartments.

Deployment evidence (2026-12-09):

- `tofu validate` succeeded in `stacks/15-compartments`.
- Reviewed plan showed exactly 6 creates, 0 changes and 0 destroys.
- Apply completed successfully: 6 compartments added, 0 changed, 0 destroyed.
- The stack uses a separate remote state key: `landing-zone/15-compartments/terraform.tfstate`; the Core LZ state was not modified.
- Existing resources have not been moved. Resource ownership changes and associated IAM policy updates remain separate work.

Exit criteria:
Core tenancy foundations are deployed and verified, with
compartment ownership and access boundaries defined.

### Phase 4 — Hub-and-spoke networking

Status: NOT STARTED

Target topology:

- Hub VCN: 10.10.0.0/16
- App-Dev VCN: 10.20.0.0/16
- App-Test VCN: 10.30.0.0/16
- New POC-owned DRG
- Hub and spoke DRG attachments
- Private web, application and database subnets
- Service Gateway connectivity
- No public ingress
- No firewall/NVA in the initial POC
- No Bastion or jump host in the initial POC

Tasks:

- [ ] Configure hub VCN.
- [ ] Configure DRG and attachments.
- [ ] Configure App-Dev VCN.
- [ ] Configure App-Test VCN.
- [ ] Review DRG route distributions and route tables.
- [ ] Review NSGs and security lists.
- [ ] Verify spoke isolation.
- [ ] Verify absence of unintended internet routes.
- [ ] Review OpenTofu plan.
- [ ] Deploy only after explicit approval.
- [ ] Verify deployed OCI resources.

Exit criteria:
The isolated network topology is deployed and its
routing and security behavior is verified.

### Phase 5 — Governance and security

Status: NOT STARTED

- [ ] Define tenancy-level governance.
- [ ] Define environment-level governance.
- [ ] Define restricted workload governance.
- [ ] Implement tagging standards.
- [ ] Implement quota guardrails.
- [ ] Implement OCI policies.
- [ ] Evaluate Cloud Guard configuration.
- [ ] Evaluate Security Zones for restricted workloads.
- [ ] Integrate OPA and Rego policy checks.
- [ ] Integrate Checkov scanning.

Exit criteria:
Governance policies are documented, tested and enforced
at the intended hierarchy levels.

### Phase 6 — Platform landing zone

Status: NOT STARTED

- [ ] Define platform service boundaries.
- [ ] Define shared platform compartments.
- [ ] Define centralized logging architecture.
- [ ] Define monitoring and alerting architecture.
- [ ] Define shared security services.
- [ ] Define reusable platform modules.
- [ ] Validate platform deployment workflow.

Exit criteria:
A repeatable platform landing zone deployment is available.

### Phase 7 — Application landing zone

Status: NOT STARTED

- [ ] Define application onboarding model.
- [ ] Define application compartment structure.
- [ ] Define application IAM boundaries.
- [ ] Define application network attachment model.
- [ ] Define application-specific governance.
- [ ] Define reusable application templates.
- [ ] Validate application onboarding.

Exit criteria:
Applications can be onboarded through a standardized process.

### Phase 8 — Centralized IAM pipeline

Status: IN PROGRESS

#### Platform IAM Self-Service

- [x] Implement user creation through GitHub Actions.
- [x] Assign users to approved platform IAM groups.
- [x] Implement predefined platform role selection.
- [x] Separate plan and apply workflows.
- [x] Generate and retain reviewed OpenTofu plan artifacts.
- [x] Verify remote state after deployment with a fresh no-drift plan.
- [x] Rename dedicated Platform IAM workflows.
- [x] Align workflow concurrency groups and validate the renamed source workflow path.
- [x] Successfully execute the renamed Platform IAM plan workflow and confirm a no-change plan.
- [ ] Support existing-user onboarding.

#### Application IAM Self-Service

- [ ] Implement separate application IAM workflow.
- [ ] Define application-specific users and groups.
- [ ] Define approved application roles.
- [ ] Enforce application compartment boundaries.
- [ ] Prevent cross-application and platform privilege escalation.

#### IAM Policy Management

- [ ] Implement separate OCI IAM policy management workflow.
- [ ] Create central policy and permission catalog.
- [ ] Manage policy definitions as code.
- [ ] Implement controlled policy deployment.
- [ ] Preserve existing Core Landing Zone foundation policies.

#### IAM Security and Governance

- [ ] Implement custom OCI IAM policy validation.
- [ ] Detect wildcard and excessive permissions.
- [ ] Detect unauthorized tenancy-wide policies.
- [ ] Detect cross-application access.
- [ ] Integrate Checkov.
- [ ] Integrate OPA/Conftest.
- [ ] Implement approval and audit controls.

Exit criteria:
Platform and application IAM lifecycle management and
policy deployment are independently controlled, reviewed,
validated and auditable.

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

## 5. Monday demonstration scope

The initial demonstration should focus on:

1. Repository structure and architecture.
2. Oracle Core Landing Zone integration.
3. POC compartment and network design.
4. Hub-and-spoke isolation approach.
5. Governance and security design.
6. CI/CD validation workflow.
7. Golden Image Factory architecture.
8. Roadmap towards production readiness.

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
| 2026-12-09 | Successfully demonstrated OCI IAM user creation and approved group membership through separate plan/apply GitHub Actions workflows; fresh OpenTofu plan confirmed no drift |
| 2026-12-09 | Renamed both Platform IAM workflows and verified matching concurrency groups plus the approved-apply source workflow path |
| 2026-12-09 | Successfully ran the renamed Platform IAM plan workflow; existing test-user and group membership refreshed with no infrastructure changes |
| 2026-12-09 | Started separation of Platform IAM, Application IAM and IAM Policy Management pipelines |
| 2026-12-09 | Created and applied six environment compartments through the dedicated OpenTofu stack with a separate remote state; plan and apply showed 6 adds, 0 changes and 0 destroys |

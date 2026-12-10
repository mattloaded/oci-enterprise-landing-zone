# OCI Governance Pipeline — Demo and User Guide

## 1. Purpose

The OCI Governance Pipeline provides a controlled, Git-based way to define, validate and plan governance configuration for the OCI Enterprise Landing Zone.

It brings two related capabilities together:

1. **OCI governance configuration** — OpenTofu configuration for shared governance resources, beginning with a standard defined-tag namespace and tag keys.
2. **Policy as Code** — YAML-based rules and automated tests that check whether application IAM policy requests follow the approved POC permission and scope boundaries.

The pipeline uses GitHub as the source of truth and GitHub Actions to run validation and generate an OpenTofu plan. Infrastructure changes are not made by the plan workflow.

## 2. What the governance capability does

### 2.1 Standard tagging foundation

The OpenTofu stack at `stacks/20-governance` defines:

- Defined tag namespace: `ocipoc-governance`
- `Environment` — environment associated with a resource.
- `Application` — application or workload associated with a resource.
- `Owner` — responsible team or individual.
- `CostCenter` — cost allocation reference.
- `ManagedBy` — managing tool or process.
- `DataClassification` — data sensitivity classification.

The namespace is configured at the tenancy root. The tag definitions are managed as separate OpenTofu resources and use a dedicated remote state key:

`landing-zone/20-governance/terraform.tfstate`

This is an initial tagging foundation. The current stack does **not** yet configure mandatory tag enforcement or defined-tag defaults on compartments. Existing freeform tags are not replaced.

### 2.2 Policy as Code

The `policies/` directory contains the initial application IAM policy governance rules:

- Approved permission combinations by role and scope.
- Restricted statement patterns.
- Application and shared-network scope rules.
- Positive test fixtures that should be accepted.
- Negative test fixtures that should be rejected.

The Python validator at `scripts/validate_policies.py` loads these YAML files and checks policy fixtures against the rules.

The initial test cases cover:
- A valid APP-DEV Developer policy.
- An APP-DEV policy attempting to target APP-TEST.
- A Developer policy using the APP-DEV Operator group.

The validator is an initial POC control, not a complete OCI IAM policy-language parser. Its supported statement format is intentionally narrow; see the limitations section.

## 3. Repository layout

Relevant files:

```text
.github/
  workflows/
    governance-plan.yml

docs/
  GOVERNANCE-PIPELINE-GUIDE.md

policies/
  catalog/
    platform/
    applications/
  rules/
    allowed-permissions.yaml
    restricted-statements.yaml
    policy-scope-rules.yaml
  tests/
    positive/
      valid-app-developer.yaml
    negative/
      cross-application-access.yaml
      invalid-role-group.yaml

scripts/
  validate_policies.py

stacks/
  20-governance/
    backend.tf
    main.tf
    outputs.tf
    provider.tf
    variables.tf
    versions.tf
```

The policy catalog folders are reserved for approved policy definitions and templates. They currently contain placeholders; the active initial rules and test fixtures are under `policies/rules/` and `policies/tests/`.

## 4. How the workflow operates

Workflow: **OCI Governance - Validate and Plan**

File: `.github/workflows/governance-plan.yml`

The workflow has two jobs.

### Job A — Validate Governance Configuration

This job runs for:
- Pull requests targeting `main` when governance, policy or workflow paths change.
- A manual `workflow_dispatch` run.

It performs the following checks:

1. Checks out the repository.
2. Sets up Python 3.12.
3. Installs the pinned PyYAML dependency.
4. Runs `python scripts/validate_policies.py`.
5. Installs OpenTofu 1.9.0.
6. Checks provider lockfile platform checksums.
7. Checks OpenTofu formatting.
8. Initializes the stack without configuring the remote backend.
9. Runs `tofu validate`.

A failed policy test or OpenTofu validation step fails this job.

### Job B — Generate Governance Plan

This job runs when:
- Changes are pushed to `main` under the configured governance paths.
- The workflow is manually dispatched from `main`.

It:
1. Checks out the main-branch source.
2. Installs OpenTofu.
3. Configures OCI API-key authentication from GitHub Secrets.
4. Initializes the dedicated OCI Object Storage remote state.
5. Runs formatting and OpenTofu validation.
6. Executes `tofu plan`.
7. Saves a readable plan output and uploads the plan artifact.

The plan artifact is named `governance-plan-<run_id>` and is retained for one day.

**Important:** A plan is a preview, not a deployment. This workflow does not run `tofu apply` and does not create or change OCI resources.

### Trigger behavior at a glance

| Trigger | Validation job | Plan job |
|---|---:|---:|
| Pull request to main with matching paths | Yes | No |
| Push to main with matching paths | No | Yes |
| Manual run on main | Yes | Yes |

For a change that needs both checks before merge, use a pull request to run validation. After the approved change is merged, the push trigger generates the main-branch plan. A manual run on main is useful for a combined validation and plan demonstration.

## 5. How to use it for a demo

### Demonstration A — Run the governance pipeline

1. Open the repository on GitHub.
2. Select **Actions**.
3. Open **OCI Governance - Validate and Plan**.
4. Select **Run workflow**.
5. Select branch `main`.
6. Start the workflow.
7. Open the resulting run and inspect both jobs.

Expected successful checks include:
- Python setup and dependency installation.
- Policy as Code test execution.
- OpenTofu formatting and configuration validation.
- OCI authentication and remote-state initialization.
- Governance plan generation and artifact upload.

A successful workflow means validation and planning completed. It does not mean the tag namespace or tags were deployed.

### Demonstration B — Explain the policy tests

Open the three YAML fixtures under `policies/tests/`.

- `positive/valid-app-developer.yaml` is expected to pass because the role, group, permission and application compartment match the current allowlist and scope rules.
- `negative/cross-application-access.yaml` is expected to fail because an APP-DEV policy attempts to target the APP-TEST compartment.
- `negative/invalid-role-group.yaml` is expected to fail because the Developer role uses the Operator group.

The validator treats a negative fixture as a successful test when the policy is rejected for its declared expected rule. This is how the pipeline demonstrates both acceptance and rejection behavior.

### Demonstration C — Review the OpenTofu plan

In the **Generate Governance Plan** job:
1. Open the **Generate Governance plan** step.
2. Review the proposed resource actions and summary.
3. Confirm the plan is the expected scope before any future apply process.
4. Open the job's Artifacts section and download `governance-plan-<run_id>` if you need the saved plan and readable plan output.

Do not approve or apply a plan solely because the workflow is green. Review the actual resource actions and target tenancy first.

## 6. Latest validation evidence

The initial combined manual validation and plan run completed successfully:

- Workflow: **OCI Governance - Validate and Plan**
- Run ID: `48487733400`
- Branch: `main`
- Result: successful
- Validation job: successful
- Plan job: successful
- Policy test step: successful
- OpenTofu format and validation: successful
- Governance plan artifact: uploaded

Run link:
https://github.com/mattloaded/oci-enterprise-landing-zone/actions/runs/48487733400

The workflow result confirms the validator and plan steps completed without error. For a live demo, open the policy test step to show the individual fixture result lines and open the plan step to show the actual resource-change summary.

## 7. Current implementation status

| Capability | Current status |
|---|---|
| Governance OpenTofu stack and dedicated remote state configuration | Implemented |
| Defined-tag namespace and six tag definitions in code | Implemented in configuration; not yet applied |
| Mandatory tag enforcement and compartment tag defaults | Not implemented |
| Quota policies | Planned |
| Cloud Guard assessment | Planned |
| Security Zones impact assessment | Deferred / assessment only |
| YAML permission allowlist and scope rules | Initial POC rules implemented |
| Positive and negative policy fixtures | Implemented |
| Python policy validator in GitHub Actions | Implemented and successfully executed |
| OpenTofu validation and plan workflow | Implemented and successfully executed |
| Approval-gated governance apply workflow | Not implemented |
| OPA/Conftest and Checkov integration | Planned |

## 8. Important boundaries and POC limitations

- The governance stack has its own state and must not take ownership of Core Landing Zone foundation IAM policies or the seven application IAM policies managed by `stacks/66-iam-policies`.
- The current validator supports a limited statement form: `Allow group <group> to <manage|use|read> <resource-type> in compartment <compartment>`.
- It is not a complete parser for OCI IAM policy grammar. Conditions, dynamic groups, nested statement constructs and other policy forms are outside its current coverage.
- The validator checks the configured pattern restrictions and the implemented application/network scope logic. Not every declarative `rule` entry in the YAML rule files is independently interpreted by the current Python implementation.
- The current test fixtures demonstrate three specific cases. They do not prove that every possible unsafe OCI policy statement will be detected.
- The shared application developer network permission currently uses `use virtual-network-family` in `NETWORK-CMP`. This is a documented POC simplification, not strict network isolation; production permissions should be narrowed.
- Cloud Guard is disabled in the existing Core Landing Zone configuration. Assess impact and prerequisites before proposing enablement.
- Security Zones are not being deployed in this POC because restrictions may affect existing resources.
- SSO and MFA remain integration points with the existing corporate identity platform and are outside this POC implementation.

## 9. Next steps

1. Inspect and record the individual policy fixture output and the governance plan resource summary.
2. Extend the validator with stronger schema checks, additional OCI IAM statement cases and broader positive/negative tests.
3. Populate the platform and application policy catalogs and connect catalog definitions to the validation process.
4. Add Checkov and/or OPA/Conftest after defining the checks they should enforce.
5. Implement defined-tag defaults and mandatory-tag strategy after reviewing impact and target compartments.
6. Design quota guardrails and assess Cloud Guard configuration.
7. Add a protected, reviewer-approved apply workflow only after the plan and target scope are reviewed.

## 10. Demo talk track

A concise way to explain the capability:

> The Governance Pipeline brings governance controls into the same Git-based operating model as the rest of the Landing Zone. We define standard tagging and policy rules as code, validate policy requests using positive and negative tests, and use OpenTofu to generate a reviewed plan for OCI governance resources. The pipeline separates validation and planning from deployment, so a successful run does not automatically change the tenancy. The current POC demonstrates the tagging foundation and initial application IAM policy checks; quota controls, Cloud Guard assessment, stronger policy analysis and approval-gated deployment are the next stages.

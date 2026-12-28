# OCI Governance Pipeline — Demo and User Guide

## 1. Purpose

The OCI Governance Pipeline provides a controlled, Git-based way to define, validate, plan and deploy governance configuration for the OCI Enterprise Landing Zone.

It brings together two related capabilities:

1. **OCI governance configuration** — OpenTofu configuration for shared governance resources, including the defined-tag namespace, tag keys and the deployed shape-specific Compute quota policy.
2. **Policy as Code** — YAML-based rules and automated tests that check whether application IAM policy requests follow the approved POC permission and scope boundaries.

GitHub is the source of truth. GitHub Actions validates changes and generates OpenTofu plans. Deployment is performed separately through a protected, reviewer-approved apply workflow.

## 2. What the governance capability does

### 2.1 Standard tagging foundation

The OpenTofu stack at `stacks/20-governance` defines:

- Defined tag namespace: `poc-governance`
- `Environment` — environment associated with a resource.
- `Application` — application or workload associated with a resource.
- `Owner` — responsible team or individual.
- `CostCenter` — cost allocation reference.
- `ManagedBy` — managing tool or process.
- `DataClassification` — data sensitivity classification.

The namespace is configured at the tenancy root. The tag definitions are managed as separate OpenTofu resources and use a dedicated remote state key:

`landing-zone/20-governance/terraform.tfstate`

**Deployment status:** Successfully deployed. The namespace and all six tag definitions were created by the governance apply workflow.

- Apply workflow run: `48491217435`
- Result: 7 resources added, 0 changed, 0 destroyed.
- Namespace OCID: `ocid1.tagnamespace.oc1..aaaaaaaazffg6bqwvj2y2hlfqjffu5bi5fgy7doxntbkfwnbhewhiuaiaexa`

The current stack does **not** configure mandatory tag enforcement or defined-tag defaults on compartments. Existing freeform tags are not replaced.

### 2.2 Compute quota governance

A compartment-specific Compute quota baseline has been approved for the POC:

| Target compartment | Compartment path | Compute shape | Quota family/name | Quota value |
|---|---|---|---:|
| Legacy APP-DEV-CMP | `poc-cmp:ocipoc-app-dev-cmp` (target path) | `VM.Standard.E2.1.Micro` | `compute-core` / `standard-e2-micro-core-count` | 2 |
| Legacy APP-TEST-CMP | `poc-cmp:ocipoc-app-test-cmp` (target path) | `VM.Standard.E2.1.Micro` | `compute-core` / `standard-e2-micro-core-count` | 4 |

**Status:** Deployed successfully through the protected governance apply workflow.

These are legacy POC compartment targets, not the target scope for new onboarding. The `oci_limits_quota` resource is managed by OpenTofu in `stacks/20-governance`. It uses the OCI quota family `compute-core` and the supported shape quota name `standard-e2-micro-core-count`. The E2.1.Micro shape reports one OCPU, and each target compartment has a quota value of 4 for this shape-specific core quota.

The deployed quota policy was originally created with the old parent path. The governance configuration has been updated to use the target paths for the approved parent rename:
- `poc-cmp:ocipoc-app-dev-cmp`
- `poc-cmp:ocipoc-app-test-cmp`

Governance plan workflow run `48562094186` completed successfully, including validation and plan generation. The run did not apply the quota change. Apply the reviewed quota update after the parent compartment has been renamed, then verify the live policy statements.

**Important:** This is a shape-specific core-count quota, not a universal Compute OCPU limit. It constrains the selected E2.1.Micro quota dimension; it does not constrain other Compute shapes.

- Apply workflow run: `48512915717`
- Result: 1 resource added, 0 changed, 0 destroyed.
- Quota policy name: `poc-governance-compute-quotas`
- Quota OCID: `ocid1.quota.oc1..aaaaaaaascqtn2xddsl542uu6mliy5jewba2i5dkj6d5xxvhugp6bfyc7zzq`

See `docs/adr/0003-governance-quota-baseline.md` for the accepted decision, scope and deployment safeguards.

### 2.3 Policy as Code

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
    governance-apply-approved.yml

docs/
  GOVERNANCE-PIPELINE-GUIDE.md
  adr/
    0003-governance-quota-baseline.md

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

## 4. How the workflows operate

### 4.1 Validate and plan

Workflow: **OCI Governance - Validate and Plan**

File: `.github/workflows/governance-plan.yml`

The workflow has two jobs.

#### Job A — Validate Governance Configuration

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

#### Job B — Generate Governance Plan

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

A plan is a preview, not a deployment. This workflow does not run `tofu apply` and does not create or change OCI resources.

### 4.2 Reviewer-approved apply

Workflow: **OCI Governance - Apply Approved Plan**

File: `.github/workflows/governance-apply-approved.yml`

The apply workflow is started manually with the source plan workflow run ID. It:

1. Verifies that the source plan run completed successfully on `main` and came from the expected governance plan workflow.
2. Confirms that the plan source commit is still the current `main` commit.
3. Downloads the exact plan artifact from that run.
4. Displays the saved plan for review.
5. Waits for approval through the protected GitHub Environment `governance-apply`.
6. Revalidates the source run and commit after approval.
7. Initializes the governance remote state and applies the exact saved plan.

The protected environment has a required reviewer. A successful plan alone does not deploy changes; the separate apply workflow and environment approval are required.

### 4.3 Trigger behavior at a glance

| Trigger | Validation job | Plan job | Apply |
|---|---:|---:|---:|
| Pull request to main with matching paths | Yes | No | No |
| Push to main with matching paths | No | Yes | No |
| Manual plan workflow run on main | Yes | Yes | No |
| Manual approved-apply workflow run | Source plan is validated | Existing plan artifact is used | After reviewer approval |

For a change that needs validation before merge, use a pull request. After the approved change is merged, the push trigger generates the main-branch plan. The separate apply workflow is used only after reviewing the plan and obtaining environment approval.

## 5. How to use it for a demo

### Demonstration A — Run governance validation and plan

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

A successful workflow means validation and planning completed. It does not mean that any new resources were deployed.

### Demonstration B — Explain the policy tests

Open the three YAML fixtures under `policies/tests/`.

- `positive/valid-app-developer.yaml` is expected to pass because the role, group, permission and application compartment match the current allowlist and scope rules.
- `negative/cross-application-access.yaml` is expected to fail because an APP-DEV policy attempts to target the APP-TEST compartment.
- `negative/invalid-role-group.yaml` is expected to fail because the Developer role uses the Operator group.

The validator treats a negative fixture as a successful test when the policy is rejected for its declared expected rule. This demonstrates both acceptance and rejection behavior.

### Demonstration C — Review the OpenTofu plan

In the **Generate Governance Plan** job:

1. Open the **Generate Governance plan** step.
2. Review the proposed resource actions and summary.
3. Confirm the plan has the expected scope before proceeding to apply.
4. Open the job's Artifacts section and download `governance-plan-<run_id>` if you need the saved plan and readable plan output.

Do not approve or apply a plan solely because the workflow is green. Review the actual resource actions and target tenancy first.

### Demonstration D — Explain the deployed tagging baseline

Use the successful apply run as deployment evidence:

- Apply workflow: **OCI Governance - Apply Approved Plan**
- Run ID: `48491217435`
- Result: 7 added, 0 changed, 0 destroyed.
- Deployed namespace: `poc-governance`
- Deployed tag definitions: `Environment`, `Application`, `Owner`, `CostCenter`, `ManagedBy`, and `DataClassification`.

Run link:
https://github.com/mattloaded/oci-enterprise-landing-zone/actions/runs/48491217435

## 6. Validation and deployment evidence

The initial governance plan run completed successfully after correcting the OCI tag namespace name:

- Workflow: **OCI Governance - Validate and Plan**
- Run ID: `48489395292`
- Branch: `main`
- Result: successful
- Policy tests: 3 passed
- OpenTofu validation and plan: successful
- Plan summary: 7 to add, 0 to change, 0 to destroy
- Plan artifact: uploaded

The subsequent protected apply completed successfully:

- Workflow: **OCI Governance - Apply Approved Plan**
- Run ID: `48491217435`
- Result: successful
- Apply summary: 7 added, 0 changed, 0 destroyed

The tag apply confirms the defined-tag namespace and six tag definitions were deployed. The later quota apply (run `48512915717`) also successfully created the Compute quota policy. Mandatory tag enforcement, tag defaults and Cloud Guard have not been deployed.

## 7. Current implementation status

| Capability | Current status |
|---|---|
| Governance OpenTofu stack and dedicated remote state configuration | Implemented |
| Defined-tag namespace `poc-governance` and six tag definitions | Deployed and verified |
| Mandatory tag enforcement and compartment tag defaults | Not implemented |
| Legacy APP-DEV and APP-TEST E2.1.Micro shape-specific quota baseline | Deployed and verified (run `48512915717`); not the target environment quota design |
| Cloud Guard assessment | Pending |
| Security Zones impact assessment | Deferred / assessment only |
| YAML permission allowlist and scope rules | Initial POC rules implemented |
| Positive and negative policy fixtures | Implemented |
| Python policy validator in GitHub Actions | Implemented and successfully executed |
| OpenTofu validation and plan workflow | Implemented and successfully executed |
| Protected, reviewer-approved governance apply workflow | Implemented and successfully used |
| OPA/Conftest and Checkov integration | Planned |

## 8. Important boundaries and POC limitations

- The governance stack has its own state and must not take ownership of Core Landing Zone foundation IAM policies or the seven application IAM policies managed by `stacks/66-iam-policies`.
- The current validator supports a limited statement form: `Allow group <group> to <manage|use|read> <resource-type> in compartment <compartment>`.
- It is not a complete parser for OCI IAM policy grammar. Conditions, dynamic groups, nested statement constructs and other policy forms are outside its current coverage.
- The validator checks the configured pattern restrictions and the implemented application/network scope logic. Not every declarative `rule` entry in the YAML rule files is independently interpreted by the current Python implementation.
- The current test fixtures demonstrate three specific cases. They do not prove that every possible unsafe OCI policy statement will be detected.
- The shared application developer network permission currently uses `use virtual-network-family` in `NETWORK-CMP`. This is a documented POC simplification, not strict network isolation; production permissions should be narrowed.
- The deployed Compute quota uses quota family `compute-core` and quota name `standard-e2-micro-core-count`, with value 2 in legacy APP-DEV-CMP and 4 in legacy APP-TEST-CMP. It is specific to `VM.Standard.E2.1.Micro`; it is not a universal OCPU ceiling and does not constrain other shapes. The governance configuration now targets `poc-cmp:ocipoc-app-dev-cmp` and `poc-cmp:ocipoc-app-test-cmp`; the plan completed successfully in run `48562094186`, but the quota update remains unapplied pending the parent rename. This historical POC quota is not the quota baseline for the root-level DEV/NONPROD/PROD environments.
- Cloud Guard is disabled in the existing Core Landing Zone configuration. Assess impact and prerequisites before proposing enablement.
- Security Zones are not being deployed in this POC because restrictions may affect existing resources.
- SSO and MFA remain integration points with the existing corporate identity platform and are outside this POC implementation.
- The approved target compartment names are `poc-cmp`, `dev-cmp`, `nonprod-cmp` and `prod-cmp`, directly beneath the tenancy root. The four existing root-level compartments are approved for in-place renaming with their OCIDs preserved; no replacement or destruction is authorized. Legacy `ocipoc-app-dev-cmp` and `ocipoc-app-test-cmp` remain unchanged beneath the renamed `poc-cmp` parent and are excluded from new onboarding. Their retirement or migration requires a separate dependency inventory, plan and explicit approval.

## 9. Next steps

1. Assess Cloud Guard configuration, prerequisites, current tenancy state and impact before proposing any enablement.
2. Extend the validator with stronger schema checks, additional OCI IAM statement cases and broader positive/negative tests.
3. Populate the platform and application policy catalogs and connect catalog definitions to the validation process.
4. Add Checkov and/or OPA/Conftest after defining the checks they should enforce.
5. Assess defined-tag defaults and mandatory-tag strategy, including impact on target compartments.
6. Evaluate OCI Security Zones separately after an impact review.

## 10. Demo talk track

A concise way to explain the capability:

> The Governance Pipeline brings governance controls into the same Git-based operating model as the rest of the Landing Zone. We have deployed a standard defined-tag namespace and six governance tag keys. We validate application IAM policy rules using positive and negative tests, and use OpenTofu to generate reviewed plans for governance resources. Deployment is separate and protected by reviewer approval. The defined-tag baseline and shape-specific Compute quota policy are deployed through reviewer-approved workflows. Cloud Guard assessment is the next governance/security activity; no Cloud Guard enablement has been performed. A successful plan does not automatically change the tenancy.

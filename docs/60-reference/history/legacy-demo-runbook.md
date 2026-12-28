# OCI Enterprise Landing Zone POC — Demo Runbook

**Purpose:** A presenter-led guide to demonstrate the OCI Enterprise Landing Zone POC, its GitHub Actions pipelines, the request/plan/approval model, verified infrastructure, sample inputs, and remaining work.

**Repository:** `mattloaded/oci-enterprise-landing-zone`  
**Working copy:** `E:\workspace\oci-enterprise-landing-zone`  
**OCI region:** `ap-mumbai-1`  
**Demo posture:** Demonstrate existing deployments and safe validation/plan workflows. Do not perform unreviewed applies during the demo.

> **Presenter rule:** Distinguish implemented and verified capabilities from roadmap items. A successful workflow run does not mean every end-to-end onboarding stage is automated.

---

## 1. Suggested 30–40 minute demo flow

| Time | Demonstration | What to show |
|---:|---|---|
| 3 min | Architecture and repository | Independent stacks, modules, remote state boundaries, onboarding contract |
| 4 min | Onboarding validation | YAML request, JSON Schema, custom semantic checks, positive/negative tests |
| 5 min | Compartment and governance baseline | Four renamed environment compartments, defined tags, quota policy, clean governance plan |
| 5 min | Hub-and-spoke foundation | Hub and two spoke VCNs, DRG attachments, subnet CIDRs, route rules |
| 5 min | Platform IAM | User request inputs, plan artifact, approval-gated apply design |
| 5 min | Application IAM | Request creates a PR, manifest review, plan, approved apply |
| 4 min | IAM policy management | Separate policy stack, seven deployed policies, plan/apply separation |
| 3 min | Logging and security posture | Flow logs and Service Connectors; Cloud Guard intentionally disabled |
| 4 min | Roadmap and gaps | Hub reuse, application onboarding orchestration, route validation, Golden Image Factory |

If time is short, prioritize sections 2, 3, 4, 5, 6 and 10.

---

## 2. What is deployed today

### 2.1 Core Landing Zone and network

The active Core Landing Zone deployment is in `stacks/10-core` and uses the Oracle Core Landing Zone modules. The current POC has:

| Component | Verified value |
|---|---|
| Region | `ap-mumbai-1` |
| Hub VCN | `Network-Hub-VCN` |
| Hub VCN CIDR | `10.10.0.0/16` |
| NVA private IP | `10.10.1.156` |
| NVA public IP | `130.210.77.187` |
| App-Dev VCN | `10.20.0.0/16` |
| App-Test VCN | `10.30.0.0/16` |
| DRG | Shared by hub, App-Dev and App-Test |
| Hub / spoke attachment state | `ATTACHED` |
| VCN lifecycle state | `AVAILABLE` |

The three VCN CIDRs are distinct and non-overlapping. The two application VCNs currently advertise three `/20` subnet CIDRs each to the DRG:
- App-Dev: `10.20.0.0/20`, `10.20.16.0/20`, `10.20.32.0/20`
- App-Test: `10.30.0.0/20`, `10.30.16.0/20`, `10.30.32.0/20`

The DRG route tables currently show:
- Hub route table: dynamic routes for hub and both spokes, plus default and Oracle Services Network routes through the hub attachment.
- App-Dev route table: static `0.0.0.0/0` route to the hub attachment.
- App-Test route table: static `0.0.0.0/0` route to the hub attachment.
- The displayed routes had `is-conflict: false`.

**Important:** The current demo validation has not yet completed subnet route-table inspection, route-distribution statement inspection, NVA forwarding/SNAT health checks, connectivity tests, or flow-log delivery checks. Present the route design as configured and partially inspected, not as fully end-to-end connectivity proven.

### 2.2 Compartment hierarchy

The target environment hierarchy is four direct children of the tenancy root:

```text
Tenancy root
├── poc-cmp
├── dev-cmp
├── nonprod-cmp
└── prod-cmp
```

The four compartments were renamed in place; their OCIDs were preserved. The migration apply completed with **0 added, 4 changed, 0 destroyed** in workflow run `48566370808`.

Two legacy application compartments remain under `poc-cmp` and are intentionally not part of the new four-compartment contract:
- `ocipoc-app-dev-cmp`
- `ocipoc-app-test-cmp`

The existing Oracle Core Landing Zone compartments such as `ocipoc-top-cmp` and `ocipoc-network-cmp` are a separate hierarchy and remain under their existing ownership. The `ocipoc` Core LZ service label is unchanged.

### 2.3 Governance baseline

The `stacks/20-governance` stack manages:
- Tag namespace `poc-governance`
- Six defined tags: `Environment`, `Application`, `Owner`, `CostCenter`, `ManagedBy`, `DataClassification`
- Compute quota policy `poc-governance-compute-quotas`

The current POC quota statements target the two legacy application child compartments:
- `ocipoc-app-dev-cmp`: `standard-e2-micro-core-count` = 2
- `ocipoc-app-test-cmp`: `standard-e2-micro-core-count` = 4

The governance plan workflow run `48566842995` completed with **No changes** — deployed infrastructure matched configuration.

Cloud Guard is intentionally disabled for this cost-conscious POC. Do not enable it during the demo. Security Zones are not deployed.

### 2.4 Centralized logging

Centralized logging was applied successfully with **8 added, 1 changed, 0 destroyed**. The implementation includes seven subnet flow logs and Service Connector resources for network-flow and existing Audit events, targeting the Object Storage bucket:

`ocipoc-service-connector-bucket`

The remaining validation is to confirm actual log delivery, useful retention, and operational alerting. Do not claim delivery/alerting has been fully verified unless you check the OCI logs during the demo.

---

## 3. Repository tour

Use the repository tree to explain ownership and separation:

| Path | Purpose |
|---|---|
| `stacks/00-bootstrap` | Remote-state/bootstrap foundation |
| `stacks/10-core` | Oracle Core Landing Zone deployment; hub and initial application networks |
| `stacks/15-compartments` | Root-level environment compartment factory |
| `stacks/20-governance` | Defined tags and quota baseline |
| `stacks/30-network-hub` | Documentation placeholder; no independent deployable stack yet |
| `stacks/40-platform` | Placeholder; no deployable stack yet |
| `stacks/50-applications` | Placeholder; no deployable stack yet |
| `stacks/60-iam` | Platform IAM user and group membership stack |
| `stacks/65-app-iam` | Application IAM groups and memberships |
| `stacks/66-iam-policies` | Application and shared network IAM policies |
| `stacks/70-image-pipeline` | Placeholder; Golden Image Factory not implemented |
| `modules/` | Reusable infrastructure modules |
| `config/onboarding/` | Versioned onboarding request examples |
| `schemas/` | JSON Schema contract |
| `scripts/` | Custom validation and policy-as-code scripts |
| `tests/onboarding/` | Positive and negative onboarding tests |
| `policies/` | Governance policy-as-code inputs |
| `docs/adr/` | Architecture decision records |
| `docs/IMPLEMENTATION-TRACKER.md` | Phase status and outstanding work |

Explain that stacks own separate state keys. Do not merge independent stacks into one state or allow two stacks to manage the same OCI resource.

---

## 4. Pipeline catalogue

The current repository workflows include the following pipelines.

| Workflow file | Purpose | Trigger / inputs | Changes OCI? |
|---|---|---|---|
| `onboarding-validation.yml` | Validate request contract and tests | Push/PR on relevant files or manual dispatch | No |
| `platform-iam-self-service.yml` | Generate plan for a platform IAM user request | Manual: username, description, optional email, role | Plan only |
| `platform-iam-apply-approved.yml` | Apply exact platform IAM plan artifact | Manual: successful plan run ID; protected Environment | Yes, after approval |
| `app-iam-request.yml` | Add application membership request and open PR | Manual: username, application, role | No OCI change; creates branch/PR |
| `app-iam-plan.yml` | Validate PR changes or plan merged membership manifest | PR validation; push/manual plan on `main` | Plan only |
| `app-iam-apply-approved.yml` | Apply exact reviewed application IAM plan | Manual: successful plan run ID; protected Environment | Yes, after approval |
| `iam-policy-plan.yml` | Validate and plan the separate policy stack | PR validation; push/manual plan on `main` | Plan only |
| `iam-policy-apply-approved.yml` | Apply exact reviewed policy plan | Manual: successful plan run ID; protected Environment | Yes, after approval |
| `governance-plan.yml` | Run policy-as-code tests, validate and plan governance | PR/manual validation; push/manual plan on `main` | Plan only |
| `governance-apply-approved.yml` | Apply exact reviewed governance plan | Manual: successful plan run ID; protected Environment | Yes, after approval |
| `hello.yml` | Initial validation placeholder | Inspect workflow before demo | No meaningful provisioning |

The repository does **not** yet have a complete parent workflow that coordinates compartment creation, hub registration/reuse, application spoke deployment, IAM, governance and post-deployment verification end to end.

### 4.1 Common plan/apply control pattern

The plan/apply workflows are deliberately separate:
1. A plan workflow checks out the repository and initializes the appropriate stack.
2. OCI credentials and remote-state access are configured from GitHub Actions secrets.
3. OpenTofu validates the configuration and creates a saved plan.
4. The saved binary plan, readable plan report and provider lock file are uploaded as a short-retention artifact (currently one day).
5. The apply workflow accepts the plan workflow run ID.
6. It validates the source workflow/run and downloads the exact artifact.
7. It displays/verifies the saved plan.
8. A protected GitHub Environment gates the apply job for reviewer approval.
9. The apply job applies the saved plan rather than generating a new plan.

For the Application IAM, IAM Policy and Governance apply workflows, the code also checks that the plan source commit still matches `main` before applying. The Platform IAM apply workflow validates the source run and checks out its source commit, but its current implementation does not include the same explicit stale-`main` recheck; treat that as a hardening item.

A saved plan artifact is short-lived. Generate a fresh plan if the artifact expires, the source branch advances, or the apply workflow rejects the run.

---

## 5. Demo: onboarding request validation

### 5.1 Show the source request

Open:

`config/onboarding/poc-landing-zone.yaml`

The current sample expresses:
- API version `landingzone.oci/v1alpha1`
- Request `poc-landing-zone`, ID `POC-001`
- Region `ap-mumbai-1`
- Four target environment compartments
- Hub mode `reuse`
- Existing hub reference `Network-Hub-VCN` in `ocipoc-network-cmp`
- App-Dev VCN `10.20.0.0/16` and three subnet tiers
- App-Test VCN `10.30.0.0/16` and three subnet tiers
- Identity profile `application-standard`
- Governance profile `poc-baseline`
- Cloud Guard disabled

The request is a **validated contract**, not yet a fully wired orchestration input. In particular, the `hub.mode: reuse` value is not yet connected to a reusable-hub deployment path in `stacks/10-core`.

### 5.2 Show the schema and semantic validator

Open:
- `schemas/landing-zone-request.schema.json`
- `scripts/validate_landing_zone_request.py`
- `tests/onboarding/`

The validator checks more than YAML syntax:
- JSON Schema structure and required fields
- Exact four-root-compartment target hierarchy
- No nested children in the current target hierarchy
- Application-to-environment compartment mapping
- CIDR syntax, subnet containment and subnet overlap
- VCN CIDR overlap between applications
- Quota references only to approved target compartments and approved quota names

### 5.3 Run locally (Windows CMD)

From repository root:

```cmd
python scripts\validate_landing_zone_request.py
```

Expected success shape:

```text
Landing Zone request validation: PASSED
Request: poc-landing-zone
Region: ap-mumbai-1
Hub mode: reuse
Applications: 2
Compartment hierarchy and governance references: valid
```

Run the tests:

```cmd
python -m unittest discover -s tests\onboarding -p "test_*.py" -v
```

The latest locally reported suite passed with **14 tests (14/14)**. The standalone request validator also passed. The workflow installs Python 3.12, PyYAML and jsonschema, runs the default request validator, then runs the onboarding unit tests.

### 5.4 Trigger the GitHub Actions workflow

1. Open GitHub → Actions.
2. Select **OCI Landing Zone - Onboarding Validation**.
3. Select **Run workflow** on `main`.
4. Start the run.
5. Show the `Validate default onboarding request` and `Run onboarding positive and negative tests` steps.

This workflow requires no OCI credentials and makes no OCI changes.

**Safe demo variation:** Make a temporary invalid copy of the request locally and run the validator with `--request` pointing to that copy. Examples:
- Change App-Test CIDR to overlap App-Dev.
- Put App-Dev in `nonprod-cmp` while leaving environment `Dev`.
- Add an unapproved root compartment name.
- Put a subnet outside its VCN.

Do not commit a deliberately invalid request to `main`. Restore the sample after the demonstration.

### 5.5 Current compartment contract and validation coverage

The onboarding contract has now been aligned to the corrected environment hierarchy:

```text
Tenancy root
├── poc-cmp
│   └── application-specific POC child compartments (when requested)
├── dev-cmp
│   └── <application>-dev-cmp
├── nonprod-cmp
│   └── <application>-test-cmp
└── prod-cmp
    └── <application>-prod-cmp
```

The fixed roots are exactly `poc-cmp`, `dev-cmp`, `nonprod-cmp` and `prod-cmp`.
Application compartments are direct children of the corresponding environment root;
a second child level is not allowed. Each application/environment maps to the
correct root and suffix (POC → `poc`, Dev → `dev`, NonProd → `test`, Prod →
`prod`). Each application must have its own child compartment.

The validator additionally checks duplicate application names, shared or unused
application compartments, VCN CIDR overlap, subnet containment and subnet overlap,
and quota references against the declared hierarchy and the POC allow-list.

The current sample remains a validation fixture, not an onboarding submission:
- Request: `poc-landing-zone`, request ID `POC-001`, owner `platform-team`.
- Region: `ap-mumbai-1`; service label: `ocipoc`.
- Four fixed root compartments; App-Dev child under `dev-cmp`; App-Test child under `nonprod-cmp`.
- Hub mode: `reuse`, referencing `Network-Hub-VCN` in `ocipoc-network-cmp`.
- App-Dev VCN: `10.20.0.0/16`; App-Test VCN: `10.30.0.0/16`.
- Identity profile: `application-standard`; governance profile: `poc-baseline`; Cloud Guard disabled.

Legacy compartments `ocipoc-app-dev-cmp` and `ocipoc-app-test-cmp` remain untouched.
The Core LZ service label `ocipoc` and existing shared network compartment are not
renamed by this contract work.

### 5.6 Self-service onboarding — next implementation module

The agreed direction is:

```text
GitHub Issue Form
      ↓
Generate request-specific YAML
      ↓
Open pull request
      ↓
JSON Schema + semantic validation
      ↓
Platform review and approval
      ↓
Stack-specific OpenTofu plans
      ↓
Protected, approved applies
      ↓
Post-deployment verification and audit
```

Initial design constraints:
- One application per onboarding issue.
- Keep direct YAML submission available for platform engineers.
- Store generated requests separately from the stable POC validation sample.
- Issue submission must never provision OCI resources.
- Production must require an explicit platform approval control.
- The current recommendation is to expose all four environments but require a
  separate approval gate for Prod. This policy decision is still awaiting confirmation.
- GitHub Issue Forms do not themselves enforce author membership. Any restriction
  to platform-team members must be enforced by automation, not by the form UI.

Not implemented yet: the Issue Form, request generator, request-specific PR
automation, production approval guard and end-to-end provisioning orchestrator.

---

## 6. Demo: Platform IAM Self-Service

### 6.1 What it does

`stacks/60-iam` creates a requested OCI IAM user and adds that user to one approved, existing Core LZ platform group. Supported roles:
- `network_administrator`
- `security_administrator`
- `auditor`
- `cost_administrator`
- `database_administrator`

This workflow is named **Plan Only**. The apply is a separate workflow protected by the `platform-iam-apply` GitHub Environment.

This is OCI IAM user/group management; it does not create corporate identity-domain SSO, MFA or federation configuration.

### 6.2 Safe plan-only demo

Use a unique demo username and clearly state that this is a plan demonstration. Before any apply, confirm the user does not already exist and that the selected role is appropriate.

1. GitHub → Actions → **OCI IAM Self-Service - Plan Only**.
2. Choose `main`.
3. Example inputs:
   - Username: `demo-platform-review`
   - Description: `Temporary POC demonstration plan; do not apply`
   - Email: use a controlled demo mailbox or leave blank
   - Role: `auditor`
4. Run the workflow.
5. Show configuration formatting, OCI authentication, remote-state initialization, validation and plan output.
6. Show the uploaded artifact named `iam-plan-<run-id>`.

Do **not** run the apply workflow during a short demo unless the audience has explicitly approved creating a real OCI IAM user and the protected environment is configured.

### 6.3 Approved apply procedure (reference only)

1. Confirm the requested user, role and target group.
2. Review the plan report and artifact.
3. Confirm the plan run succeeded on `main`.
4. Open **OCI IAM - Apply Approved Plan**.
5. Supply the successful plan run ID.
6. Review the downloaded plan.
7. Obtain the required approval in Environment `platform-iam-apply`.
8. Verify the resulting user and group membership in OCI and run a fresh plan.

The Platform IAM apply workflow should be hardened to perform the same explicit stale-main SHA check used by the other approved apply workflows.

---

## 7. Demo: Application IAM Self-Service

### 7.1 What it does

The Application IAM flow separates request, validation/plan and apply:
- Request workflow updates the version-controlled membership manifest and opens a pull request.
- PR workflow validates the manifest and OpenTofu configuration.
- After merge to `main`, the plan workflow generates a plan against the dedicated `stacks/65-app-iam` state.
- The approved apply workflow applies the exact plan artifact after protected-environment approval.

Allowed application values:
- `app_dev`
- `app_test`

Allowed roles:
- `developer`
- `operator`
- `read_only`

The current implementation is tied to the original APP-DEV and APP-TEST model and legacy application compartments. It is not yet aligned to the new root-level `dev-cmp` and `nonprod-cmp` onboarding model.

### 7.2 Current membership manifest

Open:

`stacks/65-app-iam/memberships.auto.tfvars.json`

Current entries include:
- `test-user` → `app_dev` → `developer`
- `test-user` → `app_test` → `developer`
- `mahesh` → `app_test` → `developer`

The request workflow prevents a second role for the same username/application pair and instructs reviewers to handle role changes through a separately reviewed request.

### 7.3 Safe request demo

Use a test identity and application combination that is not already present in the manifest. Confirm the OCI username exists before any merge/apply.

1. GitHub → Actions → **OCI Application IAM - Access Request**.
2. Run on `main`.
3. Example inputs (replace with a real existing test username if you intend to merge):
   - Username: `demo-existing-user`
   - Application: `app_dev`
   - Role: `read_only`
4. Show the created branch `app-iam/<run-id>-<attempt>`.
5. Open the generated PR and review the manifest diff.
6. Show the PR review checklist and explain that no OCI changes occur in the request workflow.

For a presentation-only request using a placeholder username, **do not merge the PR**. Close the demo PR after showing it. If you want to demonstrate the complete plan/apply path, use an existing OCI user that is not already assigned to the selected application and follow the normal approval process.

### 7.4 Plan and apply path

- PR: `app-iam-plan.yml` runs JSON validation, provider lock generation, `tofu fmt -check`, backend-free init and `tofu validate`.
- Merge/push to `main` or manual dispatch on `main`: generates the remote-state plan and uploads `app-iam-plan-<run-id>`.
- Apply: run `app-iam-apply-approved.yml` with `plan_run_id`; it checks the source run, checks `main` freshness, downloads the exact plan and requires Environment `app-iam-apply` approval.

The request workflow does not create OCI resources. The plan is also non-mutating. Only the protected apply workflow changes OCI IAM membership.

---

## 8. Demo: OCI IAM Policy Management

### 8.1 What it does

`stacks/66-iam-policies` manages seven policies in a separate state:
- APP-DEV developer, operator and read-only policies
- APP-TEST developer, operator and read-only policies
- One shared application network-use policy

The stack uses explicit compartment OCIDs supplied by the workflow. The existing policy scope is legacy APP-DEV/APP-TEST; do not present it as the final policy model for the new four-compartment hierarchy.

### 8.2 Safe demo

1. GitHub → Actions → **OCI IAM Policies - Validate and Plan**.
2. Select `main` and run manually.
3. Show OpenTofu formatting, remote-state init, validation and plan.
4. Show the `iam-policies-plan-<run-id>` artifact and readable plan report.
5. If the plan says no changes, explain that this is a useful drift check; do not force an apply.

The approved apply workflow is `iam-policy-apply-approved.yml`, requires the plan run ID, validates that the plan is successful and current against `main`, downloads the exact artifact, and waits for the `iam-policy-apply` environment approval.

### 8.3 Security caveat to disclose

The current shared network policy grants both application developer groups `use virtual-network-family` in `NETWORK-CMP`. This is broader than narrowly scoped network-use permissions and does not provide strict network isolation. It does not grant network administration. Custom statement validation, wildcard detection and least-privilege enforcement remain pending.

---

## 9. Demo: Governance pipeline

### 9.1 What it does

`governance-plan.yml` runs:
- `scripts/validate_policies.py` (policy-as-code checks)
- OpenTofu provider lock generation
- `tofu fmt -check`
- backend-free init and `tofu validate` for validation events
- remote-state initialization and a real plan for `main` push/manual plan events

It uploads `governance-plan-<run-id>` with the saved plan, readable report and lock file.

### 9.2 Safe demo

1. GitHub → Actions → **OCI Governance - Validate and Plan**.
2. Run manually on `main`.
3. Show policy-as-code tests, formatting, validation and plan.
4. If the plan reports `No changes`, explain that the deployed governance baseline matches code.
5. The known clean verification run is `48566842995`.

Do not run a governance apply for a no-change plan. If a future reviewed change is approved, use `governance-apply-approved.yml`, pass the successful plan run ID and obtain approval in Environment `governance-apply`.

### 9.3 POC governance scope

- Six defined tags under `poc-governance`.
- Shape-specific quotas remain on legacy nested APP-DEV and APP-TEST compartments.
- Cloud Guard stays disabled to avoid POC cost.
- Security Zones are not enabled as part of this baseline.

---

## 10. GitHub Actions secrets and environments

### 10.1 Secrets referenced by OCI-backed workflows

Configure these as repository or appropriate environment secrets. Never display their values in the demo, paste them into logs, or commit them:

| Secret | Purpose |
|---|---|
| `OCI_TENANCY_OCID` | OCI tenancy identifier |
| `OCI_USER_OCID` | OCI API signing user |
| `OCI_FINGERPRINT` | API signing key fingerprint |
| `OCI_API_PRIVATE_KEY` | Private key contents for OCI API signing |
| `OCI_OBJECT_STORAGE_ACCESS_KEY` | Object Storage S3-compatible access key for remote state |
| `OCI_OBJECT_STORAGE_SECRET_KEY` | Object Storage S3-compatible secret key for remote state |

Region is currently set to `ap-mumbai-1` in workflow definitions. `TF_VAR_tenancy_ocid` is sourced from `OCI_TENANCY_OCID`.

### 10.2 Protected GitHub Environments

Verify that the following environments exist and have the intended required reviewers before demonstrating approval:
- `platform-iam-apply`
- `app-iam-apply`
- `iam-policy-apply`
- `governance-apply`

A workflow referencing an environment does not by itself prove that required reviewers are configured. Check repository Settings → Environments in advance.

---

## 11. Known successful evidence to show

| Evidence | Result |
|---|---|
| Environment compartment rename apply — run `48566370808` | 0 added, 4 changed, 0 destroyed; OCIDs preserved |
| Governance plan — run `48566842995` | No changes; deployed configuration matches code |
| Governance tag/quota baseline | Applied and subsequently verified by clean plan |
| Centralized logging deployment | 8 added, 1 changed, 0 destroyed |
| Onboarding validator local test | Passed; 5 unit tests, 0 failures |
| Core VCN inventory | Hub, App-Dev and App-Test all `AVAILABLE`; distinct CIDRs |
| DRG attachment inventory | Hub, App-Dev and App-Test all `ATTACHED` to the same DRG |
| DRG route inspection | Hub dynamic spoke routes and spoke static default routes to hub observed; no route conflicts in shown output |

Do not invent or quote a workflow run ID for onboarding validation unless you can see it in GitHub Actions. Open the run history live if you want to show the latest status.

---

## 12. Outstanding work — be transparent

### 12.1 Network validation still in progress

- Inspect hub VCN route table and default route table.
- Inspect route distribution statements (OCI CLI option is `--route-distribution-id`).
- Inspect all spoke subnet route tables and confirm subnet CIDRs.
- Validate NVA instance lifecycle, interfaces, IP forwarding and SNAT configuration.
- Test permitted spoke-to-hub and spoke-to-internet connectivity.
- Test east-west isolation and NSG/security-list behavior.
- Confirm flow logs are arriving in Object Storage and define retention/alerting.

### 12.2 Landing Zone automation

- Implement a compartment-factory pipeline from the approved request contract.
- Implement a dedicated hub pipeline for provisioning or controlled registration/reuse of the shared hub.
- Wire `hub.mode: reuse` into the implementation; current `10-core` path is creation-oriented and the sample request's reuse mode is not wired into it.
- Parameterize spoke onboarding from request YAML: compartment, VCN CIDR, subnet tiers, DRG attachment and route configuration.
- Add parent orchestration that invokes separately state-managed child stacks.
- Add preflight checks for region subscription, compartment parentage, permissions, CIDR uniqueness and required inputs.
- Add post-deployment verification, deployment summary, safe retries and partial-failure recovery.
- Review moving existing application resources into the new environment compartments only after dependency and state review.

### 12.3 IAM and governance hardening

- Align Application IAM to the new environment hierarchy; current app IAM and policies are legacy APP-DEV/APP-TEST specific.
- Add existing-user onboarding and lifecycle operations to Platform IAM.
- Add custom IAM policy statement validation and detect wildcard, excessive and cross-scope grants.
- Narrow the shared network-use policy.
- Add request metadata, identity validation and stronger security checks.
- Add the explicit stale-main commit check to Platform IAM approved apply.

### 12.4 Operations and security

- Validate centralized log delivery, retention and alerting.
- Complete monitoring/alerting architecture and support procedures.
- Define short-lived OCI CI authentication; current workflows use an API signing key secret.
- Complete CI/CD hardening, security scanning (including Checkov), state backup/recovery and operational documentation.
- Keep Cloud Guard disabled for this cost-conscious POC unless a separate decision authorizes enablement.

### 12.5 Golden Image Factory

Not started. Remaining design/build work includes:
- Approved image catalogue and hardening baseline
- Image build pipeline
- Vulnerability scanning and compliance checks
- Image approval and publication
- Approved image OCID distribution
- Workload restrictions to approved images
- Patching and retirement lifecycle

---

## 13. Demo safety checklist

Before the meeting:
- [ ] Open the repository and Actions tab.
- [ ] Confirm the default branch is `main`.
- [ ] Confirm the four protected Environments and reviewers.
- [ ] Confirm the latest workflow run pages and artifacts are available.
- [ ] Open the onboarding YAML, schema, validator and test folder.
- [ ] Open the implementation tracker and architecture inventory.
- [ ] Have the verified OCI VCN/DRG inventory available.
- [ ] Ensure no credentials, private keys or state files are visible.

During the meeting:
- [ ] Run onboarding validation only if time allows.
- [ ] Use plan-only workflows for live examples.
- [ ] Do not apply a placeholder Platform IAM user.
- [ ] Do not merge a placeholder Application IAM request.
- [ ] Do not apply a no-change governance or policy plan.
- [ ] Do not enable Cloud Guard or Security Zones.
- [ ] Do not make network changes while presenting.
- [ ] Explain which capabilities are implemented versus pending.

After the meeting:
- [ ] Close any placeholder/demo PR without merging.
- [ ] Remove temporary branches if no longer needed.
- [ ] Review any generated artifacts and allow short retention to expire.
- [ ] Record demo feedback and prioritize roadmap items.

---

## 14. Suggested closing statement

> This POC demonstrates a modular OCI Landing Zone foundation with separate infrastructure state boundaries, a shared hub-and-spoke network, governance tags and quotas, centralized logging, and independently controlled Platform IAM, Application IAM and IAM Policy pipelines. GitHub Actions separates request, validation, plan review and protected apply. The next phase is to complete network behavior validation and connect the validated onboarding contract to reusable compartment, hub and application-spoke pipelines, followed by end-to-end verification and production hardening.

---

## 15. Quick command reference (Windows)

Run from repository root unless noted.

```cmd
python scripts\validate_landing_zone_request.py
python -m unittest discover -s tests\onboarding -p "test_*.py" -v
tofu -chdir=stacks/10-core output -json hub_lz
tofu -chdir=stacks/10-core output -json application_lz
tofu -chdir=stacks/20-governance fmt -check
tofu -chdir=stacks/20-governance validate
```

Read-only OCI inventory examples:

```cmd
oci network vcn list --compartment-id <NETWORK_COMPARTMENT_OCID> --all
oci network drg-attachment get --drg-attachment-id <DRG_ATTACHMENT_OCID>
oci network drg-route-table get --drg-route-table-id <DRG_ROUTE_TABLE_OCID>
oci network drg-route-rule list --drg-route-table-id <DRG_ROUTE_TABLE_OCID> --all
oci network drg-route-distribution-statement list --route-distribution-id <ROUTE_DISTRIBUTION_OCID> --all
oci network route-table get --rt-id <VCN_ROUTE_TABLE_OCID>
```

The route-distribution command uses `--route-distribution-id` (not `--drg-route-distribution-id`). Use exact OCIDs from the current OpenTofu outputs or OCI query results; do not copy placeholder values into commands.

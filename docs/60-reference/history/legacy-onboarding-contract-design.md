# OCI Landing Zone Onboarding — Contract and Self-Service Design

**Status date:** 2026-12-11  
**Repository:** `mattloaded/oci-enterprise-landing-zone`  
**Working copy:** `E:\\workspace\\oci-enterprise-landing-zone`  
**Region:** `ap-mumbai-1`

## 1. Purpose and status

This document records the current onboarding contract, its validation guarantees,
the architecture decisions already agreed, and the exact next implementation
boundary. It is a design and implementation reference; it does not describe a
completed OCI provisioning workflow.

**Completed:** versioned YAML request, JSON Schema, semantic validator, positive
and negative fixtures, 14 unit tests, and GitHub Actions validation.

**Not completed:** GitHub Issue Form, request generator, generated-request PR
automation, production-specific approval guard, compartment factory invocation,
hub reuse/provisioning integration, spoke orchestration, and end-to-end deployment.

## 2. Contract identity and sample request

- API version: `landingzone.oci/v1alpha1`
- Kind: `LandingZoneRequest`
- Sample: `config/onboarding/poc-landing-zone.yaml`
- Sample request name: `poc-landing-zone`
- Request ID: `POC-001`
- Owner: `platform-team`
- Region: `ap-mumbai-1`
- Existing Core LZ service label: `ocipoc`

The service label is intentionally retained. The naming correction applies to
the new environment root compartments; it does not rename existing Core LZ
resources or the legacy application compartments.

## 3. Compartment hierarchy

The four fixed compartments are direct children of the tenancy root:

```text
Tenancy root
├── poc-cmp
├── dev-cmp
├── nonprod-cmp
└── prod-cmp
```

Application-specific compartments are direct children of the matching
environment root. There is exactly one application-compartment level; application
compartments cannot contain more compartments.

| Requested environment | Required parent | Application child suffix | Example |
|---|---|---|---|
| POC | `poc-cmp` | `-poc-cmp` | `payments-poc-cmp` |
| Dev | `dev-cmp` | `-dev-cmp` | `payments-dev-cmp` |
| NonProd | `nonprod-cmp` | `-test-cmp` | `payments-test-cmp` |
| Prod | `prod-cmp` | `-prod-cmp` | `payments-prod-cmp` |

The current sample contains:
- `app-dev-cmp` beneath `dev-cmp`, assigned to App-Dev.
- `app-test-cmp` beneath `nonprod-cmp`, assigned to App-Test.
- No application child under POC or Prod in the sample.

The legacy compartments `ocipoc-app-dev-cmp` and `ocipoc-app-test-cmp`
remain unchanged. Do not rename, move or delete them as part of this contract
work. Existing OCI Core Landing Zone shared compartments and their ownership
remain separate.

## 4. Request structure

The YAML contract has these top-level fields:

- `apiVersion`, `kind`
- `metadata.name`, `metadata.request_id`, `metadata.owner`, optional description
- `spec.tenancy.region`, `spec.tenancy.service_label`
- `spec.compartments.hierarchy`
- `spec.networking.hub` with explicit `create` or `reuse` mode
- `spec.networking.applications` with application, environment, compartment,
  VCN CIDR and required web/app/db subnet CIDRs
- `spec.identity.profile`
- `spec.governance.profile`, `compute_quotas` and `cloud_guard.enabled`

The JSON Schema uses draft 2020-12 and rejects unexpected properties. The
Python validator adds semantic rules that are not fully expressed in JSON Schema.

## 5. Validation guarantees

The validator currently checks:

1. JSON Schema structure, required properties, enums, patterns and conditional
   hub create/reuse fields.
2. Exactly the four fixed root compartments.
3. No nested compartments below an application child.
4. No duplicate compartment names.
5. Correct environment-to-root mapping and matching child suffix.
6. Application references must point to child compartments, not environment roots.
7. Each application child is assigned to only one application and no declared
   child is left unused.
8. Application names are unique (case-insensitive comparison).
9. CIDR syntax, subnet containment within the VCN, and subnet overlap.
10. VCN overlap between applications.
11. Governance quota references must point to declared compartments and use the
    POC-approved quota name `standard-e2-micro-core-count`; values must be positive.

Local verification on 2026-12-11:

```text
python scripts\\validate_landing_zone_request.py
Landing Zone request validation: PASSED
Request: poc-landing-zone
Region: ap-mumbai-1
Hub mode: reuse
Applications: 2
Compartment hierarchy and governance references: valid

python -m unittest discover -s tests\\onboarding -p "test_*.py" -v
Ran 14 tests
OK
```

The GitHub Actions workflow is
`.github/workflows/onboarding-validation.yml`. It runs on relevant pull
requests, pushes to `main`, and manual dispatch. It installs Python 3.12,
PyYAML and jsonschema, validates the default sample, and runs the unit tests.
It is a validation-only workflow: no OCI credentials, plans or applies.

## 6. Self-service onboarding decision

The agreed direction is:

```text
GitHub Issue Form
      ↓
Request generator
      ↓
Request-specific YAML in the repository
      ↓
Pull request
      ↓
Schema and semantic validation
      ↓
Platform review and approval
      ↓
OpenTofu plans for independently state-managed stacks
      ↓
Protected, approved applies
      ↓
Post-deployment verification and audit record
```

Design constraints:
- One application per onboarding issue initially.
- Direct YAML submission remains available to platform engineers.
- Generated requests must not overwrite the stable POC sample.
- The issue is a request intake record, not an instruction to provision OCI.
- No OCI apply may happen directly from issue creation or form submission.
- Plans and applies remain separate and stack state boundaries remain independent.
- Production requests require a separate platform approval control.

### Open decision: environment availability

The current recommendation is to offer all four environments (POC, Dev,
NonProd and Prod) in the form while requiring an additional platform approval
gate for Prod. This has not yet been confirmed. GitHub Issue Forms cannot enforce
team membership by themselves; if Prod requests are to be restricted to
platform-team members, automation must check the issue author/team membership
and fail closed.

## 7. Proposed form fields

One application per issue.

| Form field | Purpose | Contract mapping |
|---|---|---|
| Application slug | Stable lowercase identifier, e.g. `payments` | Used to derive application and compartment names |
| Business description | Explain workload purpose | `metadata.description` |
| Owner/team | Accountable application team | `metadata.owner` |
| Technical contact | Operational contact | Keep in issue/PR metadata unless the contract is deliberately extended; do not add an unsupported YAML property |
| Environment | POC, Dev, NonProd or Prod | `networking.applications[0].environment` and derived parent |
| VCN CIDR | Requested non-overlapping VCN | `networking.applications[0].vcn_cidr` |
| Web subnet CIDR | Web tier | `subnets.web` |
| App subnet CIDR | Application tier | `subnets.app` |
| DB subnet CIDR | Database tier | `subnets.db` |
| CIDR/ownership acknowledgement | Requester confirms review | Issue/PR audit metadata; not a new contract field |

The generator supplies controlled platform defaults such as API version, request
ID, region, service label, fixed root hierarchy, hub reference, identity profile
and governance profile. Requesters must not be able to override tenancy-wide
platform settings through the form.

The current contract requires the hierarchy to include all four fixed roots,
and every declared application child must be assigned to an application. The
generator therefore must emit the selected application child under the correct
root and ensure the generated application record points to that exact child.

## 8. Proposed repository placement

- Form: `.github/ISSUE_TEMPLATE/application-onboarding.yml`
- Generated requests: `config/onboarding/requests/<request-id>.yaml`
- Generator: a dedicated script under `scripts/`
- Workflow: a dedicated issue-to-PR workflow under `.github/workflows/`

These paths are proposed; none of these artifacts exists yet.

## 9. Next implementation sequence

1. Confirm whether all four environments are exposed or whether Prod is
   restricted to platform-team members. Keep the separate Prod approval
   requirement either way.
2. Implement and validate the GitHub Issue Form.
3. Implement deterministic request ID/name/compartment derivation.
4. Generate request-specific YAML using controlled platform defaults.
5. Open a PR from the issue workflow; include issue reference and audit metadata.
6. Run existing schema and semantic validation on that PR.
7. Add a production-specific approval/membership guard that fails closed.
8. Test valid and invalid requests, including duplicate names, invalid CIDRs,
   environment mismatch, unauthorized Prod request and unexpected fields.
9. Only after intake is stable, design compartment-factory integration and the
   parent orchestration across independently state-managed stacks.

## 10. Related references

- `README.md`
- `docs/IMPLEMENTATION-TRACKER.md`
- `docs/demo/oci-landing-zone-poc-demo-runbook.md`
- `config/onboarding/poc-landing-zone.yaml`
- `schemas/landing-zone-request.schema.json`
- `scripts/validate_landing_zone_request.py`
- `tests/onboarding/`
- `.github/workflows/onboarding-validation.yml`


## 11. Implemented intake status — 2026-12-17

The first self-service intake milestone is implemented and merged.

- GitHub Issue Form: implemented for one application onboarding request per issue.
- Generator: converts the issue form response into a request-specific YAML manifest using controlled platform defaults.
- Pull request automation: creates a request branch and PR containing the generated manifest.
- Validation: the PR workflow validates generated request manifests and runs onboarding unit tests.
- Merge evidence: PR #7, source issue #6, merged into `main` with merge commit `d5a9d5df5967fbec90c3150feb92f57100ad9071`.
- CI evidence: run `50079898308` completed successfully; the generated request passed validation and 35 tests passed.

The issue-to-PR workflow is an intake and configuration-generation workflow only. It does not call OCI APIs, initialize OpenTofu for deployment, create a plan or provision resources. A merged manifest is an approved configuration candidate for the next platform-controlled stage; it is not by itself authorization to apply infrastructure.

## 12. Provisioning stage — approved direction, not yet implemented

The next stage will introduce an explicit plan/review/apply lifecycle:

1. A platform-controlled action selects a merged request manifest.
2. The request is revalidated before planning.
3. The compartment factory generates a saved OpenTofu plan using the existing environment root compartment.
4. The plan, source commit and request identifier are retained as review evidence.
5. A separate apply workflow requires approval through a protected GitHub Environment.
6. The apply workflow verifies and applies the exact saved plan; it must not silently regenerate a different plan.
7. Outputs and verification results are recorded for downstream networking, IAM and governance stages.

The first implementation scope is the application compartment factory only. Application networking, IAM and governance remain separate stacks with independent state and resource ownership. The application child compartment must be placed beneath the environment root selected by the request; the four root compartments are existing tenancy resources and are not to be recreated by onboarding.

No provisioning workflow has been implemented as of this checkpoint. The current intake flow must remain non-provisioning.


## 13. Implementation checkpoint — 2026-12-18: application compartment planning

The first provisioning slice is implemented and verified through GitHub Actions. The separate stacks/16-application-compartments stack creates application child compartments beneath existing environment roots; it does not create or modify the four environment roots.

The plan workflow is .github/workflows/application-compartment-plan.yml. It resolves a merged request manifest, validates it, obtains trusted root compartment IDs from Stack 15 remote state, generates Stack 16 inputs, initializes a request-specific backend and verifies immutable request identity before producing a saved plan. State keys follow landing-zone/16-application-compartments/<request-id-lowercase>/terraform.tfstate.

Successful verification on 2026-12-18:

- Run 50248538359; job 154978021873; main commit b474c911ea8945986af8fca265c77328495950aa.
- Request GH-6 resolved to application onboarding-smoke-test-2 and child compartment onboarding-smoke-test-2-dev-cmp beneath dev-cmp.
- Plan result: 1 to add, 0 to change, 0 to destroy.
- Artifact application-compartment-plan-50248538359 (ID 17203869061) contains the saved binary plan, readable plan, metadata and .terraform.lock.hcl; it expires 2026-12-19 07:30:51 UTC.
- The CI dependency failure was fixed by installing pinned PyYAML 6.0.2 and jsonschema 4.23.0.

This run generated and uploaded a plan only. It did not apply the plan and did not create an OCI compartment. A successful plan is not proof of resource deployment.

### Remaining implementation sequence

1. Implement the separate approval-gated application compartment apply workflow.
2. Configure and verify the protected GitHub Environment and required reviewers.
3. Verify exact artifact/run/source SHA/request identity, freshness and availability; apply only the reviewed saved plan.
4. Review and explicitly approve a controlled apply test.
5. After compartment outputs and ownership are verified, proceed to application networking as a separate stack.

The earlier 2026-12-17 intake checkpoint remains valid; this section supersedes its statement that the compartment factory and plan workflow had not yet been implemented.

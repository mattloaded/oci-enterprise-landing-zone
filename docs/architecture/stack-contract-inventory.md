# OCI Landing Zone Stack Contract Inventory

**Status:** Phase 11 architecture baseline  
**Region:** `ap-mumbai-1`  
**Backend:** OCI Object Storage using its S3-compatible endpoint

## 1. Purpose and boundary

This document records the stack responsibilities, inputs, outputs, state keys, dependencies, and onboarding readiness. ADR 0005 authorizes an in-place rename of the four root-level environment compartments with OCIDs preserved, subject to the reviewed plan and explicit apply approval. This inventory does not authorize replacement, destruction, or recreation.

The parent onboarding workflow must coordinate the existing stacks without combining their states.

## 2. Existing state boundaries

| Stack | Remote state key |
|---|---|
| `10-core` | `landing-zone/10-core/terraform.tfstate` |
| `15-compartments` | `landing-zone/15-compartments/terraform.tfstate` |
| `20-governance` | `landing-zone/20-governance/terraform.tfstate` |
| `60-iam` | `landing-zone/60-iam/terraform.tfstate` |
| `65-app-iam` | `landing-zone/65-app-iam/terraform.tfstate` |
| `66-iam-policies` | `landing-zone/66-iam-policies/terraform.tfstate` |

All listed remote states use the `ocipoc-terraform-state` bucket. The `00-bootstrap` stack creates that bucket and has no separate remote backend declaration in the reviewed files.

**Non-negotiable:** Preserve each stack's key and state ownership. Never combine state files or delete the state bucket/state objects during an onboarding reset.

## 3. Stack contracts

### 3.1 `00-bootstrap` — state foundation

- **Responsibility:** Reads Object Storage namespace; creates private `ocipoc-terraform-state` bucket in tenancy root; applies state-purpose tags.
- **Inputs:** OCI provider/authentication context.
- **Outputs:** `state_bucket_name`, `state_bucket_namespace`.
- **Dependency:** Tenancy and Object Storage.
- **Readiness:** Bootstrap only; not part of routine application onboarding.

### 3.2 `15-compartments` — compartment foundation

- **Responsibility:** Manages four root-level environment compartments with stable logical keys `poc`, `dev`, `nonprod`, and `prod`, plus the two legacy nested compartments `ocipoc-app-dev-cmp` and `ocipoc-app-test-cmp` under the POC parent.
- **Inputs:** `tenancy_ocid`, validated `compartments` map (`name`, `description`, `environment`), and shared `common_tags`.
- **Outputs:** Structured `compartments` and `compartment_ids` maps keyed by stable logical key; a temporary compatibility output may remain during consumer migration.
- **State:** `landing-zone/15-compartments/terraform.tfstate` (preserved).
- **Dependency:** Tenancy root.
- **Migration:** Completed successfully on 2026-12-10. The four existing root-level compartments were mapped to stable `environment` resource instances and renamed in place to `poc-cmp`, `dev-cmp`, `nonprod-cmp`, and `prod-cmp`. Apply workflow run `48566370808` completed with 0 added, 4 changed, and 0 destroyed. All four original OCIDs were preserved.
- **Legacy boundary:** The two nested application compartments remain unchanged and managed in this stack; they are not part of the four-entry factory contract. Their future retirement requires a separate dependency review and approved plan.

### 3.3 `10-core` — Oracle Core Landing Zone and networks

- **Responsibility:** Calls Oracle Core Landing Zone module `v1.6.1-poc.2`; configures baseline compartments/DRG/service connector; creates hub VCN and DRG attachment through `modules/hub-lz`; creates application VCNs/subnets through `modules/application-lz`; optionally creates temporary connectivity VM.
- **Inputs:** `tenancy_ocid`, `user_ocid`, `fingerprint`, `private_key_path`, optional `private_key_password`, `region`, `service_label` (default `ocipoc`), network/security admin email endpoint lists, `nva_ssh_public_key`, `deploy_test_workload` (currently defaults true), and `applications` map (VCN/web/app/db CIDRs and freeform tags).
- **Outputs:** `compartments`, `landing_zone_release`, `application_lz`, `hub_lz`, `test_workload`. Declared in `main.tf`, not a separate `outputs.tf`.
- **State:** `landing-zone/10-core/terraform.tfstate`.
- **Dependencies:** OCI API credentials, NVA public key, Oracle Core Landing Zone module source, valid application CIDRs.
- **Limitations:** Core LZ is configured to deploy new enclosing compartments; hub path is creation-oriented with no explicit reuse-existing-hub input; application VNets use Core LZ `NETWORK-CMP`; temporary VM defaults on. Onboarding YAML's `hub.mode: reuse` is not wired to this stack.
- **Compartment boundary:** The Oracle Core Landing Zone hierarchy is separate from the four root-level environment compartments managed by `15-compartments`. Existing Core LZ compartments such as `NETWORK-CMP`, `SECURITY-CMP`, and `APP-CMP` remain under their existing ownership. The `ocipoc` service label is unchanged and is not part of the environment-compartment rename.
- **Readiness:** Do not run as-is for current reuse-hub request without reviewing plan for duplicate or replacement resources. Design a clear reuse path and default temporary VM off.

### 3.4 `20-governance` — tags and quotas

- **Responsibility:** Creates `poc-governance` tag namespace and six definitions (`Environment`, `Application`, `Owner`, `CostCenter`, `ManagedBy`, `DataClassification`); creates `poc-governance-compute-quotas`; reads supported E2.1.Micro quota names/default OCPUs.
- **Input:** `tenancy_ocid`.
- **Outputs:** `governance_tag_namespace_id`, `governance_tag_namespace_name`, `governance_tag_ids`, `compute_quota_policy_id`, `compute_quota_policy_name`, `e2_micro_quota_names`, `e2_micro_default_ocpus`.
- **State:** `landing-zone/20-governance/terraform.tfstate`.
- **Dependencies:** Tenancy root and OCI Compute shape metadata.
- **Quota scope:** The legacy nested APP-DEV and APP-TEST compartments retain shape-specific quota values of 2 and 4 respectively. Governance statements target `poc-cmp:ocipoc-app-dev-cmp` and `poc-cmp:ocipoc-app-test-cmp`. The compartment rename completed in run `48566370808`. Subsequent governance plan run `48566842995` reported no changes: deployed infrastructure matches configuration.
- **Readiness:** Existing tag namespace remains the POC baseline. These legacy shape-specific quota statements are not a general quota profile for root-level DEV/NONPROD/PROD.

### 3.5 `30-network-hub`, `40-platform`, `50-applications`

- `30-network-hub` contains README/documentation only in the reviewed snapshot; no independent OpenTofu implementation. Current hub implementation is within `10-core` and `modules/hub-lz`.
- `40-platform` and `50-applications` are placeholders with no deployable stack contract found.
- **Readiness:** These are not current executable workflow dependencies. Avoid creating a second hub owner without an explicit boundary decision.

### 3.6 `60-iam` — platform IAM users

- **Responsibility:** Looks up active tenancy groups expected from Oracle Core Landing Zone; creates requested users and adds each to its approved platform group.
- **Inputs:** `tenancy_ocid`, `region` (default `ap-mumbai-1`), `users` map (`description`, optional `email`, `role`).
- **Allowed roles:** `network_administrator`, `security_administrator`, `auditor`, `cost_administrator`, `database_administrator`.
- **Outputs:** `iam_users`, `iam_group_memberships`.
- **State:** `landing-zone/60-iam/terraform.tfstate`.
- **Dependencies:** Existing active platform groups with expected names; tenancy IAM permissions.
- **Readiness:** Keep optional and separate from application provisioning.

### 3.7 `65-app-iam` — application groups/memberships

- **Responsibility:** Looks up active tenancy users; creates six fixed APP-DEV/APP-TEST developer, operator, read-only groups; adds requested memberships.
- **Inputs:** `tenancy_ocid`, `memberships` map (`username`, `application`, `role`).
- **Allowed applications:** `app_dev`, `app_test`. Allowed roles: `developer`, `operator`, `read_only`.
- **Outputs:** `application_groups`, `application_memberships`.
- **State:** `landing-zone/65-app-iam/terraform.tfstate`.
- **Dependencies:** Existing active OCI users; fixed legacy application model.
- **Readiness:** Legacy-specific. Make groups/application keys data-driven or deliberately replace this stack after reviewing existing state and identities.

### 3.8 `66-iam-policies` — application policies

- **Responsibility:** Creates APP-DEV developer/operator/read-only policies; APP-TEST developer/operator/read-only policies; and shared application network developer access policy.
- **Inputs:** `tenancy_ocid`, `app_dev_compartment_ocid`, `app_test_compartment_ocid`, `top_compartment_ocid`.
- **Outputs:** `application_policy_ids`, `application_policy_names`.
- **State:** `landing-zone/66-iam-policies/terraform.tfstate`.
- **Dependencies:** APP-DEV/APP-TEST compartments; groups from `65-app-iam`; shared network compartment.
- **Limitations:** Policy names, group names, statements, and compartment names are hardcoded.
- **Readiness:** Legacy-specific. Refactor or replace only after target hierarchy and least-privilege permissions are agreed.

## 4. Logical dependency map

This is a conceptual map, not an instruction to execute stacks in this order.

```text
00-bootstrap
  └── Remote state bucket

15-compartments
  └── Environment and legacy application compartment IDs

10-core
  ├── Oracle Core Landing Zone compartments and DRG
  ├── Hub VCN and DRG attachment
  ├── Application VCNs and subnets
  └── Optional temporary test VM

20-governance
  ├── Tenancy-level governance tag namespace
  └── Legacy APP-DEV / APP-TEST quota statements

60-iam
  └── Existing Oracle Core Landing Zone platform groups

65-app-iam
  ├── Existing OCI users
  └── APP-DEV / APP-TEST groups

66-iam-policies
  ├── APP-DEV / APP-TEST compartment IDs
  ├── Groups from 65-app-iam
  └── Shared network compartment scope
```

## 5. POC preserve versus rebuild approach

Rebuilding selected legacy-specific components is acceptable when it materially simplifies the POC. It does not justify indiscriminate destruction.

| Component | Initial decision | Reason |
|---|---|---|
| State bucket and remote state objects | Preserve | Required for stack ownership and recovery |
| Shared Network Hub / DRG | Preserve and reuse | Existing shared networking is intended for this POC |
| Oracle Core Landing Zone baseline | Preserve initially; assess separately | Other resources/stacks may depend on it |
| Environment compartments | Rename in place using existing state and moved blocks | Preserve all four existing OCIDs; zero replacements and zero destroys |
| Legacy nested APP-DEV/APP-TEST compartments | Candidate for controlled retirement/rebuild | Do not match proposed target hierarchy |
| Governance tag namespace | Preserve if suitable | Already deployed and useful |
| Legacy quota statements | Preserve values and legacy child targets; update parent path after rename | Governance plan passed in run `48562094186`; apply remains pending |
| Application IAM groups/policies | Candidate for clean rebuild/refactor | Hardcoded to legacy app names |
| Temporary connectivity VM | Disable by default in onboarding | Avoid unnecessary cost and dependencies |

### Required safeguards before destructive changes

1. Identify exact owning stack and state key for every resource.
2. Back up the relevant remote state object outside its active key.
3. Review references from IAM policies, network attachments, quotas, tags, and compartments.
4. Generate and inspect a destroy/replacement plan for the exact stack.
5. Confirm shared networking, state storage, and unrelated resources are excluded.
6. Obtain explicit approval before applying destructive changes.
7. Verify OCI resources and state after the operation.

Do not manually delete resources still managed by active state without a deliberate state migration/removal procedure.

## 6. Target onboarding contracts

The validated onboarding YAML should remain the source of intent. Generate stack-specific inputs from it rather than maintaining duplicate hardcoded values.

| Stage | Required contract |
|---|---|
| Request validation | Validate schema, names, environment mapping, CIDRs, profiles, feature selections |
| Compartments | Accept target definitions; return name-to-OCID map |
| Networking | Accept hub mode (reuse/create), hub identifiers, application compartment IDs and CIDRs; return VCN/subnet/attachment IDs |
| Governance | Accept tag and quota profiles with explicit target compartment IDs |
| Application IAM | Accept applications and approved role memberships; return group/membership IDs |
| IAM policies | Accept generated group names, target compartment IDs, reviewed least-privilege statements |
| Verification | Consume stage outputs and verify requested end state |

The parent workflow coordinates stages. Each child workflow initializes and operates only its own stack directory and state key. Pass identifiers through explicit workflow outputs/artifacts; do not merge states or rely on implicit state access.

## 7. Recommended implementation order

1. Finalize target compartment hierarchy and decide adapt/import versus replace.
2. Define safe compartment-stack migration/rebuild plan.
3. Add hub-reuse path while preserving existing hub and DRG.
4. Make application network inputs request-driven.
5. Adapt governance tags and define target quota profiles.
6. Refactor or replace legacy application IAM groups and policies.
7. Implement reusable plan/apply child workflows with approval gates.
8. Add parent orchestration and post-provision verification.
9. Test end-to-end with a disposable request before the main demo request.

## 8. Review boundary

This inventory reflects the repository files reviewed for this architecture exercise. It does not assert that every live OCI resource is represented in these files or managed by these states. Before destructive work, compare current remote state, live OCI inventory, and the latest repository revision. Update this document whenever stack contracts or backend keys change.

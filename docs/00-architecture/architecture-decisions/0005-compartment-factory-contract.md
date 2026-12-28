# ADR 0005 — Compartment Factory Contract and Migration

- **Status:** Accepted
- **Date:** 2026-12-10
- **Decision owners:** OCI Landing Zone POC team
- **Implementation:** `stacks/15-compartments`
- **Related architecture:** `docs/architecture/stack-contract-inventory.md`

## 1. Context

The onboarding request defines four environment compartments directly beneath the OCI tenancy root: `poc-cmp`, `dev-cmp`, `nonprod-cmp`, and `prod-cmp`.

The existing `stacks/15-compartments` stack manages four root-level compartments whose current live names are `ocipoc-poc-cmp`, `ocipoc-dev-cmp`, `ocipoc-nonprod-cmp`, and `ocipoc-prod-cmp`, plus two legacy nested compartments, `ocipoc-app-dev-cmp` and `ocipoc-app-test-cmp`, beneath the POC compartment. The factory refactor adopts stable logical keys and desired names `poc-cmp`, `dev-cmp`, `nonprod-cmp`, and `prod-cmp`.

The accepted migration explicitly authorizes in-place renaming of the four existing root-level OCI compartments while preserving their existing OCIDs. It does not authorize deleting/recreating those compartments or retiring the two legacy nested application compartments. Any replacement or destruction remains out of scope and requires a separate decision and explicit approval.

## 2. Decision

Adopt a fixed, request-driven factory with exactly four compartments, all direct children of the tenancy root. Use stable logical keys `poc`, `dev`, `nonprod`, and `prod`. The validated onboarding YAML remains the source of intent; the workflow will generate Terraform inputs rather than maintaining a second independent configuration.

The factory will:
- Create four compartments using one `for_each` resource.
- Apply shared freeform tags and an environment tag.
- Export structured details and a key-to-OCID map.
- Own only resources in `15-compartments` and its existing state key.
- Reject arbitrary keys and nested parent selection.

## 3. Input contract

| Input | Type | Purpose |
|---|---|---|
| `tenancy_ocid` | `string` | Tenancy root; parent of all four compartments |
| `compartments` | `map(object)` | Exactly four entries keyed by `poc`, `dev`, `nonprod`, `prod` |
| `common_tags` | `map(string)` | Shared freeform tags |

Each compartment object contains `name`, `description`, and `environment`, all non-empty strings. The onboarding validator and Terraform variable validation must enforce compatible rules.

Illustrative generated input:

```hcl
tenancy_ocid = "ocid1.tenancy.oc1..REPLACE_ME"

compartments = {
  poc = {
    name = "poc-cmp"
    description = "Parent compartment for proof-of-concept workloads."
    environment = "POC"
  }
  dev = {
    name = "dev-cmp"
    description = "Development environment compartment."
    environment = "Dev"
  }
  nonprod = {
    name = "nonprod-cmp"
    description = "Non-production environment compartment."
    environment = "NonProd"
  }
  prod = {
    name = "prod-cmp"
    description = "Production environment compartment."
    environment = "Prod"
  }
}

common_tags = {
  ManagedBy = "OpenTofu"
  Project   = "OCI-Landing-Zone-POC"
  Layer     = "Compartment-Foundation"
}
```

This is an interface example, not a separately maintained source of truth. The onboarding workflow will map the validated request hierarchy into this structure.

## 4. Terraform resource and output model

Use stable Terraform addresses:

```hcl
resource "oci_identity_compartment" "environment" {
  for_each = var.compartments

  compartment_id = var.tenancy_ocid
  name           = each.value.name
  description    = each.value.description

  freeform_tags = merge(var.common_tags, {
    Environment = each.value.environment
  })
}
```

Expected addresses:

```text
oci_identity_compartment.environment["poc"]
oci_identity_compartment.environment["dev"]
oci_identity_compartment.environment["nonprod"]
oci_identity_compartment.environment["prod"]
```

Expose two outputs:

- `compartments`: map keyed by logical key, with `id` and `name`.
- `compartment_ids`: map keyed by logical key, containing each compartment OCID.

Illustrative outputs:

```hcl
output "compartments" {
  description = "Environment compartments keyed by stable environment identifier."
  value = {
    for key, compartment in oci_identity_compartment.environment :
    key => {
      id   = compartment.id
      name = compartment.name
    }
  }
}

output "compartment_ids" {
  description = "Environment compartment OCIDs keyed by stable environment identifier."
  value = {
    for key, compartment in oci_identity_compartment.environment :
    key => compartment.id
  }
}
```

Downstream stacks consume stable keys, for example `outputs.compartment_ids["dev"]`. Before removing `environment_compartments`, search all workflows and stacks for consumers. Retain a temporary compatibility output only if required and accurately derivable; remove it after migration. Do not represent legacy nested compartments as part of the new contract.

## 5. State and top-level compartment migration

Preserve the current remote state key:

```text
landing-zone/15-compartments/terraform.tfstate
```

Preserve the `ocipoc-terraform-state` bucket and every other stack's state key. Do not create a new backend key just because resource addresses change.

The preferred path is to preserve the four existing top-level compartment OCIDs. Map their current Terraform addresses to the new addresses using explicit `moved` blocks:

| Existing address | New address |
|---|---|
| `oci_identity_compartment.poc` | `oci_identity_compartment.environment["poc"]` |
| `oci_identity_compartment.dev` | `oci_identity_compartment.environment["dev"]` |
| `oci_identity_compartment.nonprod` | `oci_identity_compartment.environment["nonprod"]` |
| `oci_identity_compartment.prod` | `oci_identity_compartment.environment["prod"]` |

Example:

```hcl
moved {
  from = oci_identity_compartment.poc
  to   = oci_identity_compartment.environment["poc"]
}
moved {
  from = oci_identity_compartment.dev
  to   = oci_identity_compartment.environment["dev"]
}
moved {
  from = oci_identity_compartment.nonprod
  to   = oci_identity_compartment.environment["nonprod"]
}
moved {
  from = oci_identity_compartment.prod
  to   = oci_identity_compartment.environment["prod"]
}
```

A moved block updates Terraform's state address association; it does not itself rename or recreate the OCI object. The provider plan must separately demonstrate that each existing compartment name changes in place. The approved migration outcome is four in-place name updates with all four existing OCIDs retained, zero creates, zero replacements, and zero destroys. If the plan shows any replacement, destroy, unexpected create, or OCID change, stop and investigate; do not apply.

## 6. Legacy nested compartment retirement

The nested `ocipoc-app-dev-cmp` and `ocipoc-app-test-cmp` compartments are not part of the target hierarchy. Keep them managed until their dependencies have been addressed.

Known repository dependencies:
- `stacks/20-governance` has quota statements targeting the legacy APP-DEV and APP-TEST compartment paths. An empty onboarding `compute_quotas` list does not remove hardcoded statements from this stack.
- `stacks/65-app-iam` creates fixed APP-DEV/APP-TEST groups and memberships.
- `stacks/66-iam-policies` contains policies scoped to legacy application groups and compartments.

Migrate or deliberately retire these resources through their owning stacks before deleting the nested compartments. Inspect live resources and all relevant states; verify there are no workloads, policies, quotas, network attachments, or other dependencies. Then generate a separate retirement plan and obtain explicit approval. Never manually delete a compartment still managed by active state.

## 7. Migration gates

| Gate | Required evidence | Proceed when |
|---|---|---|
| A — Inventory | Current state plus live inventory for all six compartments | Every managed compartment, OCID and parent relationship is accounted for |
| B — Dependencies | Repository references, governance state, IAM state, quota policy and live resources | All references affected by the four root-compartment renames are identified; legacy child dependencies remain managed |
| C — Refactor | New variables, validation, `for_each`, outputs and explicit address moves | Configuration validates and all four state mappings are explicit |
| D — Compartment plan | Plan against the existing `15-compartments` backend key | Exactly four in-place name updates; all four original OCIDs retained; zero create, replacement or destroy actions |
| E — Governance preparation | Updated quota statements and successful governance validation/plan | Completed. Governance configuration targets the new parent path `poc-cmp`; preparation plan run `48562094186` succeeded. |
| F — Apply and verify | Explicit approval, exact reviewed compartment plan, followed by governance verification | Completed. Compartment apply run `48566370808` completed with 0 added, 4 changed, 0 destroyed. All four existing OCIDs were preserved. Governance plan run `48566842995` subsequently reported no changes. |
| G — Legacy retirement | Separate nested-compartment removal plan, if ever proposed | Explicit approval and only intended legacy resources are affected |
| H — Verification | Terraform state, OCI inventory and live quota policy | Four root-level names/OCIDs and both legacy child paths are verified |

### GitHub Actions plan workflow

The plan-only workflow is `.github/workflows/compartments-plan.yml`. Run it manually from the repository's `main` branch using **Actions → OCI Compartments - Validate and Plan → Run workflow**.

The workflow:
- Runs formatting and OpenTofu validation first.
- Initializes the existing `landing-zone/15-compartments/terraform.tfstate` backend using the existing OCI Object Storage credentials.
- Generates a saved plan and readable plan output.
- Enforces exactly four in-place updates, verifies each moved address and confirms that every existing compartment OCID is unchanged.
- Fails closed if any other resource changes, replacement, creation, or destruction is planned.
- Uploads the reviewed plan as a one-day artifact.

The workflow is plan-only. It does not apply the plan. A separate apply workflow must be designed and reviewed only after the plan artifact and all four OCID checks have passed. The current CI baseline uses non-secret default values in `variables.tf`; a future onboarding integration should generate the map from the validated request rather than introducing a second editable source of truth.

## 8. Backup and destructive-change safeguards

Before state migration or destructive operations:
1. Pull and securely retain a backup of the current remote state outside its active key.
2. Record backend bucket, namespace, object key, state lineage, and serial.
3. Confirm the plan uses only the intended stack and backend key.
4. Verify the state bucket, shared Network Hub, DRG, Oracle Core Landing Zone baseline, and unrelated resources are excluded.
5. Require explicit human approval for every destroy or replacement action.
6. Verify Terraform state and live OCI resources after applying.

The POC's flexibility to rebuild selected components is not permission to destroy shared infrastructure or state storage. The approved in-place rename does not authorize replacement or deletion.

## 9. Consequences

**Benefits**
- Compartment definitions come from the validated onboarding request.
- Stable logical keys decouple downstream stacks from display names.
- A single resource declaration reduces hardcoded duplication.
- Stack state ownership and backend boundaries remain intact.
- The four root-level compartment names can be aligned with the approved target naming contract without changing their OCIDs.
- Legacy nested compartments remain separately managed and can only be retired in a controlled, auditable phase.

**Trade-offs**
- The onboarding workflow must transform the request hierarchy into the Terraform map.
- Governance and application IAM consumers require follow-up changes.
- Address migration and provider name-change behavior must be proven by plan.
- A temporary compatibility output may be required during transition.

## 10. Implementation results — 2026-12-10

The approved compartment factory migration has been implemented and verified.

### 10.1 Compartment rename

The four existing root-level OCI compartments were renamed in place:

| Logical key | Final name | Existing OCID preserved |
|---|---|---|
| `poc` | `poc-cmp` | `ocid1.compartment.oc1..aaaaaaaa2o5khjugnu4zs4vvamnzmnvtkpppxghiwgmjfvx6shlav2samfbq` |
| `dev` | `dev-cmp` | `ocid1.compartment.oc1..aaaaaaaa6wrdwrf7omws6wpjrjvqibb4izxhacrtkluvolgavmrcxay7wgbq` |
| `nonprod` | `nonprod-cmp` | `ocid1.compartment.oc1..aaaaaaaa5j7eivwwyc3fo3izb6cujjfrvo5suoyrae6gxxadgtw3jhisdcia` |
| `prod` | `prod-cmp` | `ocid1.compartment.oc1..aaaaaaaasp7r2dcouxyh4mztcwdacgnnnossvej4yinrnkax5gq6dsezre5a` |

Apply workflow run: `48566370808`

Verified result:

- Resources added: 0
- Resources changed: 4
- Resources destroyed: 0
- Existing compartment OCIDs preserved.
- Existing `15-compartments` remote state key retained.

### 10.2 Governance verification

Governance configuration was aligned to the renamed `poc-cmp` parent path while retaining the existing APP-DEV and APP-TEST child compartment names.

Governance plan workflow run `48566842995` completed with:

`No changes. Your infrastructure matches the configuration.`

No governance apply was necessary.

### 10.3 Legacy and shared infrastructure boundaries

The following resources remain outside the four-entry environment factory contract:

- Legacy nested compartments `ocipoc-app-dev-cmp` and `ocipoc-app-test-cmp`.
- Existing Oracle Core Landing Zone enclosing compartment `ocipoc-top-cmp`.
- Existing Core Landing Zone shared compartments, including network and security compartments.
- Existing shared networking resources and DRG.

These resources remain under their existing stack/state ownership. Their names and ownership were not changed by this migration.

The Core Landing Zone `ocipoc` service label is also unchanged.

### 10.4 Migration conclusion

The four root-level environment compartment rename is complete. The migration preserved all existing OCIDs, avoided resource creation and destruction, and retained stack-level state isolation.

Retirement of legacy nested compartments and any migration of their IAM, quota, workload or network dependencies remain separate future decisions requiring their own reviewed plans and explicit approval.

## 11. Implementation boundary

This ADR authorizes the in-place rename of the four existing root-level compartments as described above, subject to a fresh plan review and explicit apply approval. It does not authorize deletion or recreation of those compartments, nor retirement of the nested legacy compartments. The governance quota configuration and plan must be prepared before the rename; apply the quota update after the new parent name exists, then verify the live policy. Each stack continues to own only its own resources and remote state key. Any destructive or replacement action requires a separate decision, plan review and explicit approval.

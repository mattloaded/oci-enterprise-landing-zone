# ADR 0005 — Compartment Factory Contract and Migration

- **Status:** Accepted
- **Date:** 2026-12-10
- **Decision owners:** OCI Landing Zone POC team
- **Implementation:** `stacks/15-compartments`
- **Related architecture:** `docs/architecture/stack-contract-inventory.md`

## 1. Context

The onboarding request defines four environment compartments directly beneath the OCI tenancy root: `poc-cmp`, `dev-cmp`, `nonprod-cmp`, and `prod-cmp`.

The existing `stacks/15-compartments` stack instead hardcodes four top-level compartments named `ocipoc-poc-cmp`, `ocipoc-dev-cmp`, `ocipoc-nonprod-cmp`, and `ocipoc-prod-cmp`, plus two nested compartments, `ocipoc-app-dev-cmp` and `ocipoc-app-test-cmp`, beneath `ocipoc-poc-cmp`. It accepts only `tenancy_ocid` and exports all six through `environment_compartments`.

The target contract removes application-specific nested compartments. The POC permits a controlled rebuild where it simplifies implementation, but does not authorize unreviewed destruction or replacement.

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

A moved block updates Terraform's state address association; it does not rename or recreate the OCI object. The actual plan must establish whether the provider can update each name in place. If any top-level compartment is planned for replacement, stop and investigate; do not apply that plan without a separately reviewed and explicitly approved alternative.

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
| A — Inventory | Current state plus live inventory for all six compartments | Every managed compartment and parent OCID is accounted for |
| B — Dependencies | Repository references, governance state, IAM state, live resources | No dependency is unhandled |
| C — Refactor | New variables, validation, `for_each`, outputs, address moves | Configuration validates and mappings are explicit |
| D — Plan | Plan against existing backend key | Four top-level OCIDs are preserved; no unapproved replacement/destruction |
| E — Consumers | Governance, application IAM, and policy stacks migrated | No active consumer requires nested compartments |
| F — Retirement | Separate nested-compartment removal plan | Explicit approval and only intended resources are affected |
| G — Verification | Terraform state and OCI inventory after changes | Four target root-level compartments and correct outputs are verified |

## 8. Backup and destructive-change safeguards

Before state migration or destructive operations:
1. Pull and securely retain a backup of the current remote state outside its active key.
2. Record backend bucket, namespace, object key, state lineage, and serial.
3. Confirm the plan uses only the intended stack and backend key.
4. Verify the state bucket, shared Network Hub, DRG, Oracle Core Landing Zone baseline, and unrelated resources are excluded.
5. Require explicit human approval for every destroy or replacement action.
6. Verify Terraform state and live OCI resources after applying.

The POC's flexibility to rebuild selected components is not permission to destroy shared infrastructure or state storage.

## 9. Consequences

**Benefits**
- Compartment definitions come from the validated onboarding request.
- Stable logical keys decouple downstream stacks from display names.
- A single resource declaration reduces hardcoded duplication.
- Stack state ownership and backend boundaries remain intact.
- Legacy nested compartments can be retired in a controlled, auditable phase.

**Trade-offs**
- The onboarding workflow must transform the request hierarchy into the Terraform map.
- Governance and application IAM consumers require follow-up changes.
- Address migration and provider name-change behavior must be proven by plan.
- A temporary compatibility output may be required during transition.

## 10. Implementation boundary

This ADR records the accepted design. It does not itself authorize or perform Terraform changes, state migration, OCI compartment renaming, deletion, or recreation. Begin implementation with a fresh repository, state, and live-resource review. Each stack continues to own only its own resources and remote state key. Destructive or replacement actions require separate plan review and explicit approval.

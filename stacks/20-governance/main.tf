
locals {
  governance_tag_namespace = "poc-governance"

  governance_tags = {
    Environment = {
      description = "Environment associated with the resource."
    }
    Application = {
      description = "Application or workload associated with the resource."
    }
    Owner = {
      description = "Team or individual responsible for the resource."
    }
    CostCenter = {
      description = "Cost center used for resource cost allocation."
    }
    ManagedBy = {
      description = "Tool or process managing the resource."
    }
    DataClassification = {
      description = "Data sensitivity classification of the resource."
    }
  }

  common_tags = {
    ManagedBy = "OpenTofu"
    Project   = "OCI-Landing-Zone-POC"
    Layer     = "Governance"
  }
}

resource "oci_identity_tag_namespace" "governance" {
  compartment_id = var.tenancy_ocid
  name           = local.governance_tag_namespace
  description    = "Standard governance tags for the OCI Enterprise Landing Zone POC."

  freeform_tags = local.common_tags
}

resource "oci_identity_tag" "governance" {
  for_each = local.governance_tags

  tag_namespace_id = oci_identity_tag_namespace.governance.id
  name             = each.key
  description      = each.value.description

  freeform_tags = local.common_tags
}


# ---------------------------------------------------------
# Compute quota governance
# ---------------------------------------------------------

resource "oci_identity_policy" "compute_quotas" {
  compartment_id = var.tenancy_ocid

  name        = "poc-governance-compute-quotas"
  description = "Compute instance-count quotas for application compartments."

  statements = [
    "set compute quota standard-e2-micro-count to 4 in compartment ocipoc-app-dev-cmp",
    "set compute quota standard-e2-micro-count to 4 in compartment ocipoc-app-test-cmp"
  ]

  freeform_tags = local.common_tags
}

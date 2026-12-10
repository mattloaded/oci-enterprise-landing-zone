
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

# Discover the OCI quota names supported by the E2.1.Micro shape.
data "oci_core_shapes" "e2_micro" {
  compartment_id = var.tenancy_ocid
  shape          = "VM.Standard.E2.1.Micro"
}

resource "oci_limits_quota" "compute_quotas" {
  compartment_id = var.tenancy_ocid

  name        = "poc-governance-compute-quotas"
  description = "Shape-specific Compute core quotas for application compartments."

  statements = [
    "Set compute-core quota standard-e2-micro-core-count to 4 in compartment ocipoc-poc-cmp:ocipoc-app-dev-cmp",
    "Set compute-core quota standard-e2-micro-core-count to 4 in compartment ocipoc-poc-cmp:ocipoc-app-test-cmp"
  ]

  freeform_tags = local.common_tags
}


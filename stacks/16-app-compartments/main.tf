locals {
  environment_parent_keys = {
    POC     = "poc"
    Dev     = "dev"
    NonProd = "nonprod"
    Prod    = "prod"
  }

  parent_compartment_id = var.environment_compartment_ids[
    local.environment_parent_keys[var.environment]
  ]

  platform_tags = {
    ManagedBy   = "OpenTofu"
    Project     = "OCI-Landing-Zone-POC"
    Layer       = "Application-Compartment"
    Environment = var.environment
    Workload    = var.application_name
    RequestId   = var.request_id
  }

  expected_compartment_suffix = {
    POC     = "-poc-cmp"
    Dev     = "-dev-cmp"
    NonProd = "-test-cmp"
    Prod    = "-prod-cmp"
  }
}

resource "oci_identity_compartment" "application" {
  compartment_id = local.parent_compartment_id
  name           = var.compartment_name
  description    = var.compartment_description

  freeform_tags = local.platform_tags

  lifecycle {
    prevent_destroy = true

    precondition {
      condition = endswith(
        var.compartment_name,
        local.expected_compartment_suffix[var.environment]
      )
      error_message = "The compartment name suffix does not match the selected environment."
    }
  }
}


locals {
  environment_compartments = {
    for key, compartment in var.compartments :
    key => compartment
  }
}

# ---------------------------------------------------------
# State address migration
# Preserve the existing four top-level compartment OCIDs.
# ---------------------------------------------------------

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

# ---------------------------------------------------------
# Environment compartment factory
# ---------------------------------------------------------

resource "oci_identity_compartment" "environment" {
  for_each = local.environment_compartments

  compartment_id = var.tenancy_ocid
  name           = each.value.name
  description    = each.value.description
  enable_delete  = var.enable_delete

  freeform_tags = merge(var.common_tags, {
    Environment = each.value.environment
  })
}

# ---------------------------------------------------------
# Legacy application compartments
#
# These remain in state for the final Stack 15 cleanup.
# ---------------------------------------------------------

resource "oci_identity_compartment" "app_dev" {
  compartment_id = oci_identity_compartment.environment["poc"].id
  name           = "ocipoc-app-dev-cmp"
  description    = "Development application compartment within POC."
  enable_delete  = var.enable_delete

  freeform_tags = merge(var.common_tags, {
    Environment = "POC"
    Workload    = "App-Dev"
  })
}

resource "oci_identity_compartment" "app_test" {
  compartment_id = oci_identity_compartment.environment["poc"].id
  name           = "ocipoc-app-test-cmp"
  description    = "Test application compartment within POC."
  enable_delete  = var.enable_delete

  freeform_tags = merge(var.common_tags, {
    Environment = "POC"
    Workload    = "App-Test"
  })
}

# ---------------------------------------------------------
# New compartment factory outputs
# ---------------------------------------------------------

output "compartments" {
  description = "Environment compartments keyed by stable logical identifier."

  value = {
    for key, compartment in oci_identity_compartment.environment :
    key => {
      id   = compartment.id
      name = compartment.name
    }
  }
}

output "compartment_ids" {
  description = "Environment compartment OCIDs keyed by stable logical identifier."

  value = {
    for key, compartment in oci_identity_compartment.environment :
    key => compartment.id
  }
}

# ---------------------------------------------------------
# Temporary compatibility output
# Tolerate resources not yet imported into state.
# ---------------------------------------------------------

output "environment_compartments" {
  description = "Legacy-compatible compartment IDs and names during migration."

  value = {
    "POC-CMP" = try({
      id   = oci_identity_compartment.environment["poc"].id
      name = oci_identity_compartment.environment["poc"].name
    }, null)

    "DEV-CMP" = try({
      id   = oci_identity_compartment.environment["dev"].id
      name = oci_identity_compartment.environment["dev"].name
    }, null)

    "NONPROD-CMP" = try({
      id   = oci_identity_compartment.environment["nonprod"].id
      name = oci_identity_compartment.environment["nonprod"].name
    }, null)

    "PROD-CMP" = try({
      id   = oci_identity_compartment.environment["prod"].id
      name = oci_identity_compartment.environment["prod"].name
    }, null)

    "APP-DEV-CMP" = try({
      id   = oci_identity_compartment.app_dev.id
      name = oci_identity_compartment.app_dev.name
    }, null)

    "APP-TEST-CMP" = try({
      id   = oci_identity_compartment.app_test.id
      name = oci_identity_compartment.app_test.name
    }, null)
  }
}

locals {
  common_tags = {
    ManagedBy = "OpenTofu"
    Project   = "OCI-Landing-Zone-POC"
    Layer     = "Compartment-Foundation"
  }
}

# POC environment compartment
resource "oci_identity_compartment" "poc" {
  compartment_id = var.tenancy_ocid
  name           = "ocipoc-poc-cmp"
  description    = "Parent compartment for POC application environments."

  freeform_tags = merge(local.common_tags, {
    Environment = "POC"
  })
}

# Development environment
resource "oci_identity_compartment" "dev" {
  compartment_id = var.tenancy_ocid
  name           = "ocipoc-dev-cmp"
  description    = "Development environment compartment."

  freeform_tags = merge(local.common_tags, {
    Environment = "Dev"
  })
}

# Non-production environment
resource "oci_identity_compartment" "nonprod" {
  compartment_id = var.tenancy_ocid
  name           = "ocipoc-nonprod-cmp"
  description    = "Non-production environment compartment."

  freeform_tags = merge(local.common_tags, {
    Environment = "NonProd"
  })
}

# Production environment
resource "oci_identity_compartment" "prod" {
  compartment_id = var.tenancy_ocid
  name           = "ocipoc-prod-cmp"
  description    = "Production environment compartment."

  freeform_tags = merge(local.common_tags, {
    Environment = "Prod"
  })
}

# Application compartments under POC
resource "oci_identity_compartment" "app_dev" {
  compartment_id = oci_identity_compartment.poc.id
  name           = "ocipoc-app-dev-cmp"
  description    = "Development application compartment within POC."

  freeform_tags = merge(local.common_tags, {
    Environment = "POC"
    Workload    = "App-Dev"
  })
}

resource "oci_identity_compartment" "app_test" {
  compartment_id = oci_identity_compartment.poc.id
  name           = "ocipoc-app-test-cmp"
  description    = "Test application compartment within POC."

  freeform_tags = merge(local.common_tags, {
    Environment = "POC"
    Workload    = "App-Test"
  })
}

output "environment_compartments" {
  description = "Environment compartment IDs and names."

  value = {
    POC-CMP = {
      id   = oci_identity_compartment.poc.id
      name = oci_identity_compartment.poc.name
    }
    DEV-CMP = {
      id   = oci_identity_compartment.dev.id
      name = oci_identity_compartment.dev.name
    }
    NONPROD-CMP = {
      id   = oci_identity_compartment.nonprod.id
      name = oci_identity_compartment.nonprod.name
    }
    PROD-CMP = {
      id   = oci_identity_compartment.prod.id
      name = oci_identity_compartment.prod.name
    }
    APP-DEV-CMP = {
      id   = oci_identity_compartment.app_dev.id
      name = oci_identity_compartment.app_dev.name
    }
    APP-TEST-CMP = {
      id   = oci_identity_compartment.app_test.id
      name = oci_identity_compartment.app_test.name
    }
  }
}
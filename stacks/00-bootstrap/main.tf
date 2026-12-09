# OCI Object Storage namespace for the authenticated tenancy.
data "oci_objectstorage_namespace" "this" {}

# Dedicated bucket for all Landing Zone OpenTofu state files.
resource "oci_objectstorage_bucket" "terraform_state" {
  compartment_id = "ocid1.compartment.oc1..aaaaaaaaau5fanra3yf444ta63wvn3kjyut2qlqnrfdugvxzinjqeremq2ta"

  name      = "ocipoc-terraform-state"
  namespace = data.oci_objectstorage_namespace.this.namespace

  access_type = "NoPublicAccess"
  versioning  = "Disabled"

  freeform_tags = {
    ManagedBy = "OpenTofu"
    Purpose   = "Terraform-State"
    Project   = "OCI-Landing-Zone-POC"
  }
}

output "state_bucket_name" {
  description = "Dedicated Object Storage bucket for OpenTofu state."
  value       = oci_objectstorage_bucket.terraform_state.name
}

output "state_bucket_namespace" {
  description = "Object Storage namespace for the state bucket."
  value       = oci_objectstorage_bucket.terraform_state.namespace
}
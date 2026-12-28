# ---------------------------------------------------------
# Environment compartment foundation
#
# Stack 15 owns only the four environment root compartments.
# Application child compartments are managed by Stack 16.
# ---------------------------------------------------------

resource "oci_identity_compartment" "environment" {
  for_each = var.compartments

  compartment_id = var.tenancy_ocid
  name           = each.value.name
  description    = each.value.description
  enable_delete  = var.enable_delete

  freeform_tags = merge(var.common_tags, {
    Environment = each.value.environment
  })
}
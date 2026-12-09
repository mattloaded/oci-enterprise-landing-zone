locals {
  # Existing groups created by the Oracle Core Landing Zone.
  # This stack only looks them up; it does not create or modify them.
  role_group_names = {
    network_administrator  = "ocipoc-network-admin-group"
    security_administrator = "ocipoc-security-admin-group"
    auditor                = "ocipoc-auditor-group"
    cost_administrator     = "ocipoc-cost-admin-group"
    database_administrator = "ocipoc-database-admin-group"
  }
}

data "oci_identity_groups" "tenancy" {
  compartment_id = var.tenancy_ocid
  state          = "ACTIVE"
}

resource "oci_identity_user" "this" {
  for_each = var.users

  compartment_id = var.tenancy_ocid
  name           = each.key
  description    = each.value.description
  email          = each.value.email

  freeform_tags = {
    ManagedBy = "OpenTofu"
    Project   = "OCI-Landing-Zone-POC"
    ManagedAt = "60-iam"
  }
}

resource "oci_identity_user_group_membership" "this" {
  for_each = var.users

  user_id = oci_identity_user.this[each.key].id

  group_id = one([
    for group in data.oci_identity_groups.tenancy.groups :
    group.id
    if group.name == local.role_group_names[each.value.role]
  ])
}
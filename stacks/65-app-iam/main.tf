locals {
  application_groups = {
    app_dev_developer = {
      name        = "ocipoc-app-dev-developer-group"
      description = "Approved developer access for APP-DEV-CMP."
    }
    app_dev_operator = {
      name        = "ocipoc-app-dev-operator-group"
      description = "Approved operator access for APP-DEV-CMP."
    }
    app_dev_read_only = {
      name        = "ocipoc-app-dev-readonly-group"
      description = "Read-only access for APP-DEV-CMP."
    }
    app_test_developer = {
      name        = "ocipoc-app-test-developer-group"
      description = "Approved developer access for APP-TEST-CMP."
    }
    app_test_operator = {
      name        = "ocipoc-app-test-operator-group"
      description = "Approved operator access for APP-TEST-CMP."
    }
    app_test_read_only = {
      name        = "ocipoc-app-test-readonly-group"
      description = "Read-only access for APP-TEST-CMP."
    }
  }
}

# Look up existing active tenancy users.
# This stack does not create or modify user identities.
data "oci_identity_users" "tenancy" {
  compartment_id = var.tenancy_ocid
  state          = "ACTIVE"
}

# Create application-specific groups.
resource "oci_identity_group" "application" {
  for_each = local.application_groups

  compartment_id = var.tenancy_ocid
  name           = each.value.name
  description    = each.value.description

  freeform_tags = {
    ManagedBy   = "OpenTofu"
    Project     = "OCI-Landing-Zone-POC"
    ManagedAt   = "65-app-iam"
    AccessScope = each.key
  }
}

# Resolve each requested username and assign the approved group.
resource "oci_identity_user_group_membership" "application" {
  for_each = var.memberships

  user_id = one([
    for user in data.oci_identity_users.tenancy.users :
    user.id
    if lower(user.name) == lower(each.value.username)
  ])

  group_id = oci_identity_group.application[
    "${each.value.application}_${each.value.role}"
  ].id
}

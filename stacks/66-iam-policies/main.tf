
locals {
  application_policies = {
    app_dev_developer = {
      name             = "ocipoc-app-dev-developer-policy"
      description      = "Developer permissions for APP-DEV workloads."
      compartment_id   = var.app_dev_compartment_ocid
      compartment_name = "ocipoc-app-dev-cmp"
      group_name       = "ocipoc-app-dev-developer-group"

      statements = [
        "Allow group ocipoc-app-dev-developer-group to manage instance-family in compartment ocipoc-app-dev-cmp",
        "Allow group ocipoc-app-dev-developer-group to manage volume-family in compartment ocipoc-app-dev-cmp",
        "Allow group ocipoc-app-dev-developer-group to manage object-family in compartment ocipoc-app-dev-cmp",
        "Allow group ocipoc-app-dev-developer-group to use virtual-network-family in compartment ocipoc-network-cmp",
        "Allow group ocipoc-app-test-developer-group to use virtual-network-family in compartment ocipoc-network-cmp"
      ]
    }

    app_dev_operator = {
      name             = "ocipoc-app-dev-operator-policy"
      description      = "Operator permissions for APP-DEV workloads."
      compartment_id   = var.app_dev_compartment_ocid
      compartment_name = "ocipoc-app-dev-cmp"
      group_name       = "ocipoc-app-dev-operator-group"

      statements = [
        "Allow group ocipoc-app-dev-operator-group to use instances in compartment ocipoc-app-dev-cmp",
        "Allow group ocipoc-app-dev-operator-group to use volumes in compartment ocipoc-app-dev-cmp",
        "Allow group ocipoc-app-dev-operator-group to read object-family in compartment ocipoc-app-dev-cmp",
        "Allow group ocipoc-app-dev-developer-group to use virtual-network-family in compartment ocipoc-network-cmp",
        "Allow group ocipoc-app-test-developer-group to use virtual-network-family in compartment ocipoc-network-cmp"
      ]
    }

    app_dev_read_only = {
      name             = "ocipoc-app-dev-readonly-policy"
      description      = "Read-only permissions for APP-DEV workloads."
      compartment_id   = var.app_dev_compartment_ocid
      compartment_name = "ocipoc-app-dev-cmp"
      group_name       = "ocipoc-app-dev-readonly-group"

      statements = [
        "Allow group ocipoc-app-dev-readonly-group to read instance-family in compartment ocipoc-app-dev-cmp",
        "Allow group ocipoc-app-dev-readonly-group to read volume-family in compartment ocipoc-app-dev-cmp",
        "Allow group ocipoc-app-dev-readonly-group to read object-family in compartment ocipoc-app-dev-cmp"
      ]
    }

    app_test_developer = {
      name             = "ocipoc-app-test-developer-policy"
      description      = "Developer permissions for APP-TEST workloads."
      compartment_id   = var.app_test_compartment_ocid
      compartment_name = "ocipoc-app-test-cmp"
      group_name       = "ocipoc-app-test-developer-group"

      statements = [
        "Allow group ocipoc-app-test-developer-group to manage instance-family in compartment ocipoc-app-test-cmp",
        "Allow group ocipoc-app-test-developer-group to manage volume-family in compartment ocipoc-app-test-cmp",
        "Allow group ocipoc-app-test-developer-group to manage object-family in compartment ocipoc-app-test-cmp",
        "Allow group ocipoc-app-dev-developer-group to use virtual-network-family in compartment ocipoc-network-cmp",
        "Allow group ocipoc-app-test-developer-group to use virtual-network-family in compartment ocipoc-network-cmp"
      ]
    }

    app_test_operator = {
      name             = "ocipoc-app-test-operator-policy"
      description      = "Operator permissions for APP-TEST workloads."
      compartment_id   = var.app_test_compartment_ocid
      compartment_name = "ocipoc-app-test-cmp"
      group_name       = "ocipoc-app-test-operator-group"

      statements = [
        "Allow group ocipoc-app-test-operator-group to use instances in compartment ocipoc-app-test-cmp",
        "Allow group ocipoc-app-test-operator-group to use volumes in compartment ocipoc-app-test-cmp",
        "Allow group ocipoc-app-test-operator-group to read object-family in compartment ocipoc-app-test-cmp",
        "Allow group ocipoc-app-dev-developer-group to use virtual-network-family in compartment ocipoc-network-cmp",
        "Allow group ocipoc-app-test-developer-group to use virtual-network-family in compartment ocipoc-network-cmp"
      ]
    }

    app_test_read_only = {
      name             = "ocipoc-app-test-readonly-policy"
      description      = "Read-only permissions for APP-TEST workloads."
      compartment_id   = var.app_test_compartment_ocid
      compartment_name = "ocipoc-app-test-cmp"
      group_name       = "ocipoc-app-test-readonly-group"

      statements = [
        "Allow group ocipoc-app-test-readonly-group to read instance-family in compartment ocipoc-app-test-cmp",
        "Allow group ocipoc-app-test-readonly-group to read volume-family in compartment ocipoc-app-test-cmp",
        "Allow group ocipoc-app-test-readonly-group to read object-family in compartment ocipoc-app-test-cmp"
      ]
    }
  }
}

resource "oci_identity_policy" "application" {
  for_each = local.application_policies

  compartment_id = each.value.compartment_id
  name           = each.value.name
  description    = each.value.description
  statements     = each.value.statements

  freeform_tags = {
    ManagedBy = "OpenTofu"
    Project   = "OCI-Landing-Zone-POC"
    ManagedAt = "66-iam-policies"
    Scope     = each.key
  }
}

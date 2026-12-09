terraform {
  required_version = ">= 1.4.0"

  required_providers {
    oci = {
      source = "hashicorp/oci"
      #   version = "= 9.15.0"
    }
  }
}
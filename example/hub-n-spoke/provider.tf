terraform {
  required_providers {
    oci = {
      source = "hashicorp/oci"
    }
  }
}

provider "oci" {
  config_file_profile = var.config_file_profile
  region              = var.region
  # config_file         = var.config_file
}
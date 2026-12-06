
module "core_lz" {
  source = "git::https://github.com/oci-landing-zones/terraform-oci-core-landingzone.git?ref=v1.6.1"

  # OCI authentication
  config_file_profile = var.oci_profile

  # Landing zone identity
  region       = var.region
  service_label = var.service_label

  # Compartment foundation
  enclosing_compartment_options = "Yes, deploy new"
  deploy_app_cmp                = true
  deploy_database_cmp           = true

  # Networking is implemented separately in our external module.
  define_net = false

  # Optional integrations remain disabled in this increment.
  enable_cloud_guard      = false
  enable_security_zones   = false
  create_budget           = false
  enable_service_connector = false
}

output "compartments" {
  description = "Compartments created by Oracle Core Landing Zone."
  value       = module.core_lz.compartments
}

output "landing_zone_release" {
  description = "Oracle Core Landing Zone release."
  value       = module.core_lz.release
}

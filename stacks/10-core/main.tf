
module "core_lz" {
  source = "git::https://github.com/mattloaded/terraform-oci-core-landingzone.git?ref=v1.6.1-poc.2"

  # OCI authentication
  tenancy_ocid         = var.tenancy_ocid
  user_ocid            = var.user_ocid
  fingerprint          = var.fingerprint
  private_key_path     = var.private_key_path
  private_key_password = var.private_key_password

  # Landing zone identity
  region        = var.region
  service_label = var.service_label

  # Compartment foundation
  enclosing_compartment_options = "Yes, deploy new"
  deploy_app_cmp                = true
  deploy_database_cmp           = true

  # Networking
  define_net            = true
  hub_deployment_option = "VCN or on-premises connectivity routing via DRG (DRG will be created)"

  # Optional integrations remain disabled
  enable_cloud_guard       = false
  enable_security_zones    = false
  create_budget            = false
  enable_service_connector = false

  network_admin_email_endpoints  = var.network_admin_email_endpoints
  security_admin_email_endpoints = var.security_admin_email_endpoints
}

output "compartments" {
  description = "Compartments created by Oracle Core Landing Zone."
  value       = module.core_lz.compartments
}

output "landing_zone_release" {
  description = "Oracle Core Landing Zone release."
  value       = module.core_lz.release
}

module "hub_lz" {
  source = "../../modules/hub-lz"

  tenancy_ocid   = var.tenancy_ocid
  compartment_id = module.core_lz.compartments["NETWORK-CMP"].id
  drg_id         = module.core_lz.dynamic_routing_gateways["HUB-DRG"].id

  name            = "Network-Hub"
  vcn_cidr        = "10.10.0.0/16"
  nva_subnet_cidr = "10.10.1.0/24"
  spoke_cidrs     = ["10.20.0.0/16"]

  nva_ssh_public_key = file(var.nva_ssh_public_key)

  freeform_tags = {
    Environment = "Shared"
    ManagedBy   = "OpenTofu"
    Layer       = "Hub-LZ"
  }
}

module "application_lz" {
  source = "../../modules/application-lz"

  compartment_id        = module.core_lz.compartments["NETWORK-CMP"].id
  drg_id                = module.core_lz.dynamic_routing_gateways["HUB-DRG"].id
  hub_drg_attachment_id = module.hub_lz.drg_attachment_id

  name     = "App-Dev"
  vcn_cidr = "10.20.0.0/16"
  web_cidr = "10.20.0.0/20"
  app_cidr = "10.20.16.0/20"
  db_cidr  = "10.20.32.0/20"

  freeform_tags = {
    Environment = "Dev"
    ManagedBy   = "OpenTofu"
    Layer       = "Application-LZ"
  }
}

output "application_lz" {
  description = "Application Landing Zone network resources."
  value       = module.application_lz
}

output "hub_lz" {
  description = "Centralized Hub Landing Zone network resources."
  value       = module.hub_lz
}

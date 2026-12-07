
module "core_lz" {
  source = "git::https://github.com/mattloaded/terraform-oci-core-landingzone.git?ref=v1.6.1-poc.2"

  # OCI authentication — existing DEFAULT profile values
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

  # Networking implemented separately

  define_net = true

  # Core LZ creates the DRG; the custom Hub LZ module creates the Hub VCN.
  hub_deployment_option = "VCN or on-premises connectivity routing via DRG (DRG will be created)"

  #   # First application environment
  #   add_tt_vcn1           = false
  #   tt_vcn1_name          = "App-Dev-VCN"
  #   tt_vcn1_cidrs         = ["10.20.0.0/16"]
  #   tt_vcn1_attach_to_drg = true

  #   # Three private tiers
  #   tt_vcn1_web_subnet_cidr       = "10.20.0.0/20"
  #   tt_vcn1_web_subnet_is_private = true

  #   tt_vcn1_app_subnet_cidr = "10.20.16.0/20"
  #   tt_vcn1_db_subnet_cidr  = "10.20.32.0/20"

  #   # No public ingress
  #   tt_vcn1_external_allowed_cidrs_into_web_tier = []

  #   # No Bastion or jump host
  #   deploy_tt_vcn1_bastion_subnet = false

  #   # Internet egress is opt-in
  #   tt_vcn1_enable_internet_egress = false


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

  compartment_id = module.core_lz.compartments["NETWORK-CMP"].id
  drg_id         = module.core_lz.dynamic_routing_gateways["HUB-DRG"].id

  name        = "Network-Hub"
  vcn_cidr    = "10.10.0.0/16"
  spoke_cidrs = ["10.20.0.0/16"]

  freeform_tags = {
    Environment = "Shared"
    ManagedBy   = "OpenTofu"
    Layer       = "Hub-LZ"
  }
}

module "application_lz" {
  source = "../../modules/application-lz"

  compartment_id = module.core_lz.compartments["NETWORK-CMP"].id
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

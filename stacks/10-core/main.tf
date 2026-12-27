moved {
  from = module.application_lz
  to   = module.application_lz["App-Dev"]
}

module "core_lz" {
  source = "git::https://github.com/mattloaded/terraform-oci-core-landingzone.git?ref=v1.6.1-poc.3"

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
  enable_cmp_delete             = var.enable_cmp_delete

  # Networking
  define_net            = true
  hub_deployment_option = "VCN or on-premises connectivity routing via DRG (DRG will be created)"

  # Optional integrations remain disabled
  enable_cloud_guard    = false
  enable_security_zones = false
  create_budget         = false

  # centralize log management and monitoring
  enable_service_connector = true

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
  spoke_cidrs = [
    for application in values(var.applications) :
    application.vcn_cidr
  ]

  nva_ssh_public_key = file(var.nva_ssh_public_key)

  freeform_tags = {
    Environment = "Shared"
    ManagedBy   = "OpenTofu"
    Layer       = "Hub-LZ"
  }
}

module "application_lz" {
  for_each = var.applications

  source = "../../modules/application-lz"

  compartment_id        = module.core_lz.compartments["NETWORK-CMP"].id
  drg_id                = module.core_lz.dynamic_routing_gateways["HUB-DRG"].id
  hub_drg_attachment_id = module.hub_lz.drg_attachment_id

  name     = each.key
  vcn_cidr = each.value.vcn_cidr
  web_cidr = each.value.web_cidr
  app_cidr = each.value.app_cidr
  db_cidr  = each.value.db_cidr

  freeform_tags = each.value.freeform_tags
}

output "application_lz" {
  description = "Application Landing Zone network resources."

  value = {
    for name, application in module.application_lz :
    name => application
  }
}

output "hub_lz" {
  description = "Centralized Hub Landing Zone network resources."
  value       = module.hub_lz
}

module "test_workload" {
  count  = var.deploy_test_workload ? 1 : 0
  source = "../../modules/test-workload"

  tenancy_ocid   = var.tenancy_ocid
  compartment_id = module.core_lz.compartments["APP-CMP"].id

  subnet_id = module.application_lz["App-Dev"].subnets["web"]
  nsg_ids   = [module.application_lz["App-Dev"].network_security_groups["web"]]

  name  = "App-Connectivity-Test"
  shape = "VM.Standard.E2.1.Micro"

  freeform_tags = {
    Environment = "Dev"
    ManagedBy   = "OpenTofu"
    Purpose     = "Temporary-Connectivity-Test"
  }
}

output "test_workload" {
  description = "Temporary application connectivity test VM."
  value = var.deploy_test_workload ? {
    instance_id         = module.test_workload[0].instance_id
    private_ip          = module.test_workload[0].private_ip
    availability_domain = module.test_workload[0].availability_domain
  } : null
}
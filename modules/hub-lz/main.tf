data "oci_core_services" "all" {}

locals {
  osn_service = one([
    for service in data.oci_core_services.all.services :
    service
    if can(regex(
      "^All .* Services In Oracle Services Network$",
      service.name
    ))
  ])
}

resource "oci_core_vcn" "this" {
  compartment_id = var.compartment_id
  display_name   = "${var.name}-VCN"
  dns_label      = lower(replace(var.name, "-", ""))
  cidr_blocks    = [var.vcn_cidr]
  freeform_tags  = var.freeform_tags
}

# The NAT Gateway uses this route table for forwarding translated traffic
# back toward the originating spoke CIDRs through the DRG.
resource "oci_core_route_table" "nat_egress" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-nat-egress-rt"

  dynamic "route_rules" {
    for_each = var.spoke_cidrs
    content {
      destination       = route_rules.value
      destination_type  = "CIDR_BLOCK"
      network_entity_id = var.drg_id
      description       = "Return traffic to spoke through the DRG"
    }
  }

  freeform_tags = var.freeform_tags
}

resource "oci_core_nat_gateway" "this" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-nat-gateway"
  block_traffic  = false
  route_table_id = oci_core_route_table.nat_egress.id
  freeform_tags  = var.freeform_tags
}

resource "oci_core_service_gateway" "this" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-service-gateway"

  services {
    service_id = local.osn_service.id
  }

  freeform_tags = var.freeform_tags
}

# This route table is associated with the Hub VCN DRG attachment.
# It controls packets entering the Hub VCN from the DRG.
resource "oci_core_route_table" "drg_ingress" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-drg-ingress-rt"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_nat_gateway.this.id
    description       = "Intended centralized Internet egress via Hub NAT Gateway"
  }

  route_rules {
    destination       = local.osn_service.cidr_block
    destination_type  = "SERVICE_CIDR_BLOCK"
    network_entity_id = oci_core_service_gateway.this.id
    description       = "Oracle Services Network access"
  }

  freeform_tags = var.freeform_tags
}

# Import VCN attachment routes so the Hub attachment's DRG route table
# learns spoke CIDRs for the return direction.
resource "oci_core_drg_route_distribution" "import_vcn_routes" {
  drg_id           = var.drg_id
  display_name     = "${var.name}-import-vcn-routes"
  distribution_type = "IMPORT"
  freeform_tags    = var.freeform_tags
}

resource "oci_core_drg_route_distribution_statement" "accept_vcn_routes" {
  drg_route_distribution_id = oci_core_drg_route_distribution.import_vcn_routes.id
  action                    = "ACCEPT"
  priority                  = 10
  match_criteria {
    match_type      = "DRG_ATTACHMENT_TYPE"
    attachment_type = "VCN"
  }
}

resource "oci_core_drg_route_table" "this" {
  drg_id                           = var.drg_id
  display_name                     = "${var.name}-drg-route-table"
  import_drg_route_distribution_id = oci_core_drg_route_distribution.import_vcn_routes.id
  freeform_tags                    = var.freeform_tags
}

resource "oci_core_drg_attachment" "this" {
  drg_id             = var.drg_id
  drg_route_table_id = oci_core_drg_route_table.this.id
  display_name       = "${var.name}-drg-attachment"

  network_details {
    type           = "VCN"
    id             = oci_core_vcn.this.id
    route_table_id = oci_core_route_table.drg_ingress.id
  }

  freeform_tags = var.freeform_tags
}

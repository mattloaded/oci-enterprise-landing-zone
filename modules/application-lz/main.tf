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

  freeform_tags = var.freeform_tags
}

resource "oci_core_security_list" "private" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-private-default"

  # Allow private application tiers to access public HTTP endpoints
  # through the centralized Hub NAT Gateway.
  egress_security_rules {
    destination      = "0.0.0.0/0"
    destination_type = "CIDR_BLOCK"
    protocol         = "6"

    tcp_options {
      min = 80
      max = 80
    }
    description = "Outbound HTTP through centralized Hub egress"
  }

  egress_security_rules {
    destination      = "0.0.0.0/0"
    destination_type = "CIDR_BLOCK"
    protocol         = "6"

    tcp_options {
      min = 443
      max = 443
    }
    description = "Outbound HTTPS through centralized Hub egress"
  }

  # OCI VCN DNS resolver.
  egress_security_rules {
    destination      = "169.254.169.254/32"
    destination_type = "CIDR_BLOCK"
    protocol         = "17"

    udp_options {
      min = 53
      max = 53
    }
    description = "DNS queries to OCI VCN resolver over UDP"
  }

  egress_security_rules {
    destination      = "169.254.169.254/32"
    destination_type = "CIDR_BLOCK"
    protocol         = "6"

    tcp_options {
      min = 53
      max = 53
    }
    description = "DNS queries to OCI VCN resolver over TCP"
  }
  freeform_tags = var.freeform_tags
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

resource "oci_core_route_table" "web" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-web-rt"

  route_rules {
    destination       = local.osn_service.cidr_block
    destination_type  = "SERVICE_CIDR_BLOCK"
    network_entity_id = oci_core_service_gateway.this.id
  }

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = var.drg_id
    description       = "Send Internet-bound traffic to the centralized Hub through the DRG"
  }



  freeform_tags = var.freeform_tags
}

resource "oci_core_route_table" "app" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-app-rt"

  route_rules {
    destination       = local.osn_service.cidr_block
    destination_type  = "SERVICE_CIDR_BLOCK"
    network_entity_id = oci_core_service_gateway.this.id
  }

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = var.drg_id
    description       = "Send Internet-bound traffic to the centralized Hub through the DRG"
  }

  freeform_tags = var.freeform_tags
}

resource "oci_core_route_table" "db" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-db-rt"

  route_rules {
    destination       = local.osn_service.cidr_block
    destination_type  = "SERVICE_CIDR_BLOCK"
    network_entity_id = oci_core_service_gateway.this.id
  }

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = var.drg_id
    description       = "Send Internet-bound traffic to the centralized Hub through the DRG"
  }

  freeform_tags = var.freeform_tags
}

resource "oci_core_subnet" "web" {
  compartment_id             = var.compartment_id
  vcn_id                     = oci_core_vcn.this.id
  display_name               = "${var.name}-web-subnet"
  dns_label                  = "web"
  cidr_block                 = var.web_cidr
  prohibit_internet_ingress  = true
  prohibit_public_ip_on_vnic = true
  route_table_id             = oci_core_route_table.web.id
  security_list_ids          = [oci_core_security_list.private.id]

  freeform_tags = var.freeform_tags
}

resource "oci_core_subnet" "app" {
  compartment_id             = var.compartment_id
  vcn_id                     = oci_core_vcn.this.id
  display_name               = "${var.name}-app-subnet"
  dns_label                  = "app"
  cidr_block                 = var.app_cidr
  prohibit_internet_ingress  = true
  prohibit_public_ip_on_vnic = true
  route_table_id             = oci_core_route_table.app.id
  security_list_ids          = [oci_core_security_list.private.id]

  freeform_tags = var.freeform_tags
}

resource "oci_core_subnet" "db" {
  compartment_id             = var.compartment_id
  vcn_id                     = oci_core_vcn.this.id
  display_name               = "${var.name}-db-subnet"
  dns_label                  = "db"
  cidr_block                 = var.db_cidr
  prohibit_internet_ingress  = true
  prohibit_public_ip_on_vnic = true
  route_table_id             = oci_core_route_table.db.id
  security_list_ids          = [oci_core_security_list.private.id]

  freeform_tags = var.freeform_tags
}

resource "oci_core_network_security_group" "web" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-web-nsg"

  freeform_tags = var.freeform_tags
}

resource "oci_core_network_security_group" "app" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-app-nsg"

  freeform_tags = var.freeform_tags
}

resource "oci_core_network_security_group" "db" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-db-nsg"

  freeform_tags = var.freeform_tags
}

# App tier accepts application traffic from the Web tier only.
resource "oci_core_network_security_group_security_rule" "app_from_web" {
  network_security_group_id = oci_core_network_security_group.app.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source                    = oci_core_network_security_group.web.id
  source_type               = "NETWORK_SECURITY_GROUP"
  description               = "Application traffic from Web tier"

  tcp_options {
    destination_port_range {
      min = 8080
      max = 8080
    }
  }
}


# Web tier can connect to the Application tier on TCP 8080.
resource "oci_core_network_security_group_security_rule" "web_to_app" {
  network_security_group_id = oci_core_network_security_group.web.id
  direction                 = "EGRESS"
  protocol                  = "6"
  destination               = oci_core_network_security_group.app.id
  destination_type          = "NETWORK_SECURITY_GROUP"
  description               = "Application traffic from Web tier to App tier"

  tcp_options {
    destination_port_range {
      min = 8080
      max = 8080
    }
  }
}


# App tier can connect to the Database tier on the configured DB port.
resource "oci_core_network_security_group_security_rule" "app_to_db" {
  network_security_group_id = oci_core_network_security_group.app.id
  direction                 = "EGRESS"
  protocol                  = "6"
  destination               = oci_core_network_security_group.db.id
  destination_type          = "NETWORK_SECURITY_GROUP"
  description               = "Database connection from App tier"

  tcp_options {
    destination_port_range {
      min = 1521
      max = 1521
    }
  }
}

# Database tier accepts connections from the App tier only.
resource "oci_core_network_security_group_security_rule" "db_from_app" {
  network_security_group_id = oci_core_network_security_group.db.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source                    = oci_core_network_security_group.app.id
  source_type               = "NETWORK_SECURITY_GROUP"
  description               = "Database connection from App tier"

  tcp_options {
    destination_port_range {
      min = 1521
      max = 1521
    }
  }
}

# Dedicated DRG route table for this application attachment.
# No cross-VCN or on-premises routes are added in this increment.
resource "oci_core_drg_route_table" "this" {
  drg_id       = var.drg_id
  display_name = "${var.name}-drg-route-table"
}

resource "oci_core_drg_route_table_route_rule" "default_to_hub" {
  drg_route_table_id         = oci_core_drg_route_table.this.id
  destination                = "0.0.0.0/0"
  destination_type           = "CIDR_BLOCK"
  next_hop_drg_attachment_id = var.hub_drg_attachment_id
}

resource "oci_core_drg_attachment" "this" {
  drg_id             = var.drg_id
  drg_route_table_id = oci_core_drg_route_table.this.id
  display_name       = "${var.name}-drg-attachment"

  network_details {
    type = "VCN"
    id   = oci_core_vcn.this.id
  }
}

data "oci_core_services" "all" {}

data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

data "oci_core_images" "ubuntu" {
  compartment_id           = var.tenancy_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "22.04"
  shape                    = var.nva_shape
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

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

resource "oci_core_internet_gateway" "this" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-internet-gateway"
  enabled        = true
  freeform_tags  = var.freeform_tags
}

# The NVA subnet's route table sends Internet traffic to the IGW
# and routes traffic destined for spokes back through the DRG.
resource "oci_core_route_table" "nva_public" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-nva-public-rt"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.this.id
    description       = "NVA Internet connectivity through the Internet Gateway"
  }

  dynamic "route_rules" {
    for_each = var.spoke_cidrs
    content {
      destination       = route_rules.value
      destination_type  = "CIDR_BLOCK"
      network_entity_id = var.drg_id
      description       = "Route traffic to application spokes through the DRG"
    }
  }

  freeform_tags = var.freeform_tags
}

resource "oci_core_security_list" "nva_public" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-nva-public-sl"

  egress_security_rules {
    destination      = "0.0.0.0/0"
    destination_type = "CIDR_BLOCK"
    protocol         = "all"
    description      = "Allow NVA outbound traffic"
  }

  freeform_tags = var.freeform_tags
}

resource "oci_core_subnet" "nva_public" {
  compartment_id             = var.compartment_id
  vcn_id                     = oci_core_vcn.this.id
  display_name               = "${var.name}-nva-public-subnet"
  dns_label                  = "nva"
  cidr_block                 = var.nva_subnet_cidr
  prohibit_public_ip_on_vnic = false
  prohibit_internet_ingress  = false
  route_table_id             = oci_core_route_table.nva_public.id
  security_list_ids          = [oci_core_security_list.nva_public.id]

  freeform_tags = var.freeform_tags
}

resource "oci_core_network_security_group" "nva" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-nva-nsg"

  freeform_tags = var.freeform_tags
}

# Temporary POC/demo access. Restrict this before production use.
resource "oci_core_network_security_group_security_rule" "nva_ssh" {
  network_security_group_id = oci_core_network_security_group.nva.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source                    = "0.0.0.0/0"
  source_type               = "CIDR_BLOCK"
  description               = "TEMPORARY POC: SSH access from anywhere"

  tcp_options {
    destination_port_range {
      min = 22
      max = 22
    }
  }
}

# Permit forwarded traffic arriving from application spokes.
resource "oci_core_network_security_group_security_rule" "nva_from_spokes" {
  for_each = toset(var.spoke_cidrs)

  network_security_group_id = oci_core_network_security_group.nva.id
  direction                 = "INGRESS"
  protocol                  = "all"
  source                    = each.value
  source_type               = "CIDR_BLOCK"
  description               = "Forwarded traffic from application spoke ${each.value}"
}

resource "oci_core_network_security_group_security_rule" "nva_egress" {
  network_security_group_id = oci_core_network_security_group.nva.id
  direction                 = "EGRESS"
  protocol                  = "all"
  destination               = "0.0.0.0/0"
  destination_type          = "CIDR_BLOCK"
  description               = "Allow NVA forwarded and outbound traffic"
}

resource "oci_core_instance" "nva" {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = var.compartment_id
  display_name        = "${var.name}-nva"
  shape               = var.nva_shape

  create_vnic_details {
    subnet_id              = oci_core_subnet.nva_public.id
    assign_public_ip       = true
    skip_source_dest_check = true
    nsg_ids                = [oci_core_network_security_group.nva.id]
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ubuntu.images[0].id
  }

  metadata = {
    ssh_authorized_keys = var.nva_ssh_public_key

    user_data = base64encode(<<-EOT
#!/bin/bash
set -e

# Enable IPv4 forwarding.
echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
sysctl -w net.ipv4.ip_forward=1

# Install persistent iptables support.
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y iptables-persistent

# Remove the default Ubuntu/OCI forwarding reject rule if present.
iptables -D FORWARD -j REJECT --reject-with icmp-host-prohibited || true

# Permit forwarding through the primary VNIC.
iptables -A FORWARD -i ens3 -j ACCEPT
iptables -A FORWARD -o ens3 -j ACCEPT

# Source NAT for traffic forwarded to the Internet.
iptables -t nat -A POSTROUTING -o ens3 -j MASQUERADE

# Persist firewall and NAT rules.
netfilter-persistent save
netfilter-persistent reload
EOT
    )
  }

  freeform_tags = var.freeform_tags
}

# Discover the NVA's primary VNIC and primary private IP.
data "oci_core_vnic_attachments" "nva" {
  compartment_id      = var.compartment_id
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  instance_id         = oci_core_instance.nva.id
}

data "oci_core_vnic" "nva" {
  vnic_id = data.oci_core_vnic_attachments.nva.vnic_attachments[0].vnic_id
}

data "oci_core_private_ips" "nva" {
  vnic_id = data.oci_core_vnic.nva.id
}

locals {
  nva_primary_private_ip = one([
    for private_ip in data.oci_core_private_ips.nva.private_ips :
    private_ip
    if private_ip.is_primary
  ])
}

# This route table controls traffic entering the Hub VCN from the DRG.
# Default Internet-bound traffic is sent to the NVA private IP.
resource "oci_core_route_table" "drg_ingress" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  display_name   = "${var.name}-drg-nva-ingress-rt"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = local.nva_primary_private_ip.id
    description       = "Forward spoke Internet-bound traffic to the NVA"
  }

  route_rules {
    destination       = local.osn_service.cidr_block
    destination_type  = "SERVICE_CIDR_BLOCK"
    network_entity_id = oci_core_service_gateway.this.id
    description       = "Oracle Services Network access through Service Gateway"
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

# Import VCN attachment routes so the Hub attachment learns spoke CIDRs.
resource "oci_core_drg_route_distribution" "import_vcn_routes" {
  drg_id            = var.drg_id
  display_name      = "${var.name}-import-vcn-routes"
  distribution_type = "IMPORT"

  freeform_tags = merge(var.freeform_tags, {
    "ocilz-terraform-module" = "networking/0.8.5"
  })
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

  freeform_tags = merge(var.freeform_tags, {
    "ocilz-terraform-module" = "networking/0.8.5"
  })
}

resource "oci_core_drg_attachment" "this" {
  drg_id             = var.drg_id
  drg_route_table_id = oci_core_drg_route_table.this.id
  display_name       = "${var.name}-drg-attachment"

  network_details {
    type = "VCN"
    id   = oci_core_vcn.this.id

    # This is the route-table association previously configured manually
    # in the OCI Console.
    route_table_id = oci_core_route_table.drg_ingress.id
  }

  freeform_tags = var.freeform_tags
}

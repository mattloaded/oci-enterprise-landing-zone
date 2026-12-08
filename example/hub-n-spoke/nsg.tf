resource "oci_core_network_security_group" "hub_nsg" {
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  vcn_id         = oci_core_vcn.hub_vcn.id
  display_name   = "Hub_NSG"
}

resource "oci_core_network_security_group" "spoke1_nsg" {
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  vcn_id         = oci_core_vcn.spoke1_vcn.id
  display_name   = "Spoke1_NSG"
}

resource "oci_core_network_security_group" "spoke2_nsg" {
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  vcn_id         = oci_core_vcn.spoke2_vcn.id
  display_name   = "Spoke2_NSG"
}

resource "oci_core_network_security_group" "spoke3_nsg" {
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  vcn_id         = oci_core_vcn.spoke3_vcn.id
  display_name   = "Spoke3_NSG"
}

#  network security group rules for hub nsg
resource "oci_core_network_security_group_security_rule" "hub_nsg_ingress_rule" {
  network_security_group_id = oci_core_network_security_group.hub_nsg.id
  direction                 = "INGRESS"
  protocol                  = "6" # TCP
  source                    = "0.0.0.0/0"
  source_type               = "CIDR_BLOCK"
  tcp_options {
    destination_port_range {
      max = 22
      min = 22
    }
  }
}

resource "oci_core_network_security_group_security_rule" "hub_nsg_icmp_ingress_rule" {
  network_security_group_id = oci_core_network_security_group.hub_nsg.id
  direction                 = "INGRESS"
  protocol                  = "1" # ICMP
  source                    = "10.0.0.0/8"
  source_type               = "CIDR_BLOCK"
}

resource "oci_core_network_security_group_security_rule" "allow_all_egress_hub" {
  network_security_group_id = oci_core_network_security_group.hub_nsg.id
  direction                 = "EGRESS"
  protocol                  = "all"
  destination               = "0.0.0.0/0"
  destination_type          = "CIDR_BLOCK"
}

#  network security group rules for hub spoke1
resource "oci_core_network_security_group_security_rule" "spoke1_nsg_ingress_rule" {
  network_security_group_id = oci_core_network_security_group.spoke1_nsg.id
  direction                 = "INGRESS"
  protocol                  = "6" # TCP
  source                    = "10.0.0.0/16"
  source_type               = "CIDR_BLOCK"
  tcp_options {
    destination_port_range {
      max = 22
      min = 22
    }
  }
}

resource "oci_core_network_security_group_security_rule" "spoke1_nsg_icmp_ingress_rule" {
  network_security_group_id = oci_core_network_security_group.spoke1_nsg.id
  direction                 = "INGRESS"
  protocol                  = "1" # ICMP
  source                    = "10.0.0.0/16"
  source_type               = "CIDR_BLOCK"
}

resource "oci_core_network_security_group_security_rule" "spoke1_all_spoke_nsg_ingress_rule" {
  network_security_group_id = oci_core_network_security_group.spoke1_nsg.id
  direction                 = "INGRESS"
  protocol                  = "all"
  source                    = "10.0.0.0/8"
  source_type               = "CIDR_BLOCK"
}

resource "oci_core_network_security_group_security_rule" "allow_all_egress_spoke1" {
  network_security_group_id = oci_core_network_security_group.spoke1_nsg.id
  direction                 = "EGRESS"
  protocol                  = "all"
  destination               = "0.0.0.0/0"
  destination_type          = "CIDR_BLOCK"
}

#  network security group rules for hub spoke2
resource "oci_core_network_security_group_security_rule" "spoke2_nsg_ingress_rule" {
  network_security_group_id = oci_core_network_security_group.spoke2_nsg.id
  direction                 = "INGRESS"
  protocol                  = "6" # TCP
  source                    = "10.0.0.0/16"
  source_type               = "CIDR_BLOCK"
  tcp_options {
    destination_port_range {
      max = 22
      min = 22
    }
  }
}

resource "oci_core_network_security_group_security_rule" "spoke2_nsg_icmp_ingress_rule" {
  network_security_group_id = oci_core_network_security_group.spoke2_nsg.id
  direction                 = "INGRESS"
  protocol                  = "1" # ICMP
  source                    = "10.0.0.0/16"
  source_type               = "CIDR_BLOCK"
}

resource "oci_core_network_security_group_security_rule" "spoke2_all_spoke_nsg_ingress_rule" {
  network_security_group_id = oci_core_network_security_group.spoke2_nsg.id
  direction                 = "INGRESS"
  protocol                  = "all"
  source                    = "10.0.0.0/8"
  source_type               = "CIDR_BLOCK"
}

resource "oci_core_network_security_group_security_rule" "allow_all_egress_spoke2" {
  network_security_group_id = oci_core_network_security_group.spoke2_nsg.id
  direction                 = "EGRESS"
  protocol                  = "all"
  destination               = "0.0.0.0/0"
  destination_type          = "CIDR_BLOCK"
}

#  network security group rules for hub spoke3
resource "oci_core_network_security_group_security_rule" "spoke3_nsg_ingress_rule" {
  network_security_group_id = oci_core_network_security_group.spoke3_nsg.id
  direction                 = "INGRESS"
  protocol                  = "6" # TCP
  source                    = "10.0.0.0/16"
  source_type               = "CIDR_BLOCK"
  tcp_options {
    destination_port_range {
      max = 22
      min = 22
    }
  }
}

resource "oci_core_network_security_group_security_rule" "spoke3_nsg_icmp_ingress_rule" {
  network_security_group_id = oci_core_network_security_group.spoke3_nsg.id
  direction                 = "INGRESS"
  protocol                  = "1" # ICMP
  source                    = "10.0.0.0/16"
  source_type               = "CIDR_BLOCK"
}

resource "oci_core_network_security_group_security_rule" "spoke3_all_spoke_nsg_ingress_rule" {
  network_security_group_id = oci_core_network_security_group.spoke3_nsg.id
  direction                 = "INGRESS"
  protocol                  = "all"
  source                    = "10.0.0.0/8"
  source_type               = "CIDR_BLOCK"
}

resource "oci_core_network_security_group_security_rule" "allow_all_egress_spoke3" {
  network_security_group_id = oci_core_network_security_group.spoke3_nsg.id
  direction                 = "EGRESS"
  protocol                  = "all"
  destination               = "0.0.0.0/0"
  destination_type          = "CIDR_BLOCK"
}
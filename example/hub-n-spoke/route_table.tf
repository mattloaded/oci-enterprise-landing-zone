resource "oci_core_route_table" "ig_route_table" {
  vcn_id         = oci_core_vcn.hub_vcn.id
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  display_name   = "IG_Route_Table"

  route_rules {
    destination       = "0.0.0.0/0"
    network_entity_id = oci_core_internet_gateway.hub_ig.id
  }
  route_rules {
    destination       = "10.1.0.0/16"
    network_entity_id = oci_core_drg.hub_drg.id
  }
  route_rules {
    destination       = "10.2.0.0/16"
    network_entity_id = oci_core_drg.hub_drg.id
  }
  route_rules {
    destination       = "10.3.0.0/16"
    network_entity_id = oci_core_drg.hub_drg.id
  }
}

resource "oci_core_route_table_attachment" "ig_route_table_attachment" {
  route_table_id = oci_core_route_table.ig_route_table.id
  subnet_id      = oci_core_subnet.hub_public_subnet.id
}

#  route table for private hub subnet to route traffic to spoke vcn's via drg
resource "oci_core_route_table" "hub_private_route_table" {
  vcn_id         = oci_core_vcn.hub_vcn.id
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  display_name   = "Hub_Private_Route_Table"

  route_rules {
    destination       = "0.0.0.0/0"
    network_entity_id = oci_core_nat_gateway.nat_gateway.id
  }
  route_rules {
    destination       = "10.1.0.0/16"
    network_entity_id = oci_core_drg.hub_drg.id
  }
  route_rules {
    destination       = "10.2.0.0/16"
    network_entity_id = oci_core_drg.hub_drg.id
  }
  route_rules {
    destination       = "10.3.0.0/16"
    network_entity_id = oci_core_drg.hub_drg.id
  }
}

resource "oci_core_route_table_attachment" "hub_private_route_table_attachment" {
  route_table_id = oci_core_route_table.hub_private_route_table.id
  subnet_id      = oci_core_subnet.hub_private_subnet.id
}

#  spoke 1 route table 
resource "oci_core_route_table" "spoke1_route_table" {
  vcn_id         = oci_core_vcn.spoke1_vcn.id
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  display_name   = "Spoke1_Route_Table"
  route_rules {
    destination       = "0.0.0.0/0"
    network_entity_id = oci_core_drg.hub_drg.id
  }
}

resource "oci_core_route_table_attachment" "spoke1_route_table_attachment" {
  route_table_id = oci_core_route_table.spoke1_route_table.id
  subnet_id      = oci_core_subnet.spoke1_private_subnet.id
}

#  spoke 2 route table 
resource "oci_core_route_table" "spoke2_route_table" {
  vcn_id         = oci_core_vcn.spoke2_vcn.id
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  display_name   = "Spoke2_Route_Table"

  route_rules {
    destination       = "0.0.0.0/0"
    network_entity_id = oci_core_drg.hub_drg.id
  }
}

resource "oci_core_route_table_attachment" "spoke2_route_table_attachment" {
  route_table_id = oci_core_route_table.spoke2_route_table.id
  subnet_id      = oci_core_subnet.spoke2_private_subnet.id
}

#  spoke 3 route table 
resource "oci_core_route_table" "spoke3_route_table" {
  vcn_id         = oci_core_vcn.spoke3_vcn.id
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  display_name   = "Spoke3_Route_Table"

  route_rules {
    destination       = "0.0.0.0/0"
    network_entity_id = oci_core_drg.hub_drg.id
  }
}

resource "oci_core_route_table_attachment" "spoke3_route_table_attachment" {
  route_table_id = oci_core_route_table.spoke3_route_table.id
  subnet_id      = oci_core_subnet.spoke3_private_subnet.id
}

# DRG transit route table 
resource "oci_core_drg_route_table" "drg_transit_route_table" {
  drg_id = oci_core_drg.hub_drg.id
  #   compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  display_name = "DRG_Transit_Route_Table"
}

resource "oci_core_drg_route_table_route_rule" "drg_hub_transit_route_table_rule" {
  destination_type           = "CIDR_BLOCK"
  drg_route_table_id         = oci_core_drg_route_table.drg_transit_route_table.id
  destination                = "0.0.0.0/0"
  next_hop_drg_attachment_id = oci_core_drg_attachment.hub_drg_attachment.id
}

resource "oci_core_drg_route_table_route_rule" "drg_spoke1_transit_route_table_rule" {
  destination_type           = "CIDR_BLOCK"
  drg_route_table_id         = oci_core_drg_route_table.drg_transit_route_table.id
  destination                = "10.1.0.0/16"
  next_hop_drg_attachment_id = oci_core_drg_attachment.spoke1_drg_attachment.id
}

resource "oci_core_drg_route_table_route_rule" "drg_spoke2_transit_route_table_rule" {
  destination_type           = "CIDR_BLOCK"
  drg_route_table_id         = oci_core_drg_route_table.drg_transit_route_table.id
  destination                = "10.2.0.0/16"
  next_hop_drg_attachment_id = oci_core_drg_attachment.spoke2_drg_attachment.id
}

resource "oci_core_drg_route_table_route_rule" "drg_spoke3_transit_route_table_rule" {
  destination_type           = "CIDR_BLOCK"
  drg_route_table_id         = oci_core_drg_route_table.drg_transit_route_table.id
  destination                = "10.3.0.0/16"
  next_hop_drg_attachment_id = oci_core_drg_attachment.spoke3_drg_attachment.id
}
resource "oci_core_nat_gateway" "nat_gateway" {
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  vcn_id         = oci_core_vcn.hub_vcn.id
  display_name   = "Hub_NAT_Gateway"
}

resource "oci_core_route_table" "hub_drg_route_table" {
  vcn_id         = oci_core_vcn.hub_vcn.id
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  display_name   = "Hub_DRG_Route_Table"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_nat_gateway.nat_gateway.id
  }
}
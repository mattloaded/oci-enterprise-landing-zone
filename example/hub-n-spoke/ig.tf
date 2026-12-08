resource "oci_core_internet_gateway" "hub_ig" {
  vcn_id         = oci_core_vcn.hub_vcn.id
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  display_name   = "Hub_IG"
  enabled        = true
  #   route_table_id = oci_core_route_table.hub_rt.id
}
resource "oci_core_drg" "hub_drg" {
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  display_name   = "Hub_DRG"
}

resource "oci_core_drg_attachment" "hub_drg_attachment" {
  display_name       = "Hub_DRG_Attachment"
  drg_id             = oci_core_drg.hub_drg.id
  vcn_id             = oci_core_vcn.hub_vcn.id
  drg_route_table_id = oci_core_drg_route_table.drg_transit_route_table.id
  #   compartment_id = oci_identity_compartment.hub_spoke_compartment.id
}

resource "oci_core_drg_attachment" "spoke1_drg_attachment" {
  display_name       = "Spoke1_DRG_Attachment"
  drg_id             = oci_core_drg.hub_drg.id
  vcn_id             = oci_core_vcn.spoke1_vcn.id
  drg_route_table_id = oci_core_drg_route_table.drg_transit_route_table.id
  #   compartment_id = oci_identity_compartment.hub_spoke_compartment.id
}

resource "oci_core_drg_attachment" "spoke2_drg_attachment" {
  display_name       = "Spoke2_DRG_Attachment"
  drg_id             = oci_core_drg.hub_drg.id
  vcn_id             = oci_core_vcn.spoke2_vcn.id
  drg_route_table_id = oci_core_drg_route_table.drg_transit_route_table.id
  #   compartment_id = oci_identity_compartment.hub_spoke_compartment.id
}

resource "oci_core_drg_attachment" "spoke3_drg_attachment" {
  display_name       = "Spoke3_DRG_Attachment"
  drg_id             = oci_core_drg.hub_drg.id
  vcn_id             = oci_core_vcn.spoke3_vcn.id
  drg_route_table_id = oci_core_drg_route_table.drg_transit_route_table.id
  #   compartment_id = oci_identity_compartment.hub_spoke_compartment.id
}

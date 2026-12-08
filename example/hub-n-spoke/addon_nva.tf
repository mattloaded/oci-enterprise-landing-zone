resource "oci_core_route_table" "hub_drg_nva_route_table" {
  depends_on     = [oci_core_instance.hub_vm]
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  vcn_id         = oci_core_vcn.hub_vcn.id

  display_name = "Hub_DRG_NVA_Route_Table"

  route_rules {
    destination      = "0.0.0.0/0"
    destination_type = "CIDR_BLOCK"

    network_entity_id = "ocid1.privateip.oc1.ap-mumbai-1.abrg6ljrsan2jpm7mxk5bb3ku6jvw6uc2xhxwc65khsj3ztbpzlmxuezyh5q"
  }
}

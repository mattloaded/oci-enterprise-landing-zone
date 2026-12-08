resource "oci_identity_compartment" "hub_spoke_compartment" {
  compartment_id = "ocid1.tenancy.oc1..aaaaaaaaqdiq2ti4ljj2ofj75cagmntkbdfb3v6r7pfpbhn2pymu2gcwmrjq"
  description    = "Compartment for Hub and Spoke"
  name           = "Hub_Spoke_Compartment"
  enable_delete  = true
}
resource "oci_core_vcn" "hub_vcn" {
  cidr_blocks    = ["10.0.0.0/16"]
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  display_name   = "Hub_VCN"
}

resource "oci_core_vcn" "spoke1_vcn" {
  cidr_blocks    = ["10.1.0.0/16"]
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  display_name   = "Spoke_1_VCN"
}

resource "oci_core_vcn" "spoke2_vcn" {
  cidr_blocks    = ["10.2.0.0/16"]
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  display_name   = "Spoke_2_VCN"
}

resource "oci_core_vcn" "spoke3_vcn" {
  cidr_blocks    = ["10.3.0.0/16"]
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  display_name   = "Spoke_3_VCN"
}

# Hub subnets
resource "oci_core_subnet" "hub_public_subnet" {
  vcn_id         = oci_core_vcn.hub_vcn.id
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  cidr_block     = "10.0.1.0/24"
  display_name   = "Hub_Public_Subnet"
}

resource "oci_core_subnet" "hub_private_subnet" {
  vcn_id         = oci_core_vcn.hub_vcn.id
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  cidr_block     = "10.0.2.0/24"
  display_name   = "Hub_Private_Subnet"
}

# Spoke subnets
resource "oci_core_subnet" "spoke1_private_subnet" {
  vcn_id         = oci_core_vcn.spoke1_vcn.id
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  cidr_block     = "10.1.2.0/24"
  display_name   = "Spoke_1_Private_Subnet"
}

resource "oci_core_subnet" "spoke2_private_subnet" {
  vcn_id         = oci_core_vcn.spoke2_vcn.id
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  cidr_block     = "10.2.2.0/24"
  display_name   = "Spoke_2_Private_Subnet"
}

resource "oci_core_subnet" "spoke3_private_subnet" {
  vcn_id         = oci_core_vcn.spoke3_vcn.id
  compartment_id = oci_identity_compartment.hub_spoke_compartment.id
  cidr_block     = "10.3.2.0/24"
  display_name   = "Spoke_3_Private_Subnet"
}
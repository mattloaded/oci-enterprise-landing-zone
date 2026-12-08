# variable "tenancy_ocid" {}
data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

variable "ssh_public_key_path" {
  default = "key/oci_key.pub"
}

locals {
  ssh_public_key = file(var.ssh_public_key_path)
}

data "oci_core_images" "ubuntu" {
  compartment_id           = var.tenancy_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "22.04"
  shape                    = "VM.Standard.E2.1.Micro"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

# hub bastion vm
resource "oci_core_instance" "hub_vm" {

  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = oci_identity_compartment.hub_spoke_compartment.id

  display_name = "hub-vm"
  shape        = "VM.Standard.E2.1.Micro"

  create_vnic_details {
    subnet_id              = oci_core_subnet.hub_public_subnet.id
    assign_public_ip       = true
    skip_source_dest_check = true

    nsg_ids = [
      oci_core_network_security_group.hub_nsg.id
    ]
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ubuntu.images[0].id
  }

  metadata = {
    ssh_authorized_keys = local.ssh_public_key
    user_data = base64encode(<<-EOT
#!/bin/bash

# Enable routing
echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
sysctl -w net.ipv4.ip_forward=1

# Install persistence package
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y iptables-persistent

# Remove OCI image forward reject rule if present
iptables -D FORWARD -j REJECT --reject-with icmp-host-prohibited || true

# Allow forwarding
iptables -A FORWARD -i ens3 -j ACCEPT
iptables -A FORWARD -o ens3 -j ACCEPT

# NAT
iptables -t nat -A POSTROUTING -o ens3 -j MASQUERADE

# Persist rules
netfilter-persistent save
netfilter-persistent reload
EOT
    )
  }
}

# spoke1 vm
resource "oci_core_instance" "spoke1_vm" {

  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = oci_identity_compartment.hub_spoke_compartment.id

  display_name = "spoke1-vm"
  shape        = "VM.Standard.E2.1.Micro"

  create_vnic_details {
    subnet_id        = oci_core_subnet.spoke1_private_subnet.id
    assign_public_ip = false

    nsg_ids = [
      oci_core_network_security_group.spoke1_nsg.id
    ]
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ubuntu.images[0].id
  }

  metadata = {
    ssh_authorized_keys = local.ssh_public_key
  }
}

# spoke2 vm
resource "oci_core_instance" "spoke2_vm" {
  count               = 0
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = oci_identity_compartment.hub_spoke_compartment.id

  display_name = "spoke2-vm"
  shape        = "VM.Standard.E2.1.Micro"

  create_vnic_details {
    subnet_id        = oci_core_subnet.spoke2_private_subnet.id
    assign_public_ip = false

    nsg_ids = [
      oci_core_network_security_group.spoke2_nsg.id
    ]
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ubuntu.images[0].id
  }

  metadata = {
    ssh_authorized_keys = local.ssh_public_key
  }
}

# spoke3 vm
resource "oci_core_instance" "spoke3_vm" {
  count               = 0
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = oci_identity_compartment.hub_spoke_compartment.id

  display_name = "spoke3-vm"
  shape        = "VM.Standard.E2.1.Micro"

  create_vnic_details {
    subnet_id        = oci_core_subnet.spoke3_private_subnet.id
    assign_public_ip = false

    nsg_ids = [
      oci_core_network_security_group.spoke3_nsg.id
    ]
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ubuntu.images[0].id
  }

  metadata = {
    ssh_authorized_keys = local.ssh_public_key
  }
}
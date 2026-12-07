output "vcn_id" {
  description = "Application VCN OCID."
  value       = oci_core_vcn.this.id
}

output "vcn_cidr" {
  description = "Application VCN CIDR."
  value       = var.vcn_cidr
}

output "subnets" {
  description = "Application subnet OCIDs."
  value = {
    web = oci_core_subnet.web.id
    app = oci_core_subnet.app.id
    db  = oci_core_subnet.db.id
  }
}

output "network_security_groups" {
  description = "Application tier NSG OCIDs."
  value = {
    web = oci_core_network_security_group.web.id
    app = oci_core_network_security_group.app.id
    db  = oci_core_network_security_group.db.id
  }
}

output "service_gateway_id" {
  description = "Service Gateway OCID."
  value       = oci_core_service_gateway.this.id
}

output "drg_attachment_id" {
  description = "DRG attachment OCID."
  value       = oci_core_drg_attachment.this.id
}
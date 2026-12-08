
output "vcn_id" {
  description = "Hub VCN OCID."
  value       = oci_core_vcn.this.id
}

output "nva_instance_id" {
  description = "Ubuntu NVA compute instance OCID."
  value       = oci_core_instance.nva.id
}

output "nva_private_ip" {
  description = "Primary private IPv4 address of the Ubuntu NVA."
  value       = local.nva_primary_private_ip.ip_address
}

output "nva_public_ip" {
  description = "Public IPv4 address of the Ubuntu NVA."
  value       = oci_core_instance.nva.public_ip
}

output "nva_subnet_id" {
  description = "Public subnet hosting the Ubuntu NVA."
  value       = oci_core_subnet.nva_public.id
}

output "nva_nsg_id" {
  description = "Network Security Group attached to the Ubuntu NVA."
  value       = oci_core_network_security_group.nva.id
}

output "service_gateway_id" {
  description = "Hub Service Gateway OCID."
  value       = oci_core_service_gateway.this.id
}

output "drg_attachment_id" {
  description = "Hub VCN DRG attachment OCID."
  value       = oci_core_drg_attachment.this.id
}

output "drg_route_table_id" {
  description = "DRG route table associated with the Hub attachment."
  value       = oci_core_drg_route_table.this.id
}

output "drg_ingress_route_table_id" {
  description = "Hub VCN route table sending DRG ingress traffic to the NVA."
  value       = oci_core_route_table.drg_ingress.id
}

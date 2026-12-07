output "vcn_id" {
  description = "Hub VCN OCID."
  value       = oci_core_vcn.this.id
}

output "nat_gateway_id" {
  description = "Central Hub NAT Gateway OCID."
  value       = oci_core_nat_gateway.this.id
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
  description = "Hub VCN route table used for traffic entering from the DRG."
  value       = oci_core_route_table.drg_ingress.id
}

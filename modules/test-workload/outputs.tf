output "instance_id" {
  description = "Test workload compute instance OCID."
  value       = oci_core_instance.this.id
}

output "private_ip" {
  description = "Private IP address of the test workload."
  value       = oci_core_instance.this.private_ip
}

output "availability_domain" {
  description = "Availability domain of the test workload."
  value       = oci_core_instance.this.availability_domain
}
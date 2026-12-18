output "application_compartment_id" {
  description = "OCID of the provisioned application compartment."
  value       = oci_identity_compartment.application.id
}

output "application_compartment_name" {
  description = "Name of the provisioned application compartment."
  value       = oci_identity_compartment.application.name
}

output "parent_compartment_id" {
  description = "OCID of the selected environment root compartment."
  value       = local.parent_compartment_id
}

output "application_name" {
  description = "Application associated with this compartment."
  value       = var.application_name
}

output "environment" {
  description = "Environment associated with this compartment."
  value       = var.environment
}

output "request_id" {
  description = "GitHub onboarding request identifier."
  value       = var.request_id
}

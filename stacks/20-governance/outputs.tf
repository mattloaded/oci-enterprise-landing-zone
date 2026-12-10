output "governance_tag_namespace_id" {
  description = "OCID of the governance tag namespace."
  value       = oci_identity_tag_namespace.governance.id
}

output "governance_tag_namespace_name" {
  description = "Name of the governance tag namespace."
  value       = oci_identity_tag_namespace.governance.name
}

output "governance_tag_ids" {
  description = "OCIDs of the governance tag definitions."
  value = {
    for key, tag in oci_identity_tag.governance :
    key => tag.id
  }
}

output "compute_quota_policy_id" {
  description = "OCID of the application Compute quota."
  value       = oci_limits_quota.compute_quotas.id
}

output "compute_quota_policy_name" {
  description = "Name of the application Compute quota."
  value       = oci_limits_quota.compute_quotas.name
}

output "e2_micro_quota_names" {
  description = "OCI-supported quota names for VM.Standard.E2.1.Micro."
  value       = data.oci_core_shapes.e2_micro.shapes[0].quota_names
}

output "e2_micro_default_ocpus" {
  description = "Default OCPU count for VM.Standard.E2.1.Micro."
  value       = data.oci_core_shapes.e2_micro.shapes[0].ocpus
}
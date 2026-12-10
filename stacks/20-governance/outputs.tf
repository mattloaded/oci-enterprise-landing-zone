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
  description = "OCID of the application Compute quota policy."
  value       = oci_identity_policy.compute_quotas.id
}

output "compute_quota_policy_name" {
  description = "Name of the application Compute quota policy."
  value       = oci_identity_policy.compute_quotas.name
}

output "application_policy_ids" {
  description = "OCIDs of the application IAM policies."

  value = {
    for key, policy in oci_identity_policy.application :
    key => policy.id
  }
}

output "application_policy_names" {
  description = "Names of the application IAM policies."

  value = {
    for key, policy in oci_identity_policy.application :
    key => policy.name
  }
}
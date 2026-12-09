output "application_groups" {
  description = "Application IAM groups managed by this stack."

  value = {
    for key, group in oci_identity_group.application :
    key => {
      id   = group.id
      name = group.name
    }
  }
}

output "application_memberships" {
  description = "Application IAM memberships managed by this stack."

  value = {
    for key, membership in oci_identity_user_group_membership.application :
    key => {
      id       = membership.id
      user_id  = membership.user_id
      group_id = membership.group_id
    }
  }
}

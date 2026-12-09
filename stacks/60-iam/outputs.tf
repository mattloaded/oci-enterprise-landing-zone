output "iam_users" {
  description = "Created IAM users and their assigned approved roles."
  value = {
    for username, user in oci_identity_user.this :
    username => {
      user_id = user.id
      role    = var.users[username].role
    }
  }
}

output "iam_group_memberships" {
  description = "Created user-to-group membership IDs."
  value = {
    for username, membership in oci_identity_user_group_membership.this :
    username => membership.id
  }
}
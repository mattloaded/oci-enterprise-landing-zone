variable "tenancy_ocid" {
  description = "OCI tenancy OCID."
  type        = string
}

variable "memberships" {
  description = "Approved application role assignments for existing OCI IAM users."

  type = map(object({
    username    = string
    application = string
    role        = string
  }))

  default = {}

  validation {
    condition = alltrue([
      for membership in values(var.memberships) :
      contains(["app_dev", "app_test"], membership.application)
    ])
    error_message = "Application must be app_dev or app_test."
  }

  validation {
    condition = alltrue([
      for membership in values(var.memberships) :
      contains(["developer", "operator", "read_only"], membership.role)
    ])
    error_message = "Role must be developer, operator, or read_only."
  }

  validation {
    condition = alltrue([
      for membership in values(var.memberships) :
      length(trimspace(membership.username)) > 0
    ])
    error_message = "Username cannot be empty."
  }

  validation {
    condition = length(distinct([
      for membership in values(var.memberships) :
      "${lower(membership.username)}|${membership.application}"
    ])) == length(var.memberships)

    error_message = "A user can have only one application role per application in a request."
  }
}

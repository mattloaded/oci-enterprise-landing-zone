variable "tenancy_ocid" {
  description = "OCI tenancy OCID."
  type        = string
}

variable "region" {
  description = "OCI region."
  type        = string
  default     = "ap-mumbai-1"
}

variable "users" {
  description = "New IAM users and their approved platform role."
  type = map(object({
    description = string
    email       = optional(string)
    role        = string
  }))
  default = {}

  validation {
    condition = alltrue([
      for user in values(var.users) :
      contains([
        "network_administrator",
        "security_administrator",
        "auditor",
        "cost_administrator",
        "database_administrator"
      ], user.role)
    ])
    error_message = "Role must be one of the five approved platform roles."
  }
}
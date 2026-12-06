
variable "oci_profile" {
  description = "Profile name from the local OCI CLI config file"
  type        = string
  default     = "DEFAULT"
}

variable "region" {
  description = "OCI deployment region"
  type        = string
}

variable "service_label" {
  description = "Short prefix for landing zone resources"
  type        = string
  default     = "ocipoc"

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9]{1,14}$", var.service_label))
    error_message = "Use 2-15 alphanumeric characters, beginning with a letter."
  }
}


variable "tenancy_ocid" {
  description = "OCI tenancy OCID"
  type        = string
}

variable "user_ocid" {
  description = "OCI API signing user OCID"
  type        = string
  sensitive   = true
}

variable "fingerprint" {
  description = "OCI API signing key fingerprint"
  type        = string
  sensitive   = true
}

variable "private_key_path" {
  description = "Local path to the OCI API signing private key"
  type        = string
}

variable "private_key_password" {
  description = "Private key passphrase, if configured"
  type        = string
  sensitive   = true
  default     = ""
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



variable "network_admin_email_endpoints" {
  description = "Email recipients for network notifications"
  type        = list(string)
}

variable "security_admin_email_endpoints" {
  description = "Email recipients for security notifications"
  type        = list(string)
}


variable "nva_ssh_public_key" {
  description = "SSH public key used to access the Ubuntu NVA."
  type        = string
}

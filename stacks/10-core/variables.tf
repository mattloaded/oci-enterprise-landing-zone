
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

variable "deploy_test_workload" {
  description = "Deploy the temporary application connectivity test VM."
  type        = bool
  default     = true
}

# Modular Application Onboarding (MAO) variables
variable "applications" {
  description = "Application Landing Zones to deploy."

  type = map(object({
    vcn_cidr      = string
    web_cidr      = string
    app_cidr      = string
    db_cidr       = string
    freeform_tags = map(string)
  }))

  default = {
    "App-Dev" = {
      vcn_cidr = "10.20.0.0/16"
      web_cidr = "10.20.0.0/20"
      app_cidr = "10.20.16.0/20"
      db_cidr  = "10.20.32.0/20"

      freeform_tags = {
        Environment = "Dev"
        ManagedBy   = "OpenTofu"
        Layer       = "Application-LZ"
      }
    },
    "App-Test" = {
      vcn_cidr = "10.30.0.0/16"
      web_cidr = "10.30.0.0/20"
      app_cidr = "10.30.16.0/20"
      db_cidr  = "10.30.32.0/20"

      freeform_tags = {
        Environment = "Test"
        ManagedBy   = "OpenTofu"
        Layer       = "Application-LZ"
      }
    }
  }
}
# Core Landing Zone compartment deletion control
variable "enable_cmp_delete" {
  description = "Whether Core Landing Zone compartments should be physically deleted when destroyed."
  type        = bool
  default     = false
}

variable "tenancy_ocid" {
  description = "The OCID of the tenancy."
  type        = string
  default     = null
}

variable "user_ocid" {
  description = "The OCID of the user."
  type        = string
  default     = null
}

variable "fingerprint" {
  description = "The fingerprint of the user's SSH key."
  type        = string
  default     = null
}

variable "private_key_path" {
  description = "The path to the user's private SSH key."
  type        = string
  default     = null
}

variable "region" {
  description = "The region where the resources will be created."
  type        = string
  default     = null
}

variable "config_file_profile" {
  description = "The profile name in the OCI config file."
  type        = string
  default     = null
}

variable "config_file" {
  description = "The path to the OCI config file."
  type        = string
  default     = null
}
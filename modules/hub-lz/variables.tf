variable "compartment_id" {
  description = "Compartment OCID for Hub network resources."
  type        = string
}

variable "drg_id" {
  description = "Existing Core Landing Zone DRG OCID."
  type        = string
}

variable "name" {
  description = "Hub environment name."
  type        = string
  default     = "Network-Hub"
}

variable "vcn_cidr" {
  description = "Hub VCN IPv4 CIDR."
  type        = string
  default     = "10.10.0.0/16"
}

variable "freeform_tags" {
  description = "Tags applied to Hub resources."
  type        = map(string)
  default     = {}
}

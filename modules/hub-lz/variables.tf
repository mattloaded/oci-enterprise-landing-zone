
variable "tenancy_ocid" {
  description = "OCI tenancy OCID, used to discover availability domains and Ubuntu images."
  type        = string
}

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

variable "nva_subnet_cidr" {
  description = "Public subnet CIDR hosting the Ubuntu NVA."
  type        = string
  default     = "10.10.1.0/24"
}

variable "spoke_cidrs" {
  description = "IPv4 CIDR ranges of application spokes attached to the shared DRG."
  type        = list(string)
  default     = []
}

variable "nva_shape" {
  description = "Compute shape for the Ubuntu NVA."
  type        = string
  default     = "VM.Standard.E2.1.Micro"
}

variable "nva_ssh_public_key" {
  description = "SSH public key authorized to access the Ubuntu NVA."
  type        = string

  validation {
    condition     = length(trimspace(var.nva_ssh_public_key)) > 0
    error_message = "Provide an SSH public key for NVA access."
  }
}

variable "freeform_tags" {
  description = "Tags applied to Hub resources."
  type        = map(string)
  default     = {}
}

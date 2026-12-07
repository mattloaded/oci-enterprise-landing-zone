variable "compartment_id" {
  description = "Network compartment OCID from the Core Landing Zone."
  type        = string
}

variable "drg_id" {
  description = "DRG OCID created by the Core Landing Zone."
  type        = string
}

variable "hub_drg_attachment_id" {
  description = "Hub VCN DRG attachment OCID used as the centralized egress next hop."
  type        = string
}

variable "name" {
  description = "Application environment name."
  type        = string
}

variable "vcn_cidr" {
  description = "Application VCN CIDR."
  type        = string
  default     = "10.20.0.0/16"
}

variable "web_cidr" {
  description = "Web tier subnet CIDR."
  type        = string
  default     = "10.20.0.0/20"
}

variable "app_cidr" {
  description = "Application tier subnet CIDR."
  type        = string
  default     = "10.20.16.0/20"
}

variable "db_cidr" {
  description = "Database tier subnet CIDR."
  type        = string
  default     = "10.20.32.0/20"
}

variable "freeform_tags" {
  description = "Tags applied to Application LZ resources."
  type        = map(string)
  default     = {}
}
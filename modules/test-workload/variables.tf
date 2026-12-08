variable "tenancy_ocid" {
  description = "OCI tenancy OCID used to discover availability domains and images."
  type        = string
}

variable "compartment_id" {
  description = "Application compartment OCID."
  type        = string
}

variable "subnet_id" {
  description = "Existing private Web subnet OCID."
  type        = string
}

variable "nsg_ids" {
  description = "Existing Web tier NSG OCIDs."
  type        = list(string)
}

variable "name" {
  description = "Test workload instance name."
  type        = string
  default     = "App-Connectivity-Test"
}

variable "shape" {
  description = "OCI compute shape for the test instance."
  type        = string
  default     = "VM.Standard.E2.1.Micro"
}

variable "freeform_tags" {
  description = "Tags applied to the test instance."
  type        = map(string)
  default     = {}
}
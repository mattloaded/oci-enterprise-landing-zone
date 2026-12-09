variable "tenancy_ocid" {
  description = "OCI tenancy OCID."
  type        = string
}

variable "app_dev_compartment_ocid" {
  description = "OCID of the APP-DEV-CMP compartment."
  type        = string
}

variable "app_test_compartment_ocid" {
  description = "OCID of the APP-TEST-CMP compartment."
  type        = string
}

variable "top_compartment_ocid" {
  description = "OCID of the TOP-CMP compartment."
  type        = string
}
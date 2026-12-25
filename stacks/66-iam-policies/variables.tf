variable "tenancy_ocid" {
  description = "OCI tenancy OCID."
  type        = string
}

variable "app_dev_compartment_ocid" {
  description = "OCID of the APP-DEV-CMP compartment."
  type        = string
  default     = "ocid1.compartment.oc1..aaaaaaaao5o6poeh4uu7kpjwbizssdqmpdkq5j3f2myhqgzcyed3cfuddfrq"
}

variable "app_test_compartment_ocid" {
  description = "OCID of the APP-TEST-CMP compartment."
  type        = string
  default     = "ocid1.compartment.oc1..aaaaaaaaj25c7ubxymemsoge56d4i3ffx2hvxzrif5pm6bedpx6h3jooix3q"
}

variable "top_compartment_ocid" {
  description = "OCID of the TOP-CMP compartment."
  type        = string
  default     = "ocid1.compartment.oc1..aaaaaaaaau5fanra3yf444ta63wvn3kjyut2qlqnrfdugvxzinjqeremq2ta"
}
variable "tenancy_ocid" {
  description = "OCI tenancy OCID. Parent of all environment compartments."
  type        = string
}

variable "compartments" {
  description = "Environment compartments keyed by stable logical identifiers."

  type = map(object({
    name        = string
    description = string
    environment = string
  }))

  validation {
    condition = (
      length(setsubtract(
        toset(keys(var.compartments)),
        toset(["poc", "dev", "nonprod", "prod"])
      )) == 0 &&
      length(setsubtract(
        toset(["poc", "dev", "nonprod", "prod"]),
        toset(keys(var.compartments))
      )) == 0
    )

    error_message = "compartments must contain exactly these keys: poc, dev, nonprod, prod."
  }

  validation {
    condition = alltrue([
      for compartment in values(var.compartments) :
      trimspace(compartment.name) != "" &&
      trimspace(compartment.description) != "" &&
      trimspace(compartment.environment) != ""
    ])

    error_message = "Every compartment must have a non-empty name, description, and environment."
  }
}

variable "common_tags" {
  description = "Common freeform tags applied to all environment compartments."

  type = map(string)

  default = {
    ManagedBy = "OpenTofu"
    Project   = "OCI-Landing-Zone-POC"
    Layer     = "Compartment-Foundation"
  }
}

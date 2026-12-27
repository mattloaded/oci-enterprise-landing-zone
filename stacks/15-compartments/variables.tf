variable "tenancy_ocid" {
  description = "OCI tenancy OCID. Parent of all environment compartments."
  type        = string
}

# Physical deletion is disabled by default.
# The dedicated destroy-plan workflow explicitly enables it.
variable "enable_delete" {
  description = "Whether Stack 15 compartments should be physically deleted when destroyed."
  type        = bool
  default     = false
}

variable "compartments" {
  description = "Environment compartments keyed by stable logical identifiers."

  type = map(object({
    name        = string
    description = string
    environment = string
  }))

  # Safe non-secret defaults allow the compartment plan workflow to run
  # without committing a local terraform.tfvars file.
  default = {
    poc = {
      name        = "poc-cmp"
      description = "Parent compartment for proof-of-concept workloads."
      environment = "POC"
    }
    dev = {
      name        = "dev-cmp"
      description = "Development environment compartment."
      environment = "Dev"
    }
    nonprod = {
      name        = "nonprod-cmp"
      description = "Non-production environment compartment."
      environment = "NonProd"
    }
    prod = {
      name        = "prod-cmp"
      description = "Production environment compartment."
      environment = "Prod"
    }
  }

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
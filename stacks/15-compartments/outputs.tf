output "compartments" {
  description = "Environment compartments keyed by stable logical identifier."

  value = {
    for key, compartment in oci_identity_compartment.environment :
    key => {
      id   = compartment.id
      name = compartment.name
    }
  }
}

output "compartment_ids" {
  description = "Environment compartment OCIDs keyed by stable logical identifier."

  value = {
    for key, compartment in oci_identity_compartment.environment :
    key => compartment.id
  }
}
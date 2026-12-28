# Platform compartment foundation

Own exactly four environment root compartments directly beneath the tenancy root: `poc-cmp`, `dev-cmp`, `nonprod-cmp` and `prod-cmp`. Application child compartments are owned by the Application Landing Zone factory.

Implementation: `stacks/15-compartments`. The stable map keys are `poc`, `dev`, `nonprod`, `prod`; the state key is `landing-zone/15-compartments/terraform.tfstate`.

The Stack 15 remote state was inspected after the POC cleanup and reported empty. The OCI environment compartments were also reported absent. This does not authorize automatic recreation. Any future deployment requires a reviewed plan, protected apply and verification.

The dedicated backend compartment and Object Storage bucket are separate protected dependencies. See [ADR-0005](../../00-architecture/architecture-decisions/0005-compartment-factory-contract.md).

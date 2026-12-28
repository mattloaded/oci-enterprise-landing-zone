# Dependency and integration model

```text
Platform: environment roots (15), core/shared DRG+hub (10), platform IAM (60),
         governance (20), observability and security
                    |
          published IDs and contracts
                    v
Application: intake -> application compartment (16, request state)
              -> application IAM (65)
              -> application network/spoke (target module)
              -> optional components
                    |
           workload verification
```

## Dependency rules
1. Stack 15 environment root IDs are prerequisites for Stack 16 application compartments.
2. Stack 16 consumes the selected root OCID; it does not create or rename environment roots.
3. Application IAM and networking consume the verified application compartment OCID.
4. Application VCNs consume platform-published DRG/hub identifiers and approved route/security contracts.
5. Platform governance and security policies apply across both layers.
6. Optional components consume application compartment, identity, network and approved image contracts.
7. Parent orchestration waits for child outputs and verification.

## Integration contract
Modules publish documented/versioned outputs. Use explicit workflow artifacts or read-only remote-state outputs. Do not let one stack edit another stack's backend configuration or state. Record source commit, request ID, plan run, artifact identity, approval and apply result.

## State-key convention
- Stack 10: `landing-zone/10-core/terraform.tfstate`
- Stack 15: `landing-zone/15-compartments/terraform.tfstate`
- Stack 16: `landing-zone/16-application-compartments/<request-id-lowercase>/terraform.tfstate`
- Stack 20: `landing-zone/20-governance/terraform.tfstate`
- Stack 60: `landing-zone/60-iam/terraform.tfstate`
- Stack 65: `landing-zone/65-app-iam/terraform.tfstate`
- Stack 66: `landing-zone/66-iam-policies/terraform.tfstate`

Verify each backend file before any operation. Preserve the backend compartment, bucket and all state objects.

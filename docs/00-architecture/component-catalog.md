# Component catalogue

| Component | Layer | Repository implementation | Responsibility | Status |
|---|---|---|---|---|
| Environment compartment foundation | Platform | `stacks/15-compartments` | Four environment roots and IDs | Code implemented; tenancy cleaned |
| Core foundation / DRG | Platform | `stacks/10-core` | Core LZ and shared network dependencies | Historical POC code; redesign/pipeline work pending |
| Shared hub networking | Platform | `modules/hub-lz`, `stacks/10-core` | Hub, DRG integration, routing and egress | Historical POC implementation; target review required |
| Application compartment factory | Application | `stacks/16-application-compartments` | One child compartment per request | Code/workflows implemented |
| Application onboarding | Application | `config/onboarding`, `scripts`, workflows | Intake, generation and validation | Implemented; provisioning is separate |
| Platform IAM | Platform | `stacks/60-iam` | Platform identities and memberships | Code/workflows exist; tenancy cleaned |
| Application IAM | Application | `stacks/65-app-iam` | Application roles and memberships | Partial; legacy POC scope |
| IAM policy management | Cross-cutting | `stacks/66-iam-policies`, `policies/` | Policy deployment and validation | Partial |
| Governance | Platform | `stacks/20-governance` | Tags, quotas and guardrails | Code/workflows exist; baseline redesign needed |
| Observability | Platform | `stacks/10-core/flow-logs.tf` | Flow logs and central delivery | Historical POC code; target pending |
| Policy as Code | Cross-cutting | `scripts/validate_policies.py` | Custom IAM policy rules | Initial Python validator; OPA/Conftest planned |
| IaC scanning | Cross-cutting | Future CI integration | IaC misconfiguration scanning | Planned |
| Code/dependency/secrets scanning | Cross-cutting | Future CI integration | Repository/supply-chain checks | Planned |
| Golden Image Factory | Optional | `stacks/70-image-pipeline` | Build, scan, approve and distribute images | Placeholder/planned |

Every production module must document owner, prerequisites, inputs, outputs, resource ownership, state key, workflows, security controls, lifecycle and recovery.

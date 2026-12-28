# Capability status

**Original documentation baseline:** repository branch `main` at commit `716e681080b82858be7a73bf68984dfb2f94e10d` (28 December 2026). This status table is maintained as capabilities evolve. OCI infrastructure cleanup was confirmed through OCI Resource Explorer. The dedicated backend compartment, Object Storage bucket and remote state are retained.

| Capability | Repository evidence | Status | Qualification |
|---|---|---|---|
| Environment compartment foundation | `stacks/15-compartments`, plan/apply workflows | Implemented in code | Stack 15 state inspected empty after cleanup; no live roots assumed |
| Application onboarding intake | Issue Form, generator, schema, validator, tests, workflows | Implemented | Intake does not itself provision OCI |
| Application compartment factory | `stacks/16-application-compartments`, plan/apply workflows | Implemented in code | Request-specific state; OCI resources cleaned |
| Core LZ/shared networking | `stacks/10-core`, `modules/hub-lz` | Historical POC code / redesign required | Former OCI resources cleaned; no active Stack 10 plan workflow in current workflow set |
| Governance | `stacks/20-governance` and workflows | Code implemented; baseline redesign required | Historical tag/quota deployments are not current live state |
| Platform IAM | `stacks/60-iam` and workflows | Code implemented | Live resources cleaned; review identity scope before reuse |
| Application IAM | `stacks/65-app-iam` | Partially implemented | Earlier roles are POC/legacy scoped |
| IAM policy management | `stacks/66-iam-policies`, `policies/`, Python validator | Partially implemented | Narrow validator, not a complete OCI IAM parser |
| OPA/Conftest | Future integration | Planned | Policy rules, tests, exceptions and enforcement lifecycle |
| Checkov IaC scan | `.github/workflows/security-observations.yml` | Observational pilot implemented | Checkov 3.4.18 scans active stacks; findings are non-blocking |
| Secrets scanning | `.github/workflows/security-observations.yml` | Observational pilot implemented | Gitleaks v8.30.1 scans Git history; redacted findings are non-blocking |
| Dependency/source scanning | Future integration | Planned | Select based on languages and dependencies |
| Unified pipeline security gates | `landing-zone-pr-validation.yml` plus security observations | Partially implemented | OpenTofu/policy checks are required; scanner findings are report-only |
| OCI Cloud Guard | ADR-0004 | Optional / disabled in POC | No current enablement implied |
| Golden Image Factory | `stacks/70-image-pipeline` placeholder | Planned | Build/scan/approve/publish lifecycle absent |
| End-to-end orchestration | No complete parent workflow | Planned | Compartment, network, IAM, governance and verification not unified |

"Implemented in code" does not mean deployed in the cleaned tenancy. A successful plan is not an apply; a historical apply is not proof of current resources.
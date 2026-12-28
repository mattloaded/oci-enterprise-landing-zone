# Checkov and Landing Zone security policy backlog

## Purpose

This backlog defines proposed security controls for the Platform and Application Landing Zones. It is a planning catalogue, not a statement that these controls already exist or are enforced.

The identifiers below are repository-level identifiers, not Checkov rule IDs. For each control:

1. Reuse a built-in Checkov policy when its behavior accurately matches the requirement.
2. Add a custom Checkov check when the requirement is expressible as a supported resource or configuration check.
3. Use OPA/Conftest, existing Python validators, plan-level analysis or runtime verification when a control requires policy semantics, cross-resource relationships, cross-stack context or live OCI evidence.
4. Include positive and negative test fixtures and document limitations before treating a control as implemented.

The current Checkov 3.4.18 integration is report-only. New policies must remain observational until coverage, false positives, severity and exception handling have been reviewed.

## Priority model

- **P1 – Foundational:** establish before treating the relevant stack or capability as production-ready.
- **P2 – Extended:** implement as the corresponding platform or workload capability is designed.
- **P3 – Pipeline maturity:** improve delivery assurance and evidence across the lifecycle.

Priority is a planning order, not a severity rating. Individual controls must receive a severity and owner during implementation.

## P1 – Foundational controls

### 1. Identity and access management

| Backlog ID | Proposed control | Initial scope | Candidate implementation |
|---|---|---|---|
| OCI-LZ-IAM-001 | Restrict membership in the built-in OCI Administrators group; allow only explicitly approved break-glass access | Stack 60; platform IAM | Custom Checkov / Python policy validation; runtime verification |
| OCI-LZ-IAM-002 | Prevent API keys for privileged administrator identities | Stack 60 | Built-in Checkov rule where graph coverage is reliable; custom validation / runtime verification |
| OCI-LZ-IAM-003 | Enforce approved platform role-to-group mappings | Stack 60 | Python validator / custom Checkov |
| OCI-LZ-IAM-004 | Enforce approved application role-to-group mappings | Stack 65 | Python validator / custom Checkov |
| OCI-LZ-IAM-005 | Restrict tenancy-wide IAM policies to explicitly approved cases | Stacks 60, 65, 66 | Python / OPA policy validation |
| OCI-LZ-IAM-006 | Enforce least-privilege IAM policy statements | Stacks 60, 65, 66 | Python / OPA policy validation |
| OCI-LZ-IAM-007 | Detect wildcard permissions and broad resource access unless approved | Stack 66 | Python / OPA policy validation |
| OCI-LZ-IAM-008 | Enforce compartment-scoped application permissions | Stacks 65, 66 | Python / OPA policy validation |
| OCI-LZ-IAM-009 | Restrict user and group creation to approved identity lifecycle workflows | Stacks 60, 65 | Custom Checkov / workflow contract validation |
| OCI-LZ-IAM-010 | Require documented, approved exceptions for privileged access | Stacks 60, 65, 66 | Policy validation / exception process |

**Current investigation:** CKV2_OCI_1 was reported against oci_identity_user.this in Stack 60. Its graph policy expects an oci_identity_group resource, while this stack looks up existing groups through a data source. Treat this as a likely graph-coverage false positive pending validation; do not suppress the rule or alter IAM code solely to clear the report.

### 2. Compartment and tenancy governance

| Backlog ID | Proposed control | Initial scope | Candidate implementation |
|---|---|---|---|
| OCI-LZ-CMP-001 | Enforce approved environment-root compartment names | Stack 15 | Custom Checkov / Python |
| OCI-LZ-CMP-002 | Enforce application compartment naming conventions | Stack 16 | Custom Checkov / onboarding validator |
| OCI-LZ-CMP-003 | Prevent application workflows from creating platform-owned compartments | Stack 16 | Custom Checkov / workflow contract validation |
| OCI-LZ-CMP-004 | Validate application compartment parent relationships | Stack 16 | Python / OPA policy validation |
| OCI-LZ-CMP-005 | Protect platform and application compartments from unauthorized deletion | Stacks 15, 16 | Workflow policy / plan review controls |
| OCI-LZ-CMP-006 | Require ownership and management tags | Stacks 15, 16, 20 | Built-in or custom Checkov |
| OCI-LZ-CMP-007 | Enforce environment and cost-allocation tags | Stacks 15, 16, 20 | Built-in or custom Checkov |

### 3. Network security

These controls apply when the redesigned platform hub and application spoke networking capabilities are implemented. Historical Stack 10 POC configuration is not a production baseline.

| Backlog ID | Proposed control | Initial scope | Candidate implementation |
|---|---|---|---|
| OCI-LZ-NET-001 | Prevent application stacks from creating or owning DRGs | Future application networking | Custom Checkov / architecture contract |
| OCI-LZ-NET-002 | Prevent application stacks from creating shared hub networks | Future application networking | Custom Checkov / architecture contract |
| OCI-LZ-NET-003 | Validate VCN CIDRs against approved allocation ranges | Platform and application networking | Python / OPA |
| OCI-LZ-NET-004 | Detect overlapping VCN CIDRs across application requests | Application networking | Cross-request Python / OPA validation |
| OCI-LZ-NET-005 | Restrict public subnet exposure to approved use cases | Platform and application networking | Built-in / custom Checkov |
| OCI-LZ-NET-006 | Restrict ingress from unrestricted sources such as 0.0.0.0/0 | Platform and application networking | Built-in / custom Checkov |
| OCI-LZ-NET-007 | Restrict unrestricted egress and require approved egress paths | Platform and application networking | Custom Checkov / OPA |
| OCI-LZ-NET-008 | Require NSG-based workload security boundaries where applicable | Application networking | Custom Checkov |
| OCI-LZ-NET-009 | Enforce tier-specific Web, App and DB access boundaries | Application networking | OPA / plan-level validation |
| OCI-LZ-NET-010 | Validate DRG attachment ownership and approved route-table associations | Platform and application networking | OPA / plan-level validation |
| OCI-LZ-NET-011 | Restrict route propagation and default-route changes to approved platform designs | Platform networking | OPA / plan-level validation |
| OCI-LZ-NET-012 | Enforce approved Service Gateway and OSN access patterns | Platform and application networking | Custom Checkov / OPA |

### 4. Data protection

| Backlog ID | Proposed control | Initial scope | Candidate implementation |
|---|---|---|---|
| OCI-LZ-DATA-001 | Require encryption at rest for supported storage resources | Future workload stacks | Built-in / custom Checkov |
| OCI-LZ-DATA-002 | Require customer-managed keys where mandated by organizational policy | Future workload stacks | Custom Checkov / OPA |
| OCI-LZ-DATA-003 | Prevent public Object Storage buckets unless explicitly approved | Future workload stacks | Built-in / custom Checkov |
| OCI-LZ-DATA-004 | Require secure transport for supported storage services | Future workload stacks | Built-in / custom Checkov |
| OCI-LZ-DATA-005 | Enforce approved backup and retention settings | Future workload stacks | Custom Checkov / OPA |
| OCI-LZ-DATA-006 | Prevent secrets and credentials from being embedded in IaC configuration | All stacks | Gitleaks / Checkov / secret-scanning controls |

### 5. OpenTofu and Terraform implementation security

| Backlog ID | Proposed control | Initial scope | Candidate implementation |
|---|---|---|---|
| OCI-LZ-TF-001 | Prevent hardcoded credentials and secrets | All active stacks | Gitleaks / secret scanning |
| OCI-LZ-TF-002 | Require approved provider version constraints | All active stacks | Repository validation |
| OCI-LZ-TF-003 | Require committed and valid provider lock files | All active stacks | OpenTofu validation |
| OCI-LZ-TF-004 | Detect insecure TLS or certificate-validation overrides | All active stacks | Built-in / custom Checkov |
| OCI-LZ-TF-005 | Restrict external module sources to approved locations | All stacks using modules | Repository validation / custom Checkov |
| OCI-LZ-TF-006 | Pin external module versions or immutable references | All stacks using modules | Repository validation |
| OCI-LZ-TF-007 | Protect backend and state configuration from unreviewed changes | All stateful stacks | PR policy / code review |
| OCI-LZ-TF-008 | Detect unsafe lifecycle settings and unintended replacement risks | All active stacks | Custom Checkov / plan review |

## P2 – Extended controls

### 6. Compute and workload security

Implement when workload provisioning and the image pipeline have an approved design.

| Backlog ID | Proposed control | Initial scope | Candidate implementation |
|---|---|---|---|
| OCI-LZ-CMPUT-001 | Require approved compute shapes and images | Future workload stacks | Custom Checkov / OPA |
| OCI-LZ-CMPUT-002 | Restrict public IP assignment unless approved | Future workload stacks | Built-in / custom Checkov |
| OCI-LZ-CMPUT-003 | Require approved boot-volume encryption | Future workload stacks | Built-in / custom Checkov |
| OCI-LZ-CMPUT-004 | Enforce secure instance metadata settings | Future workload stacks | Built-in / custom Checkov |
| OCI-LZ-CMPUT-005 | Restrict unnecessary privileged instance access | Future workload stacks | Custom Checkov / OPA |
| OCI-LZ-CMPUT-006 | Require image build, scan, approval and publication controls | Stack 70 | Pipeline policy / image scanning |

### 7. Governance and OCI-native security services

| Backlog ID | Proposed control | Initial scope | Candidate implementation |
|---|---|---|---|
| OCI-LZ-GOV-001 | Enforce approved quota baselines | Stack 20 | Custom Checkov / Python |
| OCI-LZ-GOV-002 | Restrict quota increases to approved changes | Stack 20 | Plan policy / approval gate |
| OCI-LZ-GOV-003 | Require approved budget configuration where applicable | Stack 20 | Custom Checkov / policy validation |
| OCI-LZ-GOV-004 | Validate Cloud Guard configuration against the selected security profile | Platform security | Custom Checkov / runtime verification |
| OCI-LZ-GOV-005 | Validate Security Zone requirements for designated compartments | Platform security | Custom Checkov / runtime verification |
| OCI-LZ-GOV-006 | Require appropriate audit and logging configuration | Platform security | Custom Checkov / runtime verification |
| OCI-LZ-GOV-007 | Enforce approved log retention and monitoring requirements | Platform security | Custom Checkov / runtime verification |

Cloud Guard, Security Zones, budgets and other OCI-native controls must be assessed against organizational requirements, service availability, permissions and cost. These policies must not assume universal enablement without an approved baseline.

## P3 – Delivery pipeline security

These controls belong to the broader security automation backlog and may be implemented outside Checkov.

| Backlog ID | Proposed control | Candidate implementation |
|---|---|---|
| OCI-LZ-CI-001 | Pin GitHub Actions to immutable commit SHAs | Workflow linting / repository policy |
| OCI-LZ-CI-002 | Enforce least-privilege GitHub Actions permissions | Workflow linting / custom policy |
| OCI-LZ-CI-003 | Prevent untrusted pull-request code from accessing deployment credentials | Workflow design review / automated policy |
| OCI-LZ-CI-004 | Require protected approvals for production deployment | GitHub Environment and ruleset controls |
| OCI-LZ-CI-005 | Require security validation before deployment approval | Required status checks / workflow gates |
| OCI-LZ-CI-006 | Preserve security reports and deployment evidence | Workflow artifact and evidence policy |
| OCI-LZ-CI-007 | Require documented, time-bound security exceptions | Exception register / policy validation |

## Implementation sequence

1. **Baseline and IAM:** investigate current findings, validate Checkov graph coverage, then implement IAM policy scope, privileged identity and role-mapping controls.
2. **Compartment governance:** implement naming, hierarchy, ownership, tagging and lifecycle controls.
3. **Network security:** implement after the shared hub and application spoke contracts are finalized.
4. **Data and workload security:** implement alongside the corresponding storage, compute and image capabilities.
5. **Pipeline enforcement:** introduce severity thresholds, exception handling and blocking gates only after the report-only baseline is understood.

## Policy acceptance criteria

A proposed control is not considered implemented merely because it appears in this backlog or a scanner reports it. Before marking it implemented:

- [ ] Control objective, scope, owner and severity are documented.
- [ ] The selected enforcement mechanism and its limitations are documented.
- [ ] Positive test fixture demonstrates an accepted configuration.
- [ ] Negative test fixture demonstrates the violation is detected.
- [ ] False-positive behavior and supported OpenTofu constructs are assessed.
- [ ] Exceptions have an owner, rationale, scope and expiry.
- [ ] CI integration produces reviewable evidence.
- [ ] The control has been reviewed and merged.

**Status:** Proposed documentation backlog. All controls above remain Planned until implemented, tested and merged. The existing Checkov 3.4.18 and Gitleaks integrations remain report-only; this backlog does not change their enforcement behavior.

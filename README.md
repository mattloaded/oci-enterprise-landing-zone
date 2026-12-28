# OCI Enterprise Landing Zone

This repository is evolving a proof-of-concept OCI Landing Zone into a modular Platform Landing Zone and Application Landing Zone using OpenTofu and GitHub Actions.

**Start with the [documentation index](docs/README.md)** for architecture, module ownership, delivery, security automation, operations and roadmap.

## Architecture at a glance
- **Platform Landing Zone:** shared environment compartments, core networking/DRG/hub, platform IAM, governance, observability and common security controls.
- **Application Landing Zone:** request-driven onboarding, application compartments, application IAM, application VCN/spoke networking and optional workload components.
- **Cross-cutting delivery and security:** GitHub Actions, OpenTofu state isolation, policy validation, planned IaC/code scanning, protected approvals and exact saved-plan apply.

Logical modules do not necessarily correspond one-to-one with OpenTofu stacks. Each OCI resource must have one authoritative state owner.

## Repository layout
| Path | Responsibility |
|---|---|
| `.github/ISSUE_TEMPLATE/` | Application onboarding intake |
| `.github/workflows/` | Validation, plan, approval, apply and inventory workflows |
| `config/` | Platform defaults, onboarding requests and POC examples |
| `schemas/` | Versioned request schema |
| `scripts/` | Request generation, validation and workflow helpers |
| `policies/` | Initial IAM policy rules and fixtures |
| `modules/` | Reusable OpenTofu modules |
| `stacks/` | Independently state-managed OpenTofu roots |
| `tests/` | Automated tests and fixtures |
| `docs/` | Central documentation for architecture, modules, security and operations |

## Current capability
The repository contains request intake and validation, application compartment factory workflows, separate governance and IAM stacks, and initial Python-based IAM policy validation. Some capabilities remain POC-specific or require redesign before organizational reuse. See [capability status](docs/60-reference/capability-status.md); code presence does not imply live deployment.

## OCI cleanup and backend protection
POC OCI infrastructure cleanup was confirmed through OCI Resource Explorer in December 2026. The dedicated Object Storage backend compartment, bucket and state objects are intentionally retained.

Do not delete, recreate or repurpose the backend compartment, bucket or remote state during repository cleanup. State ownership changes require explicit migration and reviewed plans.

## Development checks
Run onboarding tests from the repository root:

```powershell
python -m unittest discover -s tests\onboarding -p "test_*.py" -v
```

Validate the sample request:

```powershell
python scripts\validate_landing_zone_request.py config\onboarding\poc-landing-zone.yaml
```

Format and validate the relevant OpenTofu stack before proposing infrastructure changes. A successful validation does not authorize an apply.

## Organization transfer
Before transfer, review repository permissions, Actions secrets/variables, protected environments, branch rules, workflow permissions, CODEOWNERS, OCI authentication and IAM scope, backend recovery/versioning, and repository history for sensitive material. Repository documentation does not modify OCI resources, remote state, GitHub protection or secrets.

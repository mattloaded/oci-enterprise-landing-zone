# OCI Enterprise Landing Zone

## Purpose

A proof-of-concept OCI landing zone implemented with Oracle Core Landing Zone, OpenTofu, GitHub Actions, and OCI-native identity and governance controls. The repository is configuration-driven and uses independently managed OpenTofu state for infrastructure domains.

## Technology baseline

- Oracle Cloud Infrastructure (OCI)
- OpenTofu 1.13.11
- OCI provider 9.15.0
- Oracle Core Landing Zone module, pinned to `v1.6.1-poc.2`
- GitHub Actions with protected deployment environments
- Python-based onboarding validation and tests

See [`versions.yaml`](versions.yaml) for the dependency manifest.

## Current implementation

The POC includes:

- Environment root compartments: `poc-cmp`, `dev-cmp`, `nonprod-cmp`, and `prod-cmp`.
- A request-driven application compartment factory that creates an application child compartment beneath the selected environment root.
- A GitHub Issue Form intake, request generation, validation, pull-request review, saved-plan workflow, protected-environment approval, and exact-plan apply workflow.
- Separate governance, platform IAM, application IAM, and application IAM policy stacks.
- Existing Core Landing Zone and network resources managed from `stacks/10-core`.

### Verified onboarding milestone

The first application compartment was provisioned through the end-to-end onboarding workflow:

- Request: GitHub issue #6 (`onboarding-smoke-test-2`)
- Environment/root: Dev / `dev-cmp`
- Created compartment: `onboarding-smoke-test-2-dev-cmp`
- Plan run: [50312799713](https://github.com/mattloaded/oci-enterprise-landing-zone/actions/runs/50312799713)
- Approved apply run: [50313141181](https://github.com/mattloaded/oci-enterprise-landing-zone/actions/runs/50313141181)
- Apply result: 1 added, 0 changed, 0 destroyed
- The compartment was independently verified in OCI beneath `dev-cmp`.

This verifies the application-compartment onboarding path. It does not mean that all landing-zone services or the end-to-end networking, IAM, and governance lifecycle are fully automated.

## Repository layout

| Path | Responsibility |
|---|---|
| `.github/ISSUE_TEMPLATE/` | Application onboarding intake |
| `.github/workflows/` | Validation, plan, approval, and apply workflows |
| `config/onboarding/` | Landing Zone configuration and request manifests |
| `schemas/` | Versioned request schema |
| `scripts/` | Request generation, validation, and workflow helpers |
| `modules/` | Reusable OpenTofu modules |
| `stacks/` | Independently state-managed infrastructure stacks |
| `tests/onboarding/` | Positive, negative, and unit tests |
| `docs/` | Architecture, ADRs, operational guides, and implementation tracking |

## OpenTofu stack boundaries

The current remote state boundaries are intentionally separate:

- `00-bootstrap`
- `10-core`
- `15-compartments`
- `16-application-compartments` (one state per onboarding request)
- `20-governance`
- `60-iam`
- `65-app-iam`
- `66-iam-policies`

Do not combine, delete, or recreate these state objects as part of repository cleanup. Any change in resource ownership requires an explicit state migration and reviewed plan.

## Networking status

The current hub, DRG, NVA, and application VCN implementation is still coupled to `stacks/10-core`. It reflects an earlier POC topology and is not the final reusable network architecture. Network design is under review before further application network onboarding.

Treat the current deployed network and its state as live infrastructure: repository cleanup does not authorize OCI resource deletion or replacement.

## Security and deployment controls

- Keep credentials, private keys, state files, and generated diagnostic output out of Git.
- Use least-privilege OCI identities and protected GitHub Environments.
- Separate planning from applying.
- Apply only the exact saved plan that received approval.
- Review destructive changes and resource ownership before execution.
- Keep environment and application IAM policies scoped to their intended compartments.

## Development checks

Run the onboarding tests from the repository root:

```powershell
python -m unittest discover -s tests\onboarding -p "test_*.py" -v
```

Validate the sample request:

```powershell
python scripts\validate_landing_zone_request.py config\onboarding\poc-landing-zone.yaml
```

Format and validate the relevant OpenTofu stack before proposing infrastructure changes. Do not apply a plan solely because validation succeeds.

## Before organization transfer

The repository and OCI tenancy must be prepared separately. Before transfer, review:

- GitHub Actions secrets, variables, protected environments, reviewers, branch rules, and workflow permissions.
- Personal account references in `CODEOWNERS` and documentation.
- User-specific membership inputs and SSH public-key configuration.
- Repository history for previously committed generated diagnostics or sensitive metadata.
- OCI state bucket recovery/versioning and access controls.
- OCI authentication and policy scope for the new organization-owned repository.

Repository cleanup does not modify OCI resources, remote state, GitHub environment protection, or repository secrets.

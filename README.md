# OCI Enterprise Landing Zone

## Objective

Build a standardized OCI Enterprise Landing Zone using Oracle Core Landing Zone as the foundation, OpenTofu for Infrastructure as Code, GitHub Actions for CI/CD, and OCI-native governance and security services.

## Architecture

- Platform Landing Zone
- Application Landing Zone
- Centralized IAM
- Policy as Code
- OpenTofu Infrastructure as Code
- GitHub Actions CI/CD
- OCI Governance and Security
- Isolated hub-and-spoke networking

## Technology stack

- Oracle Cloud Infrastructure
- OpenTofu (tested: 1.13.11)
- Oracle OCI provider (9.15.0 used in the compatibility test lockfile)
- Oracle Core Landing Zone v1.6.1
- GitHub Actions
- Checkov
- OPA / Rego

## OpenTofu compatibility status

The Oracle Core Landing Zone v1.6.1 root configuration has successfully completed:

- `tofu init -backend=false -lockfile=readonly`
- `tofu validate`

The test used a clean temporary copy of the upstream source and OpenTofu 1.13.11. Backend initialization, remote state, CI authentication, resource planning against a tenancy, and deployment have not yet been validated by this test.

The OCI provider version shown above was present in the local lockfile copied into the test directory. It is recorded as the tested version, not asserted as a lockfile pin published in the upstream v1.6.1 tag.

## Deployment structure

- Platform Foundation
- Platform IAM
- Application IAM
- Platform Networking
- Governance

## Security principles

- Least privilege
- Separation of duties
- Remote state isolated by stack and environment
- Controlled deployments with reviewed plans
- Security scanning and policy validation
- Auditable infrastructure changes
- No credentials, private keys, or state files committed to Git

## Project status

This repository is a proof of concept. The compartment foundation, Hub-and-Spoke networking components, Platform IAM, Application IAM, seven application IAM policies, governance defined-tag namespace and six tag definitions, and initial shape-specific Compute quota policy have been deployed through their respective workflows.

The onboarding request contract and validation module is now implemented and locally verified:
- Versioned YAML request: `config/onboarding/poc-landing-zone.yaml`
- JSON Schema: `schemas/landing-zone-request.schema.json`
- Semantic validator: `scripts/validate_landing_zone_request.py`
- Positive and negative test suite: `tests/onboarding/`
- Latest local result: 14 onboarding tests passed; standalone request validation passed.
- GitHub Actions validation workflow: `.github/workflows/onboarding-validation.yml`

The contract enforces the four fixed tenancy-root environment compartments (`poc-cmp`, `dev-cmp`, `nonprod-cmp`, `prod-cmp`), one application child-compartment level, environment-to-parent mapping, unique application/compartment assignments, CIDR containment and overlap checks, and approved quota references. The onboarding contract is validation-only at this stage; it does not provision OCI resources.

Self-service intake is the next module: the agreed direction is a GitHub Issue Form that produces a request YAML, opens a pull request, runs validation, and then follows platform review and approved plan/apply controls. The form, request generator, production approval guard and end-to-end provisioning orchestration are not implemented yet.

Governance deployment evidence:
- Defined tags: GitHub Actions run `48491217435`.
- Compute quota policy: GitHub Actions run `48512915717`.
- Cloud Guard assessment is the next governance activity; Cloud Guard enablement is not claimed as complete.

A successful OpenTofu initialization, validation or plan is not itself a deployment. Infrastructure changes require a separately reviewed plan and explicit approval.

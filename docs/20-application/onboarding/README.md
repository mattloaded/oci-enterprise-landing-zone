# Application onboarding

## Intake
The repository contains a GitHub Issue Form, request generator, versioned YAML contract, JSON Schema, semantic validation and PR workflow. Intake produces reviewed configuration; issue submission alone does not authorize OCI provisioning.

Implementation: `.github/ISSUE_TEMPLATE/application-onboarding.yml`, `.github/workflows/application-onboarding-request.yml`, `.github/workflows/onboarding-validation.yml`, `config/onboarding/`, `schemas/landing-zone-request.schema.json`, `scripts/validate_landing_zone_request.py` and `tests/onboarding/`.

## Provisioning
Stack 16 consumes a merged request manifest, resolves the environment root through Stack 15 outputs and uses request-specific state:
`landing-zone/16-application-compartments/<request-id-lowercase>/terraform.tfstate`.

Plan and apply are separate workflows. The apply path uses a protected GitHub Environment and applies the exact saved plan after provenance and request checks.

## Integration boundary
The compartment factory is the first provisioning slice. Application networking, IAM, governance and optional components remain independently owned capabilities. End-to-end parent orchestration and post-deployment verification are planned, not complete.

See [ADR-0006](../../00-architecture/architecture-decisions/0006-approval-gated-application-onboarding.md).

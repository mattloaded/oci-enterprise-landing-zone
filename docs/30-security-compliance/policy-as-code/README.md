# Policy as Code

## Existing baseline
The repository has an initial Python-based IAM policy validator: rules and fixtures under `policies/`, validator `scripts/validate_policies.py`. It checks a deliberately narrow supported statement format and is not a complete OCI IAM policy-language parser or organization-wide policy engine.

## Planned evolution
Evaluate OPA/Rego with Conftest for reusable evaluation of OpenTofu plans/configuration and request manifests. Retain custom OCI IAM validation for semantics generic tools cannot cover.

Candidate rule families: IAM verbs/resource types/group and compartment scope; wildcard and tenancy-wide grants; cross-application access; network exposure/routes/security; required encryption/logging/tagging; approved image references; production restrictions.

## Rule lifecycle
Every rule needs an owner, rationale, severity, tests, rollout mode, exception process and review date. Consider report-only rollout before blocking. Exceptions must be scoped, time-bound, attributable and auditable.

**Status:** initial Python validator partially implemented; OPA/Conftest integration planned.

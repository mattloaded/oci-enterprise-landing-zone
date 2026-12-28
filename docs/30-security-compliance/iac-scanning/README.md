# Infrastructure as Code scanning

## Objective

Scan Terraform/OpenTofu configuration for insecure or non-compliant infrastructure patterns before approval and apply.

## Current pilot: Checkov

The repository now runs Checkov `3.4.18` in `.github/workflows/security-observations.yml`.

- Scans the active stacks: 15, 16, 20, 60, 65 and 66.
- Uses the Terraform framework to inspect the OpenTofu configuration.
- Runs on pull requests to `main`, pushes to `main`, and manual dispatch.
- Writes one JSON report per stack and uploads the reports as a workflow artifact retained for seven days.
- Uses report-only (`--soft-fail`) behavior: findings are visible but do not fail the scan job or the required PR gate.

The historical Stack 10 POC and Stack 70 placeholder are intentionally excluded. This pilot does not claim complete coverage of generated plans, remote modules or every OCI-specific control.

## Policy backlog

The proposed security policy catalogue is maintained in [Checkov and Landing Zone security policy backlog](checkov-policy-backlog.md).

It covers IAM, compartment governance, networking, data protection, OpenTofu implementation security, compute/workload security, OCI governance services and delivery pipeline controls. The catalogue distinguishes proposed repository policy identifiers from native Checkov rule IDs and identifies where OPA/Conftest, Python validation or runtime verification may be more appropriate than Checkov.

All backlog items remain Planned until implemented, tested and reviewed. The current scanner remains report-only.

## Next steps

1. Review findings and classify false positives, accepted risks and actionable gaps.
2. Verify Checkov coverage for the provider resources and OpenTofu constructs used by each active stack.
3. Add custom checks for OCI-specific requirements not covered by built-in policies.
4. Decide severity thresholds and exception handling with owners and expiry dates.
5. Consider plan scanning and enforcement only after the baseline is understood.

A scanner does not replace `tofu fmt`, `tofu validate`, plan review, OCI IAM policy validation or runtime verification. Avoid global suppressions; document accepted risks with owner, rationale, scope and expiry.

**Status:** Observational pilot implemented; policy catalogue documented; blocking enforcement is Planned.

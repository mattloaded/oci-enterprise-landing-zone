# Infrastructure as Code scanning

## Objective
Scan Terraform/OpenTofu configuration and, where supported, generated plans for insecure or non-compliant infrastructure patterns before approval and apply.

## Candidate tooling
Checkov is the initial candidate. Verify current Checkov support for the OpenTofu/provider constructs used here before adoption. Evaluate alternatives if coverage, false positives, licensing or maintenance are unsuitable.

## Proposed integration
1. Pin scanner version.
2. Run on PRs for changed IaC and relevant module dependencies.
3. Scan the full relevant stack where cross-file context is required.
4. Publish SARIF or another supported report and a PR summary.
5. Block agreed critical/high findings; initially report lower severities.
6. Add custom checks for OCI-specific requirements not covered by built-in rules.
7. Re-run checks before plan approval where needed.

A scanner does not replace `tofu fmt`, `tofu validate`, plan review, OCI IAM policy validation or runtime verification. Avoid global suppressions; document accepted risks with owner, rationale, scope and expiry.

**Status:** Planned; Checkov or equivalent is not integrated into the active pipeline.

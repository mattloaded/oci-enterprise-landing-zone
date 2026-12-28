# Pipeline security gates

| Stage | Checks | Current behavior / gate intent |
|---|---|---|
| Pull request | Formatting, schema/semantic tests, unit tests, policy tests | Required through `PR Validation Gate` |
| Pull request | Checkov IaC scan and Gitleaks secret scan | Report-only workflow; findings do not currently block merges |
| Plan | Revalidate source, OpenTofu validate, policy evaluation, scanner findings, plan safety | Target: block unsafe/unexpected plans |
| Approval | Source commit, workflow provenance, artifact identity, readable plan, protected environment | Require authorized review |
| Apply | Recheck provenance/freshness; apply exact saved plan | Never regenerate an unreviewed plan |
| Post-apply | Resource verification, security posture checks, audit evidence | Detect drift/incomplete deployment |

## Enforcement model

**Block (target policy):** critical policy violation, confirmed leaked secret, invalid request, unexpected destroy/replacement, stale/untrusted plan.

**Warn (current scanner pilot):** Checkov and Gitleaks findings are reported in workflow artifacts. The scanner workflow is separate from the required PR gate, so findings do not currently prevent a merge.

**Exception:** record owner, rationale, scope, compensating control and expiry.

The repository has separate plan/protected-apply workflows for several stacks and initial request/IAM policy validation. The required `PR Validation Gate` enforces OpenTofu and governance policy validation. The separate `OCI Landing Zone - Security Observations` workflow runs Checkov and Gitleaks without making their findings merge-blocking.

Do not promote scanner findings to a required gate until the initial baseline has been reviewed, false positives are understood, remediation ownership is assigned and exception handling is documented.
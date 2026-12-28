# Pipeline security gates

| Stage | Checks | Gate intent |
|---|---|---|
| Pull request | Formatting, schema/semantic tests, unit tests, secret scan, IaC scan, policy tests | Block invalid/prohibited changes |
| Plan | Revalidate source, OpenTofu validate, policy evaluation, scanner findings, plan safety | Block unsafe/unexpected plans |
| Approval | Source commit, workflow provenance, artifact identity, readable plan, protected environment | Require authorized review |
| Apply | Recheck provenance/freshness; apply exact saved plan | Never regenerate an unreviewed plan |
| Post-apply | Resource verification, security posture checks, audit evidence | Detect drift/incomplete deployment |

**Block:** critical policy violation, leaked secret, invalid request, unexpected destroy/replacement, stale/untrusted plan.

**Warn:** lower-severity findings or approved transitional controls.

**Exception:** record owner, rationale, scope, compensating control and expiry.

The repository has separate plan/protected-apply workflows for several stacks and initial request/IAM policy validation. A unified scanner-backed gate across all stacks is Planned. Inspect each workflow's YAML for actual controls.

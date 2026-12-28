# Code, dependency and secrets scanning

## Scope
- Secrets/credential scanning (candidate: Gitleaks or GitHub secret scanning).
- Dependency/vulnerability alerts (candidate: Dependabot or equivalent).
- Static source analysis (candidate: CodeQL where supported languages justify it).
- GitHub Actions workflow and supply-chain hardening.
- Container/image scanning when the image factory exists.

## Integration principles
Scan PRs and the default branch; pin third-party actions to immutable SHAs where practical; minimize workflow token permissions; avoid printing secrets, state or sensitive plan values; define severity thresholds, owners, remediation SLAs and exception expiry.

Select tools based on repository languages, GitHub feature availability, OCI integration and organizational standards.

**Status:** Planned. Do not imply these scanners are currently enabled.

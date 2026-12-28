# Code, dependency and secrets scanning

## Scope

- Secrets/credential scanning.
- Dependency/vulnerability alerts (candidate: Dependabot or equivalent).
- Static source analysis (candidate: CodeQL where supported languages justify it).
- GitHub Actions workflow and supply-chain hardening.
- Container/image scanning when the image factory exists.

## Current pilot: Gitleaks

The repository now runs Gitleaks `v8.30.1` in `.github/workflows/security-observations.yml`.

- Scans the full Git history on pull requests to `main` and pushes to `main`; manual dispatch is also available.
- Uses the official Gitleaks container image pinned to the release version.
- Generates a JSON report with secret redaction enabled.
- Uploads the report as a workflow artifact retained for seven days.
- Uses report-only behavior (`--exit-code 0`): findings do not fail the scan job or the required PR gate.

A finding must still be treated as a potential credential exposure. Do not copy secret values into issues, logs or chat. Confirm whether a credential is real, revoke/rotate it where appropriate, and follow the organization's incident process. Removing a secret from the latest commit does not remove it from Git history.

## Planned capabilities

- Dependency and vulnerable-package scanning.
- Static source analysis where justified by the repository languages.
- GitHub Actions workflow and supply-chain hardening, including immutable action references.
- Defined remediation SLAs, ownership and time-bound exceptions.

Select tools based on repository languages, GitHub feature availability, OCI integration and organizational standards.

**Status:** Gitleaks observational pilot implemented; dependency/source scanning and blocking secret enforcement remain Planned.
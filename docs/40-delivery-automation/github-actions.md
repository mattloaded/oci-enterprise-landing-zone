# GitHub Actions delivery model

## Responsibilities
GitHub Actions is the orchestration and evidence layer. Keep workflows scoped to a component and independently reviewable. The repository contains workflows for onboarding, Stack 15, Stack 16, governance, Platform IAM, Application IAM, IAM policy management and read-only inventory.

## Common pattern
1. Trigger from an approved event or manual dispatch.
2. Check out trusted source and validate request/configuration.
3. Run formatting, tests and security/policy checks.
4. Initialize only the intended stack/backend.
5. Generate a saved plan and readable output.
6. Upload plan, metadata and provenance as a short-lived artifact.
7. Separate apply workflow validates source workflow, commit and artifact.
8. Protected GitHub Environment requires reviewer approval.
9. Apply the exact reviewed plan.
10. Publish outputs and post-deployment verification.

## Security
Use least-privilege workflow permissions; pin third-party actions to immutable SHAs where practical; keep PR workflows away from deployment credentials; validate dispatch inputs; protect privileged environments; avoid logging secrets/state/sensitive plan values; link source commit, run ID, request ID, artifact and approval evidence.

The workflows are not yet fully standardized. Confirm actual checks in each YAML before relying on a specific guard, retention or environment.

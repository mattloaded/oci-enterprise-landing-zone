# Troubleshooting

## Backend initialization
Check backend key, Object Storage endpoint, region, namespace and credentials. Do not create a new key to work around an initialization failure until existing state location is verified.

## Empty or unexpected state
Use read-only state inspection. Empty state does not prove no live OCI resources exist; compare state with OCI inventory. Empty OCI inventory does not justify deleting backend state.

## Unexpected plan
Stop. Check source commit, provider/module versions, variables, state key, drift and ownership. Do not apply unexpected replacements or deletions.

## Approval/apply failure
Verify source workflow identity, branch/commit freshness, artifact retention/name and protected Environment configuration. Generate a fresh plan when source/artifact is no longer valid; do not bypass provenance checks.

## Scanner or policy failure
Identify the rule and affected resource. Fix the configuration or request a documented, time-bound exception. Do not disable the scanner globally to obtain a green build.

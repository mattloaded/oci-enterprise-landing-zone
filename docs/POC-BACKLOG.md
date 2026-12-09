# OCI Landing Zone POC — Backlog

## 1. IAM Pipeline Architecture

Build three independent IAM pipelines with separate responsibilities, validation, permissions and OpenTofu state boundaries.

### 1.1 Platform IAM Self-Service Pipeline

- [x] Initial platform IAM user creation through GitHub Actions.
- [x] Assign users to approved platform IAM groups.
- [x] Predefined platform role selection.
- [x] OpenTofu plan artifact generation and separate apply workflow.
- [x] Remote state tracking and post-apply plan verification.
- [ ] Rename/refactor the initial workflow as `platform-iam-self-service.yml`.
- [ ] Support onboarding existing OCI IAM users.
- [ ] Support approved platform group membership changes.
- [ ] Expand platform role catalog with controlled permission sets.
- [ ] Enforce platform-only access boundaries.
- [ ] Add request metadata and deployment audit records.

### 1.2 Application IAM Self-Service Pipeline

- [ ] Create separate `app-iam-self-service.yml` workflow.
- [ ] Support application selection as a workflow input.
- [ ] Support application user creation and existing-user onboarding.
- [ ] Manage application-specific group memberships.
- [ ] Define predefined application roles and permission sets.
- [ ] Restrict application IAM changes to the selected application scope.
- [ ] Prevent application teams from granting platform privileges.
- [ ] Prevent cross-application access.
- [ ] Enforce compartment-level isolation.
- [ ] Support approval gates for privileged application access.

**Architecture prerequisite:**
- [ ] Review and implement separate application compartment boundaries. App-Dev and App-Test currently share `ocipoc-app-cmp`; this must be addressed before claiming strict compartment-level isolation.

### 1.3 OCI IAM Policy Management Pipeline

- [ ] Create separate `iam-policy-management.yml` workflow.
- [ ] Manage OCI IAM policies through Terraform/OpenTofu.
- [ ] Maintain policy definitions as code in Git.
- [ ] Introduce approved policy templates and permission catalogs.
- [ ] Separate platform policy scope from application policy scope.
- [ ] Support policy creation, update and controlled retirement.
- [ ] Validate policy statements against approved rules.
- [ ] Reject unauthorized tenancy-wide permissions.
- [ ] Detect wildcard and excessive permissions.
- [ ] Detect unauthorized cross-application and platform access.
- [ ] Generate and retain policy plans for review.
- [ ] Require approval before policy deployment.
- [ ] Keep existing Core Landing Zone foundation policies untouched.
- [ ] Use separate state ownership for policies managed by this pipeline.

## 2. Central IAM Role and Policy Catalog

- [ ] Create a central catalog of approved platform roles.
- [ ] Create a central catalog of approved application roles.
- [ ] Maintain reusable policy templates.
- [ ] Define approved OCI services, resource types, verbs and permission scopes.
- [ ] Define restricted and prohibited policy patterns.
- [ ] Define platform, application and shared-resource boundaries.
- [ ] Ensure all three pipelines consume consistent catalog definitions.
- [ ] Prevent application pipelines from modifying platform role definitions.
- [ ] Introduce versioning and review controls for catalog changes.

Suggested repository structure:

```text
policies/
├── catalog/
│   ├── platform/
│   └── applications/
├── rules/
│   ├── allowed-permissions.yaml
│   ├── restricted-statements.yaml
│   └── policy-scope-rules.yaml
└── tests/
    ├── positive/
    └── negative/
```

## 3. IAM Policy-as-Code and Security Scanning

### Initial security controls

- [ ] Validate policy syntax and structure.
- [ ] Introduce custom OCI IAM policy statement validation.
- [ ] Detect wildcard permissions and `all-resources` grants.
- [ ] Detect overly broad `manage` permissions.
- [ ] Detect tenancy-wide grants where compartment scope is required.
- [ ] Detect unauthorized cross-application access.
- [ ] Detect application roles with platform-level privileges.
- [ ] Add positive and negative policy test cases.

### Future security tooling

- [ ] Integrate Checkov for Terraform/OpenTofu security scanning.
- [ ] Evaluate Checkov custom checks for OCI IAM resources.
- [ ] Integrate OPA/Conftest for organization-specific policy-as-code enforcement.
- [ ] Block deployments when mandatory security rules fail.
- [ ] Support warning-only findings for explicitly approved exceptions.
- [ ] Scan policy changes in pull requests, not only during deployment workflows.
- [ ] Add scheduled security and policy compliance scans.
- [ ] Evaluate OCI-native security and governance capabilities for additional visibility.

**Security principle:** Checkov alone must not be treated as comprehensive OCI IAM policy validation. Dedicated OCI IAM policy parsing and custom rules are required.

## 4. Common CI/CD Governance Controls

- [ ] Use separate workflow permissions and least-privilege execution identities.
- [ ] Validate all workflow inputs against approved catalogs.
- [ ] Separate plan generation from apply.
- [ ] Retain reviewed plan artifacts securely.
- [ ] Validate the source commit associated with every plan.
- [ ] Introduce protected GitHub Environment approval for privileged deployments.
- [ ] Introduce independent approval and separation of duties.
- [ ] Retain requester, approver, commit, plan and deployment metadata.
- [ ] Add deployment failure notifications.
- [ ] Add post-deployment verification.
- [ ] Add drift detection and reporting.

## 5. Existing IAM and Identity Integration

- [ ] Preserve existing Core Landing Zone IAM foundation groups and policies.
- [ ] Avoid recreating or importing existing foundation resources unnecessarily.
- [ ] Integrate user lifecycle with the corporate OCI Identity Domain.
- [ ] Treat SSO and MFA as integrations with the existing corporate identity platform.
- [ ] Replace long-lived OCI API signing credentials with a suitable short-lived authentication mechanism.

## 6. Implementation Order

1. Complete and stabilize the initial Platform IAM Self-Service pipeline.
2. Refactor it into a clearly separated Platform IAM workflow.
3. Design the central role and policy catalog.
4. Establish application compartment boundaries.
5. Build the Application IAM Self-Service pipeline.
6. Build the independent OCI IAM Policy Management pipeline.
7. Introduce custom OCI IAM policy validation.
8. Integrate Checkov and OPA/Conftest.
9. Add independent approvals, audit reporting and scheduled governance scans.

## 7. Design Principles

- Platform IAM, Application IAM and IAM Policy Management remain separate pipelines.
- All pipelines use approved, centrally maintained role and policy definitions.
- No arbitrary policy statements from self-service workflow inputs.
- Application teams cannot grant themselves platform privileges or access to
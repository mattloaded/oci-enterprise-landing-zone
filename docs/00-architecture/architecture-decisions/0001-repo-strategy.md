# ADR-0001: Repository and Deployment Strategy

- Status: Accepted for POC
- Date: 2026-12-05
- Decision owners: Landing Zone Engineering

## 1. Context

The OCI Enterprise Landing Zone requires a maintainable and
repeatable Infrastructure as Code architecture.

The solution must support:

- A separate POC tenancy.
- Future production adoption.
- Reusable infrastructure modules.
- Independent deployment and state management.
- Centralized governance.
- Platform and application landing zones.
- Automated security and compliance validation.
- Controlled CI/CD deployments.

Oracle Core Landing Zone provides the initial OCI foundation.
The project will extend this foundation rather than reimplement
the same core capabilities.

## 2. Repository decision

Use a monorepo for the POC.

The repository will contain:

- `modules/`: reusable OpenTofu modules.
- `stacks/`: independently deployable infrastructure units.
- `config/`: environment-specific configuration.
- `pipelines/`: reusable CI/CD pipeline definitions.
- `scripts/`: helper and operational scripts.
- `docs/`: architecture, implementation and operational documentation.

The monorepo reduces initial integration complexity and provides
a single place to review architecture and implementation changes.

## 3. Upstream dependency decision

Use Oracle Core Landing Zone as the core infrastructure foundation.

Upstream repository:

https://github.com/oci-landing-zones/terraform-oci-core-landingzone

Initial pinned release:

`v1.6.1`

The upstream implementation must not be modified directly
inside the local clone.

If an upstream change is required:

1. First check whether configuration or supported overrides solve it.
2. Prefer a reusable wrapper or extension module.
3. If a source modification is unavoidable, maintain an organization
   fork and document the patch.

The upstream release must be upgraded deliberately after testing.
The upstream source uses Terraform-compatible HCL; the project CLI
for this implementation is OpenTofu (`tofu`).

## 4. Stack separation

Infrastructure will be divided into independently deployable stacks.

| Stack | Responsibility |
|-------|----------------|
| 00-bootstrap | State and CI bootstrap foundations |
| 10-core | Core compartments and identity foundations |
| 20-governance | Governance and security controls |
| 30-network-hub | Hub, DRG and spoke networking |
| 40-platform | Shared platform services |
| 50-applications | Application landing zones |
| 60-iam | Centralized IAM automation |
| 70-image-pipeline | Golden Image Factory |

Each stack should have an independent state boundary.

Stacks should exchange only the outputs they need.
Avoid hidden dependencies and direct access to another stack's
internal resources.

## 5. Environment strategy

Use folders rather than long-lived environment branches.

Initial environments:

- `poc`
- `dev`
- `nonprod`
- `prod`
- `restricted`

The `main` branch remains the primary integration branch.

Environment-specific settings are maintained under:

`config/<environment>/`

Environment promotion must use reviewed changes and protected
deployment approvals.

## 6. Networking strategy

The POC uses an isolated hub-and-spoke architecture.

| Network | CIDR |
|---------|------|
| Hub | 10.10.0.0/16 |
| App-Dev | 10.20.0.0/16 |
| App-Test | 10.30.0.0/16 |

The POC creates its own DRG and hub VCN.

The initial design excludes:

- Public ingress.
- Internet Gateway.
- Firewall or Network Virtual Appliance.
- Bastion and jump host.
- Unnecessary cross-spoke communication.

Routing and security are separate concerns.
A DRG provides routing, not firewall enforcement.

Route tables, DRG route distributions, NSGs and security lists
must be reviewed together before deployment.

Production must support integration with pre-existing network
infrastructure, including existing DRG and hub resources.
Existing production resources must not be recreated or imported
without an explicit migration decision.

## 7. Governance strategy

Governance must be hierarchical and additive.

The intended hierarchy is:

1. Tenancy-level controls.
2. Environment compartment controls.
3. Application or workload compartment controls.
4. Restricted workload controls.

Lower-level configuration must not weaken mandatory
higher-level security requirements.

Restricted workloads may use OCI Security Zones and additional
security controls where appropriate.

Governance implementation will be managed through reusable
modules and environment configuration.

## 8. Identity and CI authentication

Local administrative bootstrap and normal CI deployments
are separate security workflows.

The intended CI authentication model is OCI Workload Identity
Federation using GitHub Actions OIDC, subject to OCI feature
and policy validation.

The target is short-lived authentication rather than
long-lived OCI API keys for normal deployment operations.

Any bootstrap credential or state access credential must be
restricted, protected and rotated.

CI identities must have environment-specific permissions
and least-privilege policies.

## 9. State management

State must be isolated by stack and environment.

The backend decision is pending validation.

OCI Object Storage is the preferred storage location for the
initial design, but OpenTofu backend compatibility, locking, access
controls, recovery and operational behavior must be tested.

No state files may be committed to Git.

## 10. Security and policy validation

The project will use multiple layers of validation:

- OpenTofu formatting and validation.
- Checkov infrastructure scanning.
- OPA and Rego policy checks.
- OCI-native governance and security services.
- Reviewed OpenTofu plans.
- Protected deployment approvals.

Passing static checks does not replace reviewing the actual
deployment plan or validating deployed OCI resources.

## 11. Golden Image Factory

The Golden Image Factory is a separate capability.

It will provide:

- Hardened base images.
- Automated image build and testing.
- Vulnerability and compliance scanning.
- Image approval and publication.
- Approved image OCID distribution.
- Image lifecycle management.

Application provisioning workflows should consume approved
image identifiers rather than arbitrary marketplace images.

This capability is a roadmap item until the pipeline and
enforcement controls are implemented and verified.

## 12. Production repository strategy

The POC starts as a monorepo.

After module boundaries and operational workflows stabilize,
the following separation may be adopted:

- `oci-lz-modules`
- `oci-lz-platform`
- `oci-lz-applications`
- `oci-lz-image-pipeline`

Repository separation will be based on ownership, deployment
permissions, release lifecycle and operational independence.

It is not required for the initial POC.

## 13. Consequences

Positive:

- Faster initial development.
- Clear separation of deployment responsibilities.
- Reusable infrastructure components.
- Consistent governance and validation.
- Easier POC demonstration and architecture review.

Trade-offs:

- The monorepo requires clear ownership and CI path filtering.
- Independent states require explicit dependency management.
- OCI backend and OIDC integration require validation.
- Production repository separation will require a planned migration.

## 14. Review conditions

Revisit this ADR if:

- OpenTofu compatibility requires a different integration approach.
- OCI backend behavior does not meet state requirements.
- Production network integration changes the hub architecture.
- Repository ownership requires independent release cycles.
- Security or regulatory requirements require stronger isolation.

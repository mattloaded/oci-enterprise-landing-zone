# OCI Enterprise Landing Zone documentation

This is the single documentation entry point. Start with the architecture overview, then follow Platform or Application Landing Zone guides. Security and compliance automation applies across both.

## Start here
1. [Architecture overview](00-architecture/landing-zone-overview.md)
2. [Modular design principles](00-architecture/modular-design-principles.md)
3. [Component catalogue](00-architecture/component-catalog.md)
4. [Dependency model](00-architecture/dependency-and-integration-model.md)
5. [Capability status](60-reference/capability-status.md)

## Sections
- [00 — Architecture](00-architecture/README.md)
- [10 — Platform Landing Zone](10-platform/README.md)
- [20 — Application Landing Zone](20-application/README.md)
- [30 — Security and Compliance Automation](30-security-compliance/README.md)
- [40 — Delivery and Automation](40-delivery-automation/README.md)
- [50 — Operations](50-operations/README.md)
- [60 — Reference and History](60-reference/README.md)

## Status vocabulary
**Implemented** means present and supported by implementation evidence; **Partially implemented** means a limited first version exists; **Planned** means not yet implemented; **Optional** means selected according to organizational requirements; **Historical** means retained for traceability, not current-state authority.

The OCI POC infrastructure was cleaned in December 2026. The dedicated Object Storage backend compartment, bucket and state objects are retained. A design or historical apply record is not proof of current deployment.

## Conventions
- Logical modules do not automatically imply separate OpenTofu stacks or states.
- Every OCI resource has one authoritative state owner.
- Application modules consume platform contracts; they do not recreate shared platform resources.
- Keep module docs, component catalogue and capability status updated as implementation changes.

# Application Landing Zone

The Application Landing Zone provides repeatable, isolated environments for applications. It consumes shared Platform Landing Zone contracts and owns only application-specific resources.

- [Onboarding](onboarding/README.md): intake, validation, approval and provisioning.
- [Networking](networking/README.md): VCN, subnet tiers, NSGs and shared-hub attachment.
- [Identity and access](identity-and-access/README.md): application roles, groups and scoped policies.
- Application compartments are created by `stacks/16-application-compartments`.

Applications must not create or manage shared platform compartments, DRGs, hub VCNs or platform IAM resources.

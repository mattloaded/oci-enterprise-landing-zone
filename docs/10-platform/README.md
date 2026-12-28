# Platform Landing Zone

The Platform Landing Zone owns shared tenancy capabilities consumed by application landing zones.

- [Compartments](compartments/README.md): four environment roots and published IDs.
- [Networking](networking/README.md): core foundation, DRG, shared hub, routing and egress.
- [Identity and access](identity-and-access/README.md): platform identities, groups and policies.
- [Governance](governance/README.md): tags, quotas and shared guardrails.
- [Security](security/README.md): OCI-native security posture.

Applications consume these contracts; they do not recreate shared platform resources.

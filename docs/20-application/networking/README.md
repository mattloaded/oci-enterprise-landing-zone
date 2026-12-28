# Application networking

Own application-specific VCNs, subnet tiers, route tables, NSGs and DRG attachments. Consume the shared DRG/hub contract from the Platform Landing Zone.

## Target pattern
An application VCN is isolated within its application compartment. The POC design used Web, App and DB tiers with tier-specific route tables and security boundaries. Application-tier access should be limited to approved sources; database access should be narrower.

Platform controls the shared DRG, route distribution and egress. Applications must not create their own DRG or hub.

## Validation
- VCN CIDR uniqueness; subnet containment and non-overlap.
- Correct compartment parentage and ownership.
- Approved DRG attachment and route-table associations.
- Route propagation, return paths and egress.
- NSG/security-list least privilege.
- OSN access through approved Service Gateway.
- Post-deployment reachability and negative isolation tests.

No current application VCN deployment is implied; POC resources were cleaned. Historical CIDRs and routes are examples only.

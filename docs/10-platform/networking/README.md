# Platform networking

Own shared network foundations consumed by application spokes: Core LZ prerequisites, DRG ownership, shared hub VCN, route tables/distributions, centralized connectivity, approved egress, Service Gateway/OSN access and network observability.

The historical POC network was coupled to `stacks/10-core` and `modules/hub-lz`. OCI resources were cleaned; code is retained as reference, not evidence of live deployment. The final egress pattern, NVA requirement, routing policy and security enforcement must be reviewed before redeployment.

Platform owns the shared DRG/hub. Applications consume identifiers and attachment contracts; they do not create their own hub/DRG. Validate CIDRs, route propagation, NSGs/security lists, return paths and egress. A DRG provides routing, not firewall enforcement. Historical CIDRs and temporary rules are not production defaults.

See [Application networking](../../20-application/networking/README.md) and the [historical POC network note](../../60-reference/history/legacy-poc-networking.md).

# OCI Enterprise Landing Zone — architecture overview

## Purpose
The repository is evolving from a POC into a modular OCI Platform Landing Zone and Application Landing Zone. Shared enterprise capabilities are separated from application-specific capabilities through explicit ownership and contracts.

This is the target architecture, not a claim that every component is deployed. OCI POC infrastructure was cleaned in December 2026; the backend compartment, Object Storage bucket and state objects are retained.

**Architecture diagram:** [Modular Platform and Application Landing Zone](modular-landing-zone-architecture.md).

## Platform Landing Zone
The platform layer provides shared capabilities consumed by multiple applications:
- Environment roots: `poc-cmp`, `dev-cmp`, `nonprod-cmp`, `prod-cmp`.
- Core tenancy foundations and shared DRG ownership.
- Shared network hub, centralized routing and approved egress.
- Platform IAM users, groups and scoped policies.
- Governance controls: tagging, quotas and organization guardrails.
- Centralized observability and logging.
- Common security and compliance controls.

## Application Landing Zone
The application layer consumes platform contracts and owns application-specific resources:
- Request intake, schema/semantic validation and approval.
- One application child compartment under the selected environment root.
- Application IAM roles, groups and scoped policies.
- Application VCN, subnet tiers, NSGs and approved DRG attachment.
- Optional workload compute, databases, image pipelines and application services.

Applications must not recreate shared DRGs, hub networks, platform identity boundaries or shared governance baselines.

## Cross-cutting security and delivery
Both layers use pull-request validation, OpenTofu validation/planning, policy checks, IaC scanning, secrets/dependency/source scanning where applicable, protected approvals, exact saved-plan apply and audit evidence.

## Logical modules versus stacks
A logical module describes architectural responsibility and contract. A stack is an independently executed OpenTofu root with its own backend state and lifecycle. Several logical modules may currently share one stack. Splitting stacks requires explicit resource ownership and state-migration design.

Current roots include `10-core`, `15-compartments`, `16-application-compartments`, `20-governance`, `60-iam`, `65-app-iam` and `66-iam-policies`. Code presence does not imply active deployment or live OCI resources.

## Lifecycle
1. Platform publishes environment roots and shared service contracts.
2. Application team submits an onboarding request.
3. Request is validated and reviewed; platform defaults remain controlled by platform owners.
4. Application compartment plan is generated in request-specific state and reviewed.
5. Protected apply provisions the compartment and publishes its OCID.
6. Application IAM, networking and optional components use their owning stacks.
7. Post-deployment checks verify parentage, IAM scope, network routes/security and required controls.
8. Changes and retirement follow explicit ownership, plan, approval and verification.

A complete parent orchestrator across these stages is a target capability, not a completed workflow.

## Network design direction
The intended pattern is a platform-owned hub and DRG with application VCNs as spokes. The former POC used a hub VCN, DRG and application VCNs; its OCI resources were cleaned. The final egress design, NVA requirement, route policy and security enforcement must be reviewed before redeployment.

Application VCNs are expected to use Web/App/DB subnet tiers, tier-specific route tables and NSGs. OSN access and internet egress follow approved platform routing. A DRG provides routing, not firewall enforcement. Historical CIDRs, routes and temporary access rules are not production defaults.

See [Platform networking](../10-platform/networking/README.md) and [Application networking](../20-application/networking/README.md).

## State and ownership
Preserve the dedicated backend compartment, Object Storage bucket and state objects. Keep independent state boundaries. Never let two stacks manage the same OCI resource. A change in ownership requires a reviewed state migration and a plan showing no unintended replacement or destruction.

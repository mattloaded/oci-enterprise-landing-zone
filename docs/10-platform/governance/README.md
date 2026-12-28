# Platform governance

Own shared governance configuration: defined tags, quota baselines and organization guardrails.

Implementation reference: `stacks/20-governance`. Historical deployment details are retained in [the archived governance guide](../../60-reference/history/legacy-governance-pipeline-guide.md). See [ADR-0003](../../00-architecture/architecture-decisions/0003-governance-quota-baseline.md).

The POC previously deployed a defined-tag namespace and a shape-specific Compute quota policy targeting legacy application compartments. The tenancy has since been cleaned. These historical records do not establish a live baseline or approved quota model for the target environment hierarchy.

Before reuse, redesign quota targets, decide mandatory tags/defaults and review policy scope. Deployment requires a fresh plan and explicit approval.

# OpenTofu state management

## Backend
The repository uses OCI Object Storage through its S3-compatible endpoint. Bucket: `ocipoc-terraform-state`; region: `ap-mumbai-1`; namespace: `bmhssuiw7ifh`. Its dedicated compartment and state objects are intentionally retained after POC cleanup.

## State-key convention
| Stack | State key |
|---|---|
| 10-core | `landing-zone/10-core/terraform.tfstate` |
| 15-compartments | `landing-zone/15-compartments/terraform.tfstate` |
| 16-application-compartments | `landing-zone/16-application-compartments/<request-id-lowercase>/terraform.tfstate` |
| 20-governance | `landing-zone/20-governance/terraform.tfstate` |
| 60-iam | `landing-zone/60-iam/terraform.tfstate` |
| 65-app-iam | `landing-zone/65-app-iam/terraform.tfstate` |
| 66-iam-policies | `landing-zone/66-iam-policies/terraform.tfstate` |

Verify each backend file before operating. These are repository conventions, not proof that each state currently contains resources.

## Safeguards
- Never delete backend compartment, bucket or state objects as part of application cleanup.
- Never share one state key across independent roots or let two states own one resource.
- Back up/version state before migrations and document recovery.
- Use read-only state inspection and fresh plans before changes.
- Use explicit moved blocks or controlled state commands for ownership/address changes.
- Stop on unexpected create, replacement or destroy actions.
- Do not use `tofu destroy` as routine repository cleanup.

State migration is a separate reviewed change with rollback planning. Documentation changes do not authorize state operations.

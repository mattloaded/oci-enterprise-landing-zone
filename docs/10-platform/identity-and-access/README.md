# Platform identity and access

Platform IAM owns privileged platform identities, platform groups, memberships and platform-scoped OCI IAM policies. Application roles and application-scoped access belong to the Application Landing Zone.

Implementation references: `stacks/60-iam` and policy management in `stacks/66-iam-policies`. The latter is a cross-cutting control; policy ownership and scope must be explicit.

Required controls: least privilege, explicit compartment scope, no unjustified tenancy-wide grants, separate identity lifecycle from infrastructure deployment, policy validation, protected environments and exact saved-plan apply. Existing POC roles are not a production role catalogue.

# Application identity and access

Own application role definitions, group memberships and policies scoped to the application's compartment and approved shared services.

The repository includes `stacks/65-app-iam` and policy resources in `stacks/66-iam-policies`. Earlier POC role/group assignments were built around legacy APP-DEV and APP-TEST compartments; they are not the final multi-environment role catalogue.

Target controls: central approved role/permission catalog, application-specific groups, least privilege, explicit compartment scope, default denial of cross-application access, wildcard/tenancy-wide grant detection, separate plan and protected apply, joiner/mover/leaver lifecycle and periodic access review.

Application IAM consumes the verified application compartment ID; it does not create platform identities or shared network permissions.

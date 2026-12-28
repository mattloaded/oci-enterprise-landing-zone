# ADR-0004: Cloud Guard POC Baseline

**Status:** Accepted

**Date:** 2026-12-10

## Context

The OCI Landing Zone POC requires a basic Cloud Guard demonstration to showcase security monitoring and detector capabilities.

The POC is intended for demonstration purposes. Therefore, unnecessary customization and ongoing operational costs should be avoided.

## Current Environment

- Home region: `ap-mumbai-1` (Mumbai)
- Additional subscribed region: `us-ashburn-1` (Ashburn)
- Cloud Guard status: `DISABLED`

## Existing Detector Recipes

Six Oracle-managed detector recipes are available:

1. OCI Configuration Detector Recipe
2. OCI Activity Detector Recipe
3. OCI Threat Detector Recipe
4. OCI Instance Security Detector Recipe
5. OCI Container Security Config Recipe
6. OCI Instance Security Detector Recipe - Enterprise

All six recipes are Oracle-owned and in ACTIVE lifecycle state.

## Architecture Decision

1. Reuse existing Oracle-managed detector recipes.
2. Avoid cloning or creating custom detector recipes.
3. Keep Cloud Guard disabled during regular POC development.
4. Enable Cloud Guard during demonstration preparation.
5. Configure the tenancy-level target for the demonstration.
6. Validate detector functionality and demonstrate findings.
7. Disable Cloud Guard after the demonstration.

## Cost Considerations

Cloud Guard will remain disabled outside the demonstration window to minimize ongoing service usage.

Actual costs, if any, will depend on the enabled services and OCI pricing applicable to the tenancy.

## Validation

The following OCI CLI commands were used:

```cmd
oci iam region-subscription list --tenancy-id %TENANCY_OCID% --all
```

```cmd
oci cloud-guard detector-recipe list --compartment-id %TENANCY_OCID% --all
```

```cmd
oci cloud-guard configuration get --compartment-id %TENANCY_OCID%
```

The configuration validation returned:

```json
{
  "status": "DISABLED",
  "reporting-region": null,
  "self-manage-resources": null,
  "service-configurations": null
}
```

## Outcome

The Cloud Guard baseline is validated. No Cloud Guard resources need to be enabled or customized during the current development phase.
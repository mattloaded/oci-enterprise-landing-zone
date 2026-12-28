# Deployment lifecycle

## Before deployment
Confirm tenancy, region, environment, compartment, module owner and prerequisites. Validate request schema/semantics, run tests, formatting, OpenTofu validation and security gates. Confirm backend key and state owner. Generate a fresh plan and inspect every action.

## Approval and apply
Apply only through the protected apply workflow. Verify source commit, plan run, artifact provenance and request identity. Obtain required GitHub Environment approval. Apply the exact saved plan. Stop if the artifact is stale, unavailable or inconsistent with the reviewed source.

## After deployment
Verify resource IDs, compartment parentage, tags, IAM scope, VCN/DRG/routes/NSGs and reachability where applicable. Record run links, outputs, verification and exceptions. Update module docs and capability status.

## Decommissioning
Inventory dependencies, state owners, IAM references, network attachments, logging and backend dependencies. Produce a separate reviewed plan, require explicit approval and preserve shared platform/backend resources.

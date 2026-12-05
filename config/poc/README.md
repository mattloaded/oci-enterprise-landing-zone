# POC – OCI Hub and Spoke Network

## Objective

Build a non-production proof of concept using Oracle Core Landing Zone v1.6.1 and OpenTofu.

The POC evaluates a hub-and-spoke network architecture using a newly created Dynamic Routing Gateway (DRG), Hub VCN, and the DMZ VCN topology provided by Oracle Core Landing Zone deployment option 3.

## Architecture

- New POC DRG.
- New Hub VCN.
- DMZ VCN topology associated with deployment option 3.
- App-Dev VCN attached to the DRG.
- App-Test VCN attached to the DRG.
- Private workload networking.
- No application workloads in the initial deployment.

## Explicit exclusions

The initial POC does not deploy:

- Network Virtual Appliance or firewall.
- OCI Bastion service.
- Bastion or jump-host instances.
- Public ingress.
- Internet Gateway.
- Production workloads.

## Network address plan

| Network | CIDR |
|---|---|
| Hub VCN | 10.10.0.0/16 |
| App-Dev VCN | 10.20.0.0/16 |
| App-Test VCN | 10.30.0.0/16 |

These ranges are proposed POC allocations and must be checked against existing OCI networks before deployment.

## Routing and security validation

Before deployment, review:

1. DRG route tables and route distributions.
2. DRG attachment route associations.
3. Hub and spoke VCN route tables.
4. Cross-VCN reachability.
5. NSG and security-list rules.
6. Internet and service-gateway routing.
7. The behavior of the DMZ topology when no NVA is deployed.

Do not assume that DRG attachment alone establishes network isolation.

## Deployment status

This document describes the intended design. It does not indicate that OCI resources have been deployed or that the configuration has passed POC-specific validation.

The upstream Core Landing Zone root configuration has been initialized and validated with OpenTofu 1.13.11. The POC-specific configuration and deployment behavior remain to be validated.
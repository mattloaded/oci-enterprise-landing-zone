# Historical POC network design note

This file preserves the original `config/poc/README.md` content in condensed historical form. It is not a deployment guide or production architecture.

## Original objective
The early POC evaluated an OCI hub-and-spoke topology using Oracle Core Landing Zone v1.6.1, OpenTofu, a newly created DRG, a Hub VCN and the DMZ VCN topology from Core Landing Zone deployment option 3.

## Proposed topology
- New POC DRG and Hub VCN.
- App-Dev and App-Test VCNs attached to the DRG.
- Private workload networking; no initial application workloads.
- Initial exclusions: NVA/firewall, OCI Bastion, jump host, public ingress and Internet Gateway.

## POC address plan
| Network | CIDR |
|---|---|
| Hub VCN | 10.10.0.0/16 |
| App-Dev VCN | 10.20.0.0/16 |
| App-Test VCN | 10.30.0.0/16 |

These were proposed POC allocations only and required overlap checks before use. Later design discussions considered an Ubuntu NVA for centralized egress; that later proposal supersedes the original exclusion for NVA in some POC design iterations, but neither should be treated as a production decision.

## Required validation
Review DRG route tables/distributions, attachment associations, hub/spoke route tables, cross-VCN reachability, NSGs/security lists, internet and Service Gateway routes, and behavior of any DMZ topology. DRG attachment alone does not establish network isolation.

The former POC OCI resources were cleaned in December 2026. Any redeployment requires a fresh architecture review, current CIDR validation and approved plan.

# oci-enterprise-landing-zone
OCI Landing Zone

@'
# OCI Enterprise Landing Zone

## Objective

Build a standardized OCI enterprise landing zone
using Terraform, GitHub Actions and OCI-native governance.

## Architecture

- Platform Landing Zone
- Application Landing Zone
- Centralized IAM
- Policy as Code
- Terraform Infrastructure as Code
- GitHub Actions CI/CD
- OCI Governance and Security
- Isolated Hub and Spoke Networking

## Technology Stack

- Oracle Cloud Infrastructure
- Terraform
- OCI Terraform Provider
- GitHub Actions
- Checkov

## Deployment Structure

- Platform Foundation
- Platform IAM
- Application IAM
- Platform Networking
- Governance

## Security Principles

- Least privilege
- Separation of duties
- Remote Terraform state
- Controlled deployments
- Security scanning
- Auditable infrastructure changes
'@ | Set-Content README.md
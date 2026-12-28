# Security and compliance automation

Security validation is cross-cutting for Platform and Application Landing Zone changes. It should be reusable, independently versioned and integrated into PR and deployment workflows.

- [Policy as Code](policy-as-code/README.md)
- [IaC scanning](iac-scanning/README.md)
- [Code, dependency and secrets scanning](code-and-dependency-scanning/README.md)
- [Pipeline security gates](pipeline-security-gates/README.md)

Objectives: detect unsafe configuration before approval, enforce organization-specific rules, publish actionable findings, distinguish blocking failures/warnings/exceptions and allow tools to be added without coupling them to individual infrastructure modules.

All future scanners and policy engines remain Planned until configured, tested and enforced.

# Modular Landing Zone roadmap

## Foundation and architecture
- [x] Agree four environment-root compartment naming contract.
- [x] Define request-driven application compartment contract and per-request state convention.
- [ ] Publish stable platform outputs and module versioning.
- [ ] Finalize shared networking architecture and resource ownership.
- [ ] Define production-ready platform IAM and governance baselines.

## Application Landing Zone
- [x] Request intake, schema/semantic validation and PR generation.
- [x] Application compartment plan/apply workflow implementation.
- [ ] Finalize application role catalogue and policy scope.
- [ ] Implement reusable application VCN/spoke capability consuming platform DRG/hub outputs.
- [ ] Add optional component interfaces and per-application enablement.
- [ ] Implement parent orchestration and post-deployment verification.

## Security and compliance
- [x] Initial Python IAM policy validator and positive/negative fixtures.
- [ ] Evaluate OPA/Rego with Conftest.
- [ ] Integrate Checkov or equivalent with tested OpenTofu coverage.
- [ ] Add secrets scanning.
- [ ] Add dependency and source-code scanning where applicable.
- [ ] Standardize PR, plan, approval and apply security gates.
- [ ] Define severity thresholds, exception workflow and reporting.

## Operations and enterprise readiness
- [ ] Test state backup/recovery and migration procedures.
- [ ] Standardize workflow permissions, action pinning and credential lifecycle.
- [ ] Define monitoring, alerting, log retention and incident ownership.
- [ ] Define module support, versioning, compatibility and decommission lifecycle.
- [ ] Review repository transfer and organization tenancy onboarding checklist.

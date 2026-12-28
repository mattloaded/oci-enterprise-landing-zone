# Modular design principles

1. **Clear ownership:** every OCI resource has one authoritative module/stack owner.
2. **Shared platform:** environment roots, DRG/hub, platform IAM, governance and observability are established once.
3. **Application isolation:** each application receives only its own compartment, IAM, network and optional services; cross-application access is denied by default.
4. **Contracts before orchestration:** document inputs, outputs, prerequisites, state owner, workflow and recovery before integrating modules.
5. **Logical modularity is not state fragmentation:** split roots only when ownership, dependencies and migration benefits are clear.
6. **Validated configuration:** use versioned schemas, semantic rules, controlled catalogs and trusted platform defaults.
7. **Secure delivery by design:** policy checks, scanning, protected approvals and exact saved-plan apply are architecture controls.
8. **Fail closed:** unexpected plan actions, invalid policies, missing approvals or stale artifacts stop the pipeline.
9. **Optional means opt-in:** workload compute, databases, image factories and advanced services are enabled only by explicit approved requirements.
10. **Evidence and status:** distinguish implemented, partially implemented, planned, optional and historical capabilities.

# Modular Platform and Application Landing Zone architecture

> **Target architecture and ownership model.** Solid connections show intended dependencies. Dashed connections identify planned or optional capabilities. This diagram does not assert that OCI resources are currently deployed.

```mermaid
flowchart TB
    subgraph SEC["Cross-cutting security and delivery"]
        PR["Pull request validation<br/>format • tests • schema"]
        PAC["Policy as Code<br/>Python IAM rules today<br/>OPA / Conftest planned"]
        SCAN["Security scanning<br/>Checkov / IaC scanning planned<br/>secrets & dependency scanning planned"]
        PLAN["OpenTofu plan<br/>reviewable saved artifact"]
        APPROVE["Protected approval"]
        APPLY["Apply exact approved plan"]
        VERIFY["Post-deployment verification<br/>and audit evidence"]
        PR --> PAC --> SCAN --> PLAN --> APPROVE --> APPLY --> VERIFY
    end

    subgraph PLATFORM["Platform Landing Zone — shared ownership"]
        ENV["Environment compartment foundation<br/>poc-cmp • dev-cmp • nonprod-cmp • prod-cmp<br/>Stack 15"]
        CORE["Core foundation and shared DRG<br/>Stack 10 / target core"]
        HUB["Shared hub networking<br/>routing • approved egress • OSN access<br/>historical POC module; target review"]
        PIAM["Platform IAM<br/>Stack 60"]
        GOV["Governance<br/>tags • quotas • guardrails<br/>Stack 20"]
        OBS["Observability and logging<br/>target capability"]
        ENV --> CORE
        CORE --> HUB
    end

    subgraph APPLICATION["Application Landing Zone — per-application ownership"]
        INTAKE["Application request intake<br/>schema + semantic validation"]
        CMP["Application child compartment<br/>Stack 16 • request-specific state"]
        AIAM["Application IAM<br/>Stack 65 / policy scope Stack 66"]
        VCN["Application VCN / spoke<br/>subnet tiers • NSGs • route tables"]
        OPT["Optional application components<br/>compute • database • image pipeline"]
        INTAKE --> CMP
        CMP --> AIAM
        CMP --> VCN
        AIAM --> OPT
        VCN --> OPT
    end

    ENV -->|"selected environment OCID"| CMP
    HUB <-->|"platform DRG / routing contract"| VCN
    PIAM -.->|"platform access boundaries"| AIAM
    GOV -.->|"shared guardrails"| CMP
    GOV -.-> VCN
    OBS -.->|"central telemetry"| HUB
    OBS -.-> VCN

    subgraph STATE["Protected state and evidence"]
        BACKEND["OCI Object Storage backend<br/>dedicated compartment + bucket<br/>preserve state objects"]
        STATES["Isolated state per stack / request<br/>no shared resource ownership"]
    end
    BACKEND --> STATES
    PLAN -.-> STATES
    APPLY -.-> STATES

    classDef planned stroke-dasharray: 5 5;
    class SCAN,OBS,OPT planned;
```

## Ownership and integration boundaries

| Capability | Owner | Consumer / dependency |
|---|---|---|
| Environment root compartments | Platform, Stack 15 | Application compartment factory |
| Core foundation, DRG and hub | Platform | Application VCN spokes |
| Platform IAM and governance | Platform | Both landing-zone layers |
| Application child compartment | Application, Stack 16 | Application IAM, networking and optional services |
| Application IAM | Application, Stack 65; policy scope coordinated with Stack 66 | Application workloads and teams |
| Security validation | Cross-cutting CI/CD | Every relevant PR, plan and apply |
| OpenTofu state and backend | Per-stack ownership; backend is protected shared infrastructure | Each independently managed stack |

## Reading the status correctly

- The four environment roots, application compartments and other POC infrastructure were cleaned from OCI. The diagram describes intended ownership and future deployment flow, not live resources.
- Stack 15 remote state was inspected and empty after cleanup. Other state keys must be inspected independently before any future operation.
- The dedicated backend compartment, Object Storage bucket and state objects are intentionally retained.
- The Checkov/IaC scanning and OPA/Conftest stages are planned. The repository has an initial, limited Python IAM policy validator; it is not a complete OCI IAM policy parser.
- Observability and optional workload components are shown as target capabilities and require implementation/approval before use.
- Logical components do not have to map one-to-one to OpenTofu stacks. Each OCI resource must have exactly one authoritative state owner.

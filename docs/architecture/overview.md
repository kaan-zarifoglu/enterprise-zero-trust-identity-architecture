# Architecture overview

This lab applies three Zero Trust principles to identity for a fictional enterprise: verify explicitly, use least privilege and assume breach. It runs with one pilot identity. Status and limits of each control are in the [evidence index](../../evidence/).

![Zero Trust identity overview](diagrams/01-identity-overview.png)

The [diagram pack](diagrams/) also covers access decisions, emergency access monitoring, and workload identity with Terraform state.

## Components

```mermaid
flowchart LR
    subgraph ids["Identities"]
        pilot["Pilot employee"]
        guest["B2B guest"]
        emerg["Two emergency accounts"]
        gha["GitHub Actions"]
    end

    subgraph entra["Microsoft Entra ID"]
        groups["Security and licence groups"]
        ca["Conditional Access<br/>MFA and device trust (Report-only)"]
        app["Pilot lab app"]
        wid["Workload identity<br/>federated credential"]
        review["Access reviews"]
    end

    subgraph azure["Azure"]
        pim["PIM eligibility<br/>Tag Contributor"]
        rg["Lab resource group"]
        law["Central Log Analytics workspace"]
        alert["Emergency sign-in alert"]
    end

    pilot --> groups
    guest --> groups
    groups -- "pilot group" --> ca
    ca --> app
    review --> groups
    pilot --> pim
    pim --> rg
    gha -- OIDC token --> wid
    emerg -- "sign-in logs" --> law
    law --> alert
    alert --> mail["Operator email"]
```

## Privileged access flow

```mermaid
sequenceDiagram
    actor P as Pilot
    participant PIM as Entra PIM
    actor A as Approver
    participant RG as Lab resource group
    P->>PIM: Request activation with MFA and justification
    PIM->>A: Ask for approval
    A->>PIM: Approve
    PIM->>RG: Grant Tag Contributor for at most one hour
    P->>RG: Write tag
    Note over PIM,RG: Activation expires
    P->>RG: Write tag again
    RG-->>P: AuthorizationFailed
```

## Trust boundaries

| Boundary | Control at the boundary |
| --- | --- |
| User to application | Conditional Access on group and target application |
| Standing access to privileged access | PIM eligibility, approval and expiry |
| External organisation to tenant | B2B invitation, explicit group membership |
| GitHub to tenant | OIDC federation bound to one repository environment |
| Operator workstation to Terraform state | Entra authentication, storage firewall and container role assignment |

## Ownership

Terraform manages the lab objects listed in the [root README](../../README.md#terraform-roots). Authentication method settings, emergency account creation and role assignment, the Entra diagnostic export and the one-time access review were configured manually. Existing tenant policies and Landing Zone resources stay outside these roots.

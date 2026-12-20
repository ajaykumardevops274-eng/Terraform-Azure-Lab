# Azure Enterprise Secure Cloud Platform

**Secure Azure Landing Zone | Hub-Spoke Networking | Terraform | DevSecOps | Hybrid Connectivity**

[![Enterprise Security CI](https://github.com/ajaykumardevops274-eng/Terraform-Azure-Lab/actions/workflows/enterprise-security.yml/badge.svg)](https://github.com/ajaykumardevops274-eng/Terraform-Azure-Lab/actions/workflows/enterprise-security.yml)
![Terraform](https://img.shields.io/badge/Terraform-IaC-623CE4)
![Azure](https://img.shields.io/badge/Microsoft-Azure-0078D4)
![Status](https://img.shields.io/badge/Status-Foundation%20%2B%20Blueprint-orange)

> **Portfolio reference architecture, not a production deployment.** Foundation code exists; cloud deployment and integration tests are not yet verified.

## Explore the project

| Area | Start here |
|---|---|
| Architecture and component interactions | [Architecture guide](docs/ARCHITECTURE.md) |
| Request, network, hybrid and telemetry paths | [Traffic flows](architecture/traffic-flows.md) |
| What is implemented vs planned | [Delivery status](docs/PROJECT-STATUS.md) |
| Implementation milestones | [Engineering roadmap](docs/ROADMAP.md) |
| Deployment and verification | [Deployment runbook](runbooks/deploy.md) |
| Security testing and tools | [DevSecOps playbook](security/scanning-playbook.md) |
| Interview-ready project explanation | [Interview walkthrough](docs/INTERVIEW-WALKTHROUGH.md) |
| Operations and disaster recovery | [Operations](docs/OPERATIONS.md) |
| Architecture decisions | [Decision records](docs/DECISIONS.md) |

## Platform blueprint

```mermaid
flowchart TB
  Users[Internet users] --> DNS[Azure DNS]
  DNS --> AFD[Front Door Premium + WAF]
  AFD --> Origin[Compatible application origin]
  Origin --> Apps[App workload]
  Apps --> DB[(Private PostgreSQL)]
  Apps --> KV[Key Vault private endpoint]
  Corp[On-premises] --> Hybrid[VPN / ExpressRoute]
  Hybrid --> Hub[Hub: Firewall / Bastion / Routing]
  Hub --- SpokeA[Application spoke]
  Hub --- SpokeD[Data spoke]
  SpokeA --- Apps
  SpokeD --- DB
  Apps -. Telemetry .-> LAW[Azure Monitor / Log Analytics]
  LAW --> SOC[Microsoft Sentinel]
  SOC --> LA[Logic App playbooks]
```

*Logical target architecture; not all nodes are deployed or necessarily inline in one packet path.*

---

## Technical implementation overview

**Enterprise architecture reference + Terraform foundation + DevSecOps pipeline** for an Azure hub-and-spoke application platform.

> **Implementation status:** This repository includes an executable **foundation** for hub/spoke networking, NSGs, route tables, Log Analytics, diagnostic settings, Key Vault and private DNS, plus a CI security pipeline. Other services are documented as **design blueprints / implementation backlog**, not falsely represented as deployed or production-ready.

## Architecture at a glance

```text
Public clients
  -> Azure DNS (authoritative zone; optional)
  -> Azure Front Door Premium + WAF + HTTPS
  -> Private Link origin (design option) -> Application Gateway WAF v2
  -> Application tier (AKS/App Service/VMSS design)
  -> Internal Load Balancer (where appropriate)
  -> Private PostgreSQL Flexible Server (private DNS)
                    |
     Private Endpoints: Key Vault / Storage / PaaS
                    |
 Hub VNet: Azure Firewall + Bastion + VPN Gateway / ExpressRoute Gateway
    |-- spoke-app: App Gateway, application workloads
    |-- spoke-data: PostgreSQL / data services
    |-- spoke-management: monitoring / automation
 On-premises -> Site-to-Site VPN OR ExpressRoute (optional alternative transports)
 Remote engineers -> Point-to-Site VPN (optional)
 Logs/metrics -> Azure Monitor -> Log Analytics -> Sentinel
 VM guest logs -> Azure Monitor Agent -> DCR -> Log Analytics
 Incidents -> Action Groups / Logic Apps -> notifications or workflows
 CI -> Gitleaks / TruffleHog / Checkov / KICS / SonarQube / OWASP ZAP
```

**Important:** Front Door, App Gateway and internal Load Balancer are not necessarily a single mandatory chain; traffic path depends on origin type, private connectivity and application topology. ExpressRoute is a private connectivity service, **not a VPN tunnel**. Azure DNS alone does not proxy traffic.

## Repository map
- `architecture/`: detailed diagrams, packet paths, hybrid network, operations, implementation matrix
- `terraform/foundation/`: functional core landing-zone Terraform
- `pipelines/`: GitHub Actions static checks and sample Azure DevOps CI
- `security/`: sample scan commands and threat model
- `runbooks/`: deployment, validation, cleanup and costs

## Foundation deploys
- Resource group; hub, app and data VNets; VNet peering
- NSGs with default deny inbound and selected HTTPS ingress to app subnet
- Route table **created but not attached** until firewall is deployed; avoids blackholing traffic
- Log Analytics workspace and subscription-independent Azure Monitor baseline
- Key Vault with RBAC and public network access disabled
- Private DNS zone for Key Vault and VNet links
- Key Vault private endpoint with DNS zone group

## Blueprint services (not yet deployed by foundation)
Azure Firewall + UDR attachment; Azure Bastion; Azure NAT Gateway; S2S/P2S VPN; ExpressRoute; Front Door Premium + WAF; Application Gateway WAF; internal LB; AKS or VMSS app; PostgreSQL Flexible Server; Function App; Logic Apps; Azure Monitor Agent and DCR association; Sentinel onboarding and analytics; complete alert rules; application tracing. Each requires independent sizing, identity, routing, DNS, certificates and cost review.

## Getting started
Read [deployment runbook](runbooks/deploy.md), then [traffic flows](architecture/traffic-flows.md). Run security checks before applying. **Never put credentials in tfvars, repository secrets in logs, or state files in Git.**

## Portfolio interview story
“I designed a hub-spoke Azure platform with segmented app and data spokes, private endpoints and centralized logging. The repository demonstrates Terraform network and security foundations and documents the integration patterns for Front Door, App Gateway, private PostgreSQL, hybrid connectivity and a security-gated CI/CD process. Advanced components are architectural blueprints pending deployment and integration testing.”

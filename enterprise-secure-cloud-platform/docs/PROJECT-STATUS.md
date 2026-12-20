# Delivery status and evidence register

**Last updated:** 2026-12-20. This is a portfolio engineering project, not a claim of a deployed production platform.

| Capability | Status | Evidence / next step |
|---|---|---|
| Terraform network foundation | Implemented in source | Run fmt, validate, plan and Azure deployment |
| Hub/spoke peering | Implemented in source | Test peering connectivity and routes |
| NSG / route table | Implemented in source | Add explicit deny and enforce policy before production |
| Log Analytics + VNet diagnostic setting | Implemented in source | Validate diagnostic category and ingestion |
| Key Vault private endpoint / DNS | Implemented in source | Validate private DNS from test VM |
| Gitleaks / TruffleHog / Checkov | Workflow configured | Run CI and inspect reports |
| KICS / SonarQube / OWASP ZAP | Integration guidance | Configure CI services and test endpoint |
| Azure Firewall / NAT / Bastion | Planned | Add optional Terraform modules and routing tests |
| VPN S2S / P2S / ExpressRoute | Planned | Requires on-premises or provider prerequisites |
| Front Door / App Gateway / ILB | Planned | Select compatible origin and TLS architecture |
| App / PostgreSQL / Functions / Logic Apps | Planned | Implement app and data tiers |
| AMA / DCR / Sentinel | Planned | Configure data sources and incident playbooks |

## Definition of done
A feature is **implemented** when its code is present. It is **validated** only after successful automated checks. It is **deployed** only after an Azure apply and resource verification. It is **production-ready** only after security, operations, cost and DR acceptance tests.

Never claim test passes, deployed infrastructure, or SOC outcomes without captured evidence.

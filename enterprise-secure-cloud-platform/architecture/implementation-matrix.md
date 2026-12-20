# Implementation matrix

| Service | Role | Current status |
|---|---|---|
| Hub/spoke VNets + peering | Network segmentation | Terraform foundation |
| NSGs | Subnet access control | Terraform foundation |
| UDR | Forced tunneling after firewall exists | Route table only; not attached |
| Log Analytics | Central workspace | Terraform foundation |
| Key Vault + private endpoint + private DNS | Secret access privately | Terraform foundation |
| Azure DNS | Public domain records | Blueprint |
| Front Door Premium + WAF | Global edge and TLS | Blueprint |
| Application Gateway WAF v2 | Regional Layer 7 ingress | Blueprint |
| Internal Load Balancer | Layer 4 internal distribution | Blueprint |
| PostgreSQL Flexible Server | Managed relational database | Blueprint |
| Azure Monitor alerts | Operations signals | Blueprint |
| AMA + DCR | VM guest telemetry | Blueprint |
| Microsoft Sentinel | SIEM | Blueprint |
| Logic App | Incident automation | Blueprint |
| Function App | Event-driven code | Blueprint |
| Azure Firewall | Central inspection | Blueprint |
| NAT Gateway | Selected outbound egress | Blueprint |
| Bastion | Private VM administration | Blueprint |
| S2S VPN + P2S VPN | Hybrid / remote users | Blueprint |
| ExpressRoute | Provider-backed private WAN | Blueprint |
| AKS/App Service/VMSS | App workloads | Blueprint |
| Gitleaks/TruffleHog/Checkov/KICS | Repository/IaC checks | CI examples |
| SonarQube + OWASP ZAP | Code quality / dynamic security | Integration examples; require server/target |

**Architecture decisions:** Choose one primary application compute platform first; pick PostgreSQL networking mode (private access vs public access + private endpoint where supported); design DNS resolvers, routing, TLS certificates, identities and monitoring before deploying paid gateways.

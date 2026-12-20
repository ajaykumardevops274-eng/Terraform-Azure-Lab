# Interview walkthrough — 2 to 3 minutes

**Business requirement:** Design a secure Azure platform that can host customer-facing applications, privately access databases, connect to on-premises and provide central monitoring and security.

**My architecture:** I use a hub-spoke network to separate shared connectivity from application and data workloads. The hub is the planned location for Azure Firewall, VPN/ExpressRoute gateways and Bastion. App and data spokes use NSGs and private connectivity. Public entry uses Front Door with WAF and a compatible application origin. PostgreSQL is accessed privately, while Key Vault stores secrets with RBAC and private endpoint access.

**My delivery approach:** Terraform defines the network and shared services. The CI pipeline validates Terraform and runs secret and IaC scanning. The target release flow uses an OIDC Azure service connection, a saved Terraform plan, code review and approval before apply.

**Monitoring and incident response:** Azure Monitor sends supported resource logs to Log Analytics. For VMs, AMA and DCR collect guest data. Sentinel analytics and Logic App playbooks are planned for incident response.

**Honest implementation boundary:** The repository currently contains a coded foundation and design documentation. Full connectivity, application hosting, monitoring and security integrations are future phases; I would validate each through tests before claiming production readiness.

## Common interviewer questions
**Why hub and spoke?** Central policy and connectivity, while separating workloads.

**Does peering automatically allow spoke-to-spoke traffic?** No. Peering is nontransitive; transit needs an appropriately configured firewall/NVA, routes and forwarding.

**Why Private Endpoint?** It provides private IP access to supported Azure PaaS resources; DNS and RBAC still matter.

**How do you protect Terraform state?** Azure Blob backend with Azure AD authentication, scoped RBAC, encryption, access controls and state locking.

**Can ExpressRoute replace VPN?** It provides private connectivity through a provider, but is not automatically encrypted. VPN may remain as backup.

# Network design and security boundaries

| Network | CIDR | Purpose |
|---|---|---|
| Hub | 10.0.0.0/16 | Shared connectivity, future AzureFirewallSubnet, GatewaySubnet, AzureBastionSubnet |
| App spoke | 10.10.0.0/16 | Regional application subnet |
| Data spoke | 10.20.0.0/16 | Data service integration subnet |
| P2S clients (future) | 172.20.10.0/24 | Remote VPN client pool |

**Foundation subnets:** hub shared 10.0.10.0/24, app 10.10.1.0/24, data 10.20.1.0/24.

**Reserved gateway subnets (not provisioned):** `AzureFirewallSubnet` >= /26, `AzureBastionSubnet` >= /26, `GatewaySubnet` sized for selected gateway SKU. Confirm exact service requirements before creation.

**Peering is nontransitive.** Hub-spoke peering alone does not route traffic between spokes. Add a properly configured hub firewall/NVA, UDRs and peering flags when implementing spoke-to-spoke transit. Ensure return-path symmetry and avoid unintended bypass.

**Security controls:** least privilege Azure RBAC; managed identity; no public database access; subnet NSGs; explicit private DNS; WAF at appropriate ingress; centralized diagnostics; Azure Policy; TLS and encryption. Restrict outbound routes after proving connectivity.

**Cost:** VPN Gateway, ExpressRoute Gateway/circuit, Azure Firewall, Bastion, Application Gateway WAF, Front Door Premium, Sentinel ingestion and PostgreSQL may be expensive. Deploy incrementally and clean up test resources.

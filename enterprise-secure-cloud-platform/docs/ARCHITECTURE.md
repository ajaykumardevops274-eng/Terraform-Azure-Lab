# Architecture and design principles

## Logical architecture (future-state target)
```mermaid
flowchart TB
  Client[Public client] --> DNS[Public DNS]
  DNS --> AFD[Front Door Premium + WAF]
  AFD --> Origin[Supported private or public origin]
  Origin --> AppGW[App Gateway WAF, optional regional entry]
  AppGW --> APP[App tier: AKS / App Service / VMSS]
  APP --> PG[(PostgreSQL Flexible Server)]
  APP --> KV[Key Vault private endpoint]
  OnPrem[On-premises] --> VPN[VPN Gateway or ExpressRoute Gateway]
  Remote[Remote engineers] --> VPN
  VPN --> Hub[Hub VNet: firewall / Bastion / DNS]
  Hub --- AppSpoke[Application spoke]
  Hub --- DataSpoke[Data spoke]
  AppSpoke --- APP
  DataSpoke --- PG
  APP -. telemetry .-> LAW[Log Analytics]
  LAW --> Sentinel[Microsoft Sentinel]
  Sentinel --> Logic[Logic App playbook]
```

This is a **logical service map, not a validated packet-level topology**. An App Gateway hop after Front Door is optional and depends on origin compatibility. An internal load balancer is used only when required by the chosen compute platform.

## Network control plane
- Hub: shared routing, Azure Firewall, gateway, Bastion, optional DNS Private Resolver.
- App spoke: application entry, compute, NSGs, service-specific subnets.
- Data spoke: private database and private endpoint access.
- Management spoke: operations and security tooling when justified.
- Nontransitive VNet peering: add explicit forwarding/routing and symmetric return paths for transit.
- Hybrid: S2S VPN or ExpressRoute; P2S for remote users; carefully control propagated routes.

## Security
Entra ID + workload identities; Azure RBAC; private DNS; deny-by-default inbound; TLS; WAF; centralized logs; policy as code; secrets outside source; no broad inbound SSH/RDP.

## Design review questions
1. Is the Front Door origin type supported for Private Link?
2. Is App Gateway needed, or is Front Door + private origin enough?
3. Is the database configured for private access or private endpoint networking?
4. Are firewall UDRs, gateway transit, DNS and return paths consistent?
5. Which resource SKUs and regions are required?
6. What is the recovery target (RPO/RTO) and budget?

# End-to-end traffic flows

## 1. Public web request (target architecture)
1. Client resolves `app.example.com` using DNS. The DNS record points to Azure Front Door.
2. Front Door Premium terminates client TLS and evaluates edge WAF policies.
3. Front Door routes to its configured origin. **Private Link origin support is origin-specific; verify compatibility before choosing Application Gateway as a private origin.** A supported private origin such as an internal load balancer or App Service can be used where supported.
4. If Application Gateway is used as a reachable origin, App Gateway WAF evaluates Layer 7 requests, selects backend pool and performs health probes.
5. Backend app uses managed identity for Key Vault secrets and connects to PostgreSQL over private network + correct private DNS.
6. Response returns over the established reverse-proxy path. Do not expose PostgreSQL publicly.

## 2. East-west application traffic
App subnet -> permitted NSG rules -> data spoke peering -> private PostgreSQL endpoint (or private-access delegated subnet, depending on PostgreSQL networking mode). Configure private DNS resolution and route symmetry. Avoid routing to nonexistent firewall.

## 3. Outbound egress (future phase)
App -> spoke UDR 0.0.0.0/0 -> Azure Firewall private IP in hub -> policy checks -> Internet. NAT Gateway is an alternative outbound method for selected subnets; do not assume NAT and firewall are both required on the same path. Explicit routes and platform behavior determine egress.

## 4. Site-to-site VPN
On-prem router -> IPsec/IKE tunnel -> Azure VPN Gateway in GatewaySubnet -> routed hub/spoke prefixes -> app. Configure local network gateway, address spaces, BGP or static routes, and matching on-prem policies. **Requires real on-prem VPN device and public IP.**

## 5. Point-to-site VPN
Engineer VPN client -> Azure VPN Gateway P2S endpoint -> allocated client pool -> authorized private targets. Configure authentication, DNS, route distribution and access controls. Avoid overlapping address ranges.

## 6. ExpressRoute
On-prem WAN -> connectivity provider -> ExpressRoute circuit + private peering -> ExpressRoute gateway -> hub/spokes. Provisioning needs a carrier/provider and approved circuit; ExpressRoute is **not automatically encrypted**. Design private DNS and route propagation carefully.

## 7. Observability and incident workflow
VM -> Azure Monitor Agent -> Data Collection Rule -> Log Analytics workspace -> scheduled query alerts / Sentinel analytics -> action group or automation rule -> Logic App playbook. Azure Activity Logs and resource diagnostic settings are collected by their own configured paths, not by AMA.

## 8. DevSecOps release
Developer -> PR -> Terraform fmt/validate -> Gitleaks + TruffleHog + Checkov + KICS -> SonarQube analysis -> test deployment -> OWASP ZAP against authorized test endpoint -> security review -> saved Terraform plan -> manual approval -> apply. Gate on findings according to team policy; no automatic production apply from unreviewed branches.

# Engineering roadmap

## Phase 1 — Foundation and quality gates
- [x] Source-controlled hub/spoke Terraform
- [x] Key Vault private endpoint + private DNS
- [x] Log Analytics workspace
- [x] GitHub Actions validation/security workflow
- [ ] Successful terraform fmt / validate / plan evidence
- [ ] Automated Terraform tests and policy exceptions
- [ ] Harden NSG rules and verify diagnostic categories

## Phase 2 — Network services
- [ ] Azure Firewall + firewall policy + UDR + asymmetric-routing tests
- [ ] NAT Gateway outbound decision record
- [ ] Bastion + jump-host test
- [ ] Private DNS Resolver for hybrid name resolution
- [ ] S2S VPN and P2S VPN (optional, with lab prerequisites)
- [ ] ExpressRoute architecture and provider-dependent deployment guide

## Phase 3 — Application and data
- [ ] Front Door Premium + WAF and supported origin configuration
- [ ] Application Gateway WAF v2 with TLS certificates and probes
- [ ] Internal Load Balancer where application topology requires it
- [ ] AKS or App Service sample application
- [ ] PostgreSQL Flexible Server private connectivity + backup/restore
- [ ] Function App + Logic App integrations

## Phase 4 — Operations, security and release
- [ ] AMA + DCR + VM test workload
- [ ] Diagnostic settings and KQL alerts
- [ ] Sentinel onboarding, analytic rule and playbook
- [ ] SonarQube quality gate, KICS, authorized OWASP ZAP staging scan
- [ ] Environment-separated OIDC deployments and manual approval
- [ ] Cost estimates, SLOs, disaster recovery and evidence screenshots

**Delivery principle:** Make each phase deployable and tested before expanding scope.

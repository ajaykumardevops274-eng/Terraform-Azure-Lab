# Deployment and verification runbook

## Prerequisites
Azure subscription, sufficient RBAC, Azure CLI, Terraform >=1.6. Choose a globally unique Key Vault prefix and a region that supports the resources. **The example uses local Terraform state for a lab only**; configure a protected Azure Blob backend before team use.

## Foundation
```bash
az login
az account set --subscription YOUR_SUBSCRIPTION_ID
cd enterprise-secure-cloud-platform/terraform/foundation
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars with real subscription ID and unique prefix
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

**Verification**
- Inspect resource group, hub/app/data VNets, both peering directions and NSGs.
- Check Key Vault public network access is disabled and private endpoint connection is approved.
- Check `privatelink.vaultcore.azure.net` resolves to private IP **from a test VM in a linked VNet**; local workstation may not resolve private DNS.
- Inspect Log Analytics workspace and diagnostic setting.
- Confirm no UDR is associated to subnets until Azure Firewall exists.
- No workloads or hybrid gateways are deployed by this foundation; do not claim successful application traffic tests yet.

## Extension order
1. Choose application workload (App Service/AKS/VMSS), subnet design and managed identities.
2. Implement PostgreSQL Flexible Server and private DNS integration.
3. Add private ingress (App Gateway WAF or supported Front Door Premium private origin); test TLS and health probes.
4. Add Azure Firewall, routes and NAT strategy; test both directions.
5. Add Bastion and VM test host; configure AMA, DCR, alerts, Sentinel and Logic App playbooks.
6. Add S2S/P2S VPN or ExpressRoute **only with real network prerequisites**.
7. Add policy enforcement, SonarQube, staging OWASP ZAP, backups and DR exercises.

## Cleanup
```bash
terraform destroy
```
Key Vault purge protection prevents immediate permanent purge; soft-deleted vault names may remain reserved. Review Azure charges, retention, locks and external resources before cleanup.

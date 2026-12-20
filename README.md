## Featured Enterprise Project

### [Azure Enterprise Secure Cloud Platform](enterprise-secure-cloud-platform/README.md)

An Azure hub-and-spoke landing zone portfolio project with Terraform foundations, Key Vault private connectivity, Log Analytics, DevSecOps CI, architecture diagrams, network traffic flows, hybrid connectivity blueprints, operations runbooks and an implementation roadmap.

**Current stage:** Infrastructure foundation in source; advanced components documented as planned, not deployed.

[Explore architecture](enterprise-secure-cloud-platform/docs/ARCHITECTURE.md) · [Implementation status](enterprise-secure-cloud-platform/docs/PROJECT-STATUS.md) · [Interview walkthrough](enterprise-secure-cloud-platform/docs/INTERVIEW-WALKTHROUGH.md)

---

# Enterprise Azure Infrastructure Automation

Production-oriented **Azure Terraform + Azure DevOps** portfolio lab demonstrating reusable infrastructure modules, isolated Dev/QA/Prod state, validation and approval-gated deployments.

> **Portfolio lab:** This repository contains deployable sample code, not evidence of an active production deployment.

## Architecture

```text
Developer -> Pull Request -> Azure DevOps Validate & Plan
                                    |
                             Manual approval
                                    |
                              Terraform Apply
                                    |
                    Azure subscription (Dev/QA/Prod)
                         | Resource Group
                         | VNet + Subnet
                         | Network Security Group
                                    |
                   Azure Blob remote state (per environment)
```

## Highlights
- Single Terraform root module and environment-specific `.tfvars`
- Reusable network module with VNet, subnet and NSG association
- AzureRM backend with per-environment state keys
- Azure DevOps pipeline using Azure Resource Manager service connection and workload identity federation (OIDC)
- Separate plan artifact, manual approval and apply of the **saved** plan
- Least-privilege RBAC recommended; no credentials stored in source code

## Layout
```text
infra/
  versions.tf
  providers.tf
  variables.tf
  main.tf
  outputs.tf
  modules/network/main.tf
  modules/network/variables.tf
  modules/network/outputs.tf
environments/
  dev.tfvars
  qa.tfvars
  prod.tfvars
azure-pipelines.yml
.gitignore
```

## Prerequisites
- Azure subscription, Terraform >= 1.6, Azure DevOps project
- Existing Azure Storage Account and blob container for Terraform backend (bootstrap separately)
- Azure Resource Manager service connection configured with **workload identity federation**
- Pipeline identity with appropriately scoped Azure RBAC permissions for deployment and state blob access
- Azure DevOps environment named `production` with approval checks configured in Azure DevOps UI

## Local commands
```bash
cd infra
terraform init -backend-config="resource_group_name=YOUR_STATE_RG" -backend-config="storage_account_name=YOUR_STATE_STORAGE" -backend-config="container_name=tfstate" -backend-config="key=dev.tfstate"
terraform fmt -recursive
terraform validate
terraform plan -var-file="../environments/dev.tfvars" -out=tfplan
terraform apply tfplan
```

Azure authentication is required (for example `az login` locally). The storage account must exist before `terraform init`.

## Pipeline setup
1. Edit `azure-pipelines.yml`: set `azureServiceConnection`, `backendResourceGroup`, `backendStorageAccount`, `backendContainer`.
2. Grant the pipeline identity required permissions on the target resource group/subscription and **Storage Blob Data Contributor** on the state container.
3. Create the `production` Azure DevOps environment and add a manual approval check.
4. Run pipeline for `dev`, `qa`, or `prod`. Plan is reviewed before apply; Prod uses the environment approval.
5. Never commit `.tfstate`, plan artifacts, secrets, or local `.terraform` directories.

## Security and cost notes
This demo provisions a VNet, subnet and NSG; other Azure resources may incur costs. Confirm permissions and review `terraform plan` before applying. State locking is provided by the Azure Blob backend. Production deployments should add branch protection, separate service connections per environment, policy scanning, logging, and stricter approval gates.

## Interview walkthrough
**Question:** How do you deploy the same Terraform code to Dev, QA and Prod?

**Answer:** I maintain one Terraform root module and separate tfvars files for each environment. The pipeline selects the environment, initializes a unique Azure Blob state key, validates the configuration and creates a saved plan. After review and environment approval, it applies exactly that saved plan. We use OIDC instead of long-lived client secrets.

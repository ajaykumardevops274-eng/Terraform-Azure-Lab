locals {
  prefix = "portfolio-${var.environment}"
  tags = {
    environment = var.environment
    project     = "enterprise-azure-terraform"
    managed_by  = "terraform"
  }
}

resource "azurerm_resource_group" "main" {
  name     = "rg-${local.prefix}"
  location = var.location
  tags     = local.tags
}

module "network" {
  source              = "./modules/network"
  prefix              = local.prefix
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  address_space       = var.address_space
  subnet_prefixes     = var.subnet_prefixes
  tags                = local.tags
}

data "azurerm_client_config" "current" {}

locals {
  tags = { project = "enterprise-secure-cloud-platform", environment = "lab", managed_by = "terraform" }
}
resource "azurerm_resource_group" "main" {
  name = "rg-${var.prefix}"
  location = var.location
  tags = local.tags
}
resource "azurerm_virtual_network" "hub" {
  name = "vnet-${var.prefix}-hub"
  location = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  address_space = ["10.0.0.0/16"]
  tags = local.tags
}
resource "azurerm_subnet" "hub_shared" {
  name = "snet-shared"
  resource_group_name = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes = ["10.0.10.0/24"]
}
resource "azurerm_virtual_network" "app" {
  name = "vnet-${var.prefix}-app"
  location = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  address_space = ["10.10.0.0/16"]
  tags = local.tags
}
resource "azurerm_subnet" "app" {
  name = "snet-app"
  resource_group_name = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.app.name
  address_prefixes = ["10.10.1.0/24"]
}
resource "azurerm_virtual_network" "data" {
  name = "vnet-${var.prefix}-data"
  location = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  address_space = ["10.20.0.0/16"]
  tags = local.tags
}
resource "azurerm_subnet" "data" {
  name = "snet-data"
  resource_group_name = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.data.name
  address_prefixes = ["10.20.1.0/24"]
}
resource "azurerm_virtual_network_peering" "hub_app" {
  name = "hub-to-app"
  resource_group_name = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.hub.name
  remote_virtual_network_id = azurerm_virtual_network.app.id
  allow_virtual_network_access = true
}
resource "azurerm_virtual_network_peering" "app_hub" {
  name = "app-to-hub"
  resource_group_name = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.app.name
  remote_virtual_network_id = azurerm_virtual_network.hub.id
  allow_virtual_network_access = true
}
resource "azurerm_virtual_network_peering" "hub_data" {
  name = "hub-to-data"
  resource_group_name = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.hub.name
  remote_virtual_network_id = azurerm_virtual_network.data.id
  allow_virtual_network_access = true
}
resource "azurerm_virtual_network_peering" "data_hub" {
  name = "data-to-hub"
  resource_group_name = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.data.name
  remote_virtual_network_id = azurerm_virtual_network.hub.id
  allow_virtual_network_access = true
}
resource "azurerm_network_security_group" "app" {
  name = "nsg-${var.prefix}-app"
  location = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags = local.tags
  security_rule {
    name = "AllowHttpsFromHub"
    priority = 100
    direction = "Inbound"
    access = "Allow"
    protocol = "Tcp"
    source_port_range = "*"
    destination_port_range = "443"
    source_address_prefix = "10.0.0.0/16"
    destination_address_prefix = "*"
  }
}
resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id = azurerm_subnet.app.id
  network_security_group_id = azurerm_network_security_group.app.id
}
resource "azurerm_network_security_group" "data" {
  name = "nsg-${var.prefix}-data"
  location = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags = local.tags
  security_rule {
    name = "AllowPostgresFromApp"
    priority = 100
    direction = "Inbound"
    access = "Allow"
    protocol = "Tcp"
    source_port_range = "*"
    destination_port_range = "5432"
    source_address_prefix = "10.10.1.0/24"
    destination_address_prefix = "*"
  }
}
resource "azurerm_subnet_network_security_group_association" "data" {
  subnet_id = azurerm_subnet.data.id
  network_security_group_id = azurerm_network_security_group.data.id
}
resource "azurerm_route_table" "future_firewall" {
  name = "rt-${var.prefix}-firewall-future"
  location = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags = local.tags
  # Intentionally no 0.0.0.0/0 route or subnet association:
  # add only after Azure Firewall and its private IP exist.
}
resource "azurerm_log_analytics_workspace" "main" {
  name = "law-${var.prefix}"
  location = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku = "PerGB2018"
  retention_in_days = 30
  tags = local.tags
}
resource "azurerm_monitor_diagnostic_setting" "hub" {
  name = "diag-hub-to-law"
  target_resource_id = azurerm_virtual_network.hub.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
  enabled_log {
    category = "VMProtectionAlerts"
  }
}
resource "azurerm_key_vault" "main" {
  name = "kv-${var.prefix}"
  location = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tenant_id = data.azurerm_client_config.current.tenant_id
  sku_name = "standard"
  enable_rbac_authorization = true
  public_network_access_enabled = false
  purge_protection_enabled = true
  soft_delete_retention_days = 7
  tags = local.tags
}
resource "azurerm_role_assignment" "secrets_officer" {
  count = var.admin_object_id == null ? 0 : 1
  scope = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id = var.admin_object_id
}
resource "azurerm_private_dns_zone" "vault" {
  name = "privatelink.vaultcore.azure.net"
  resource_group_name = azurerm_resource_group.main.name
  tags = local.tags
}
resource "azurerm_private_dns_zone_virtual_network_link" "hub" {
  name = "hub-link"
  resource_group_name = azurerm_resource_group.main.name
  private_dns_zone_name = azurerm_private_dns_zone.vault.name
  virtual_network_id = azurerm_virtual_network.hub.id
}
resource "azurerm_private_dns_zone_virtual_network_link" "app" {
  name = "app-link"
  resource_group_name = azurerm_resource_group.main.name
  private_dns_zone_name = azurerm_private_dns_zone.vault.name
  virtual_network_id = azurerm_virtual_network.app.id
}
resource "azurerm_private_dns_zone_virtual_network_link" "data" {
  name = "data-link"
  resource_group_name = azurerm_resource_group.main.name
  private_dns_zone_name = azurerm_private_dns_zone.vault.name
  virtual_network_id = azurerm_virtual_network.data.id
}
resource "azurerm_private_endpoint" "vault" {
  name = "pe-${var.prefix}-vault"
  location = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  subnet_id = azurerm_subnet.hub_shared.id
  tags = local.tags
  private_service_connection {
    name = "psc-vault"
    private_connection_resource_id = azurerm_key_vault.main.id
    subresource_names = ["vault"]
    is_manual_connection = false
  }
  private_dns_zone_group {
    name = "default"
    private_dns_zone_ids = [azurerm_private_dns_zone.vault.id]
  }
}

output "resource_group" { value = azurerm_resource_group.main.name }
output "hub_vnet_id" { value = azurerm_virtual_network.hub.id }
output "app_vnet_id" { value = azurerm_virtual_network.app.id }
output "data_vnet_id" { value = azurerm_virtual_network.data.id }
output "log_analytics_workspace_id" { value = azurerm_log_analytics_workspace.main.id }
output "key_vault_uri" { value = azurerm_key_vault.main.vault_uri }
output "key_vault_private_endpoint_ip" { value = azurerm_private_endpoint.vault.private_service_connection[0].private_ip_address }

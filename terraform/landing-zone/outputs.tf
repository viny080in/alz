output "resource_group_name" {
  description = "Temporary resource group for the landing-zone demo."
  value       = azurerm_resource_group.landing_zone.name
}

output "virtual_network_id" {
  description = "ID of the temporary landing-zone VNet."
  value       = azurerm_virtual_network.landing_zone.id
}

output "vm_private_ip_address" {
  description = "Private IP address assigned to the Ubuntu VM."
  value       = azurerm_network_interface.vm.private_ip_address
}

output "container_app_environment_id" {
  description = "ID of the internal ACA environment; no container app workload is deployed."
  value       = azurerm_container_app_environment.landing_zone.id
}

output "key_vault_id" {
  value = azurerm_key_vault.landing_zone.id
}

output "web_app_url" {
  value = "https://${azurerm_windows_web_app.landing_zone.default_hostname}"
}

output "function_app_url" {
  value = "https://${azurerm_linux_function_app.landing_zone.default_hostname}"
}

output "container_app_fqdn" {
  value = azurerm_container_app.landing_zone.latest_revision_fqdn
}

output "container_registry_login_server" {
  value = azurerm_container_registry.landing_zone.login_server
}

output "storage_account_name" {
  value = azurerm_storage_account.landing_zone.name
}

output "network_watcher_id" {
  value = azurerm_network_watcher.landing_zone.id
}
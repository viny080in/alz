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

output "private_dns_zone_link_id" {
  description = "Temporary VNet link to the retained private DNS zone."
  value       = azurerm_private_dns_zone_virtual_network_link.landing_zone.id
}

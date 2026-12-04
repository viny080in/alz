output "resource_group_name" {
  description = "Resource group containing the retained private DNS zone."
  value       = azurerm_resource_group.dns.name
}

output "private_dns_zone_name" {
  description = "Private DNS namespace for the demo."
  value       = azurerm_private_dns_zone.demo.name
}

output "private_dns_zone_id" {
  description = "Resource ID of the private DNS zone for use by the temporary landing zone."
  value       = azurerm_private_dns_zone.demo.id
}

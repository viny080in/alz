resource "azurerm_resource_group" "dns" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_private_dns_zone" "demo" {
  name                = var.private_dns_zone_name
  resource_group_name = azurerm_resource_group.dns.name
  tags                = var.tags
}

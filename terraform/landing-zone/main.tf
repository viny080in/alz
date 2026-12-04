data "azurerm_private_dns_zone" "demo" {
  name                = var.private_dns_zone_name
  resource_group_name = var.dns_resource_group_name
}

resource "azurerm_resource_group" "landing_zone" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "landing_zone" {
  name                = "vnet-demo-landing-zone"
  address_space       = [var.vnet_address_space]
  location            = azurerm_resource_group.landing_zone.location
  resource_group_name = azurerm_resource_group.landing_zone.name
  tags                = var.tags
}

resource "azurerm_subnet" "aca" {
  name                 = "snet-container-apps"
  resource_group_name  = azurerm_resource_group.landing_zone.name
  virtual_network_name = azurerm_virtual_network.landing_zone.name
  address_prefixes     = [var.aca_subnet_prefix]

  delegation {
    name = "container-apps"

    service_delegation {
      name = "Microsoft.App/environments"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
      ]
    }
  }
}

resource "azurerm_subnet" "vm" {
  name                 = "snet-vm"
  resource_group_name  = azurerm_resource_group.landing_zone.name
  virtual_network_name = azurerm_virtual_network.landing_zone.name
  address_prefixes     = [var.vm_subnet_prefix]
}

resource "azurerm_network_security_group" "aca" {
  name                = "nsg-demo-container-apps"
  location            = azurerm_resource_group.landing_zone.location
  resource_group_name = azurerm_resource_group.landing_zone.name
  tags                = var.tags
}

resource "azurerm_network_security_group" "vm" {
  name                = "nsg-demo-vm"
  location            = azurerm_resource_group.landing_zone.location
  resource_group_name = azurerm_resource_group.landing_zone.name
  tags                = var.tags
}

resource "azurerm_network_security_rule" "deny_ssh_from_vnet" {
  name                        = "DenySSHFromVNet"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Deny"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.landing_zone.name
  network_security_group_name = azurerm_network_security_group.vm.name
}

resource "azurerm_subnet_network_security_group_association" "aca" {
  subnet_id                 = azurerm_subnet.aca.id
  network_security_group_id = azurerm_network_security_group.aca.id
}

resource "azurerm_subnet_network_security_group_association" "vm" {
  subnet_id                 = azurerm_subnet.vm.id
  network_security_group_id = azurerm_network_security_group.vm.id
}

resource "azurerm_private_dns_zone_virtual_network_link" "landing_zone" {
  name                  = "link-demo-landing-zone"
  resource_group_name   = var.dns_resource_group_name
  private_dns_zone_name = data.azurerm_private_dns_zone.demo.name
  virtual_network_id    = azurerm_virtual_network.landing_zone.id
  registration_enabled  = false
  tags                  = var.tags
}

resource "azurerm_network_interface" "vm" {
  name                = "nic-demo-ubuntu"
  location            = azurerm_resource_group.landing_zone.location
  resource_group_name = azurerm_resource_group.landing_zone.name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.vm.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "vm" {
  name                            = "vm-demo-ubuntu"
  computer_name                   = "demo-ubuntu"
  resource_group_name             = azurerm_resource_group.landing_zone.name
  location                        = azurerm_resource_group.landing_zone.location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.vm.id]
  tags                            = var.tags

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}

resource "azurerm_log_analytics_workspace" "landing_zone" {
  name                = "log-demo-landing-zone"
  location            = azurerm_resource_group.landing_zone.location
  resource_group_name = azurerm_resource_group.landing_zone.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

resource "azurerm_container_app_environment" "landing_zone" {
  name                           = "cae-demo-landing-zone"
  location                       = azurerm_resource_group.landing_zone.location
  resource_group_name            = azurerm_resource_group.landing_zone.name
  infrastructure_subnet_id       = azurerm_subnet.aca.id
  internal_load_balancer_enabled = true
  public_network_access          = "Disabled"
  logs_destination               = "log-analytics"
  log_analytics_workspace_id     = azurerm_log_analytics_workspace.landing_zone.id
  tags                           = var.tags

  workload_profile {
    name                  = "Consumption"
    workload_profile_type = "Consumption"
  }
}

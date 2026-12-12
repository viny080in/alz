data "azurerm_client_config" "current" {}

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

resource "azurerm_network_security_group" "landing_zone" {
  name                = "nsg-demo-landing-zone"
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
  network_security_group_name = azurerm_network_security_group.landing_zone.name
}

resource "azurerm_subnet_network_security_group_association" "aca" {
  subnet_id                 = azurerm_subnet.aca.id
  network_security_group_id = azurerm_network_security_group.landing_zone.id
}

resource "azurerm_subnet_network_security_group_association" "vm" {
  subnet_id                 = azurerm_subnet.vm.id
  network_security_group_id = azurerm_network_security_group.landing_zone.id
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
    disk_size_gb         = 30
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

resource "azurerm_network_watcher" "landing_zone" {
  name                = "nw-demo-landing-zone"
  location            = azurerm_resource_group.landing_zone.location
  resource_group_name = azurerm_resource_group.landing_zone.name
  tags                = var.tags
}
resource "azurerm_key_vault" "landing_zone" {
  name                = "kv-demo-alz-practice-01"
  location            = azurerm_resource_group.landing_zone.location
  resource_group_name = azurerm_resource_group.landing_zone.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"

  soft_delete_retention_days = 7
  purge_protection_enabled   = false

  tags = var.tags
}

resource "azurerm_service_plan" "landing_zone" {
  name                = "asp-demo-landing-zone"
  resource_group_name = azurerm_resource_group.landing_zone.name
  location            = azurerm_resource_group.landing_zone.location
  os_type             = "Windows"
  sku_name            = "F1"

  tags = var.tags
}

resource "azurerm_windows_web_app" "landing_zone" {
  name                = "web-demo-alz-practice-01"
  resource_group_name = azurerm_resource_group.landing_zone.name
  location            = azurerm_resource_group.landing_zone.location
  service_plan_id     = azurerm_service_plan.landing_zone.id

  site_config {}
  https_only = true

  tags = var.tags
}

resource "azurerm_storage_account" "landing_zone" {
  name                     = "stlz${substr(replace(var.subscription_id, "-", ""), 0, 20)}"
  resource_group_name      = azurerm_resource_group.landing_zone.name
  location                 = azurerm_resource_group.landing_zone.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  tags = var.tags
}

resource "azurerm_storage_container" "landing_zone" {
  name                  = "demo-container"
  storage_account_id    = azurerm_storage_account.landing_zone.id
  container_access_type = "private"
}

resource "azurerm_container_registry" "landing_zone" {
  name                = "acralz${substr(replace(var.subscription_id, "-", ""), 0, 15)}"
  resource_group_name = azurerm_resource_group.landing_zone.name
  location            = azurerm_resource_group.landing_zone.location
  sku                 = "Basic"
  admin_enabled       = true

  tags = var.tags
}

resource "azurerm_service_plan" "function" {
  name                = "asp-demo-function"
  resource_group_name = azurerm_resource_group.landing_zone.name
  location            = azurerm_resource_group.landing_zone.location
  os_type             = "Linux"
  sku_name            = "Y1"

  tags = var.tags
}

resource "azurerm_linux_function_app" "landing_zone" {
  name                = "funcalz${substr(replace(var.subscription_id, "-", ""), 0, 15)}"
  resource_group_name = azurerm_resource_group.landing_zone.name
  location            = azurerm_resource_group.landing_zone.location

  service_plan_id            = azurerm_service_plan.function.id
  storage_account_name       = azurerm_storage_account.landing_zone.name
  storage_account_access_key = azurerm_storage_account.landing_zone.primary_access_key

  site_config {
    application_stack {
      python_version = "3.11"
    }
  }

  app_settings = {
    FUNCTIONS_WORKER_RUNTIME    = "python"
    FUNCTIONS_EXTENSION_VERSION = "~4"
  }

  tags = var.tags
}

resource "azurerm_container_app" "landing_zone" {
  name                         = "ca-demo-landing-zone"
  resource_group_name          = azurerm_resource_group.landing_zone.name
  container_app_environment_id = azurerm_container_app_environment.landing_zone.id
  revision_mode                = "Single"

  template {
    min_replicas = 1
    max_replicas = 1

    container {
      name   = "demo-container"
      image  = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"
      cpu    = 0.25
      memory = "0.5Gi"
    }
  }

  ingress {
    external_enabled = true
    target_port      = 80
    transport        = "auto"

    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }

  tags = var.tags
}
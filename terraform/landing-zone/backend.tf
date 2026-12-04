terraform {
  backend "azurerm" {
    resource_group_name  = "rg-demo-tfstate"
    storage_account_name = "alzstate1d5hrlzr"
    container_name       = "tfstate"
    key                  = "landing-zone.tfstate"
    use_azuread_auth     = true
    use_cli              = true
  }
}

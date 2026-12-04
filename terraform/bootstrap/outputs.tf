output "state_resource_group_name" {
  description = "Persistent resource group containing the Terraform state storage."
  value       = azurerm_resource_group.state.name
}

output "state_storage_account_name" {
  description = "Globally unique storage account name; use it in the AzureRM backend configuration."
  value       = azurerm_storage_account.state.name
}

output "state_container_name" {
  description = "Private blob container used for Terraform state."
  value       = azurerm_storage_container.state.name
}

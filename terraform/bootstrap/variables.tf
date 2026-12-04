variable "subscription_id" {
  description = "Azure subscription that will contain the Terraform state storage."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F-]{36}$", var.subscription_id))
    error_message = "subscription_id must be a subscription GUID."
  }
}

variable "location" {
  description = "Azure region for the Terraform state resource group and storage account."
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Name of the persistent resource group that holds Terraform state."
  type        = string
  default     = "rg-demo-tfstate"
}

variable "storage_account_prefix" {
  description = "Lowercase alphanumeric prefix for the globally unique state storage account name."
  type        = string
  default     = "alzstate"

  validation {
    condition     = can(regex("^[a-z0-9]{3,16}$", var.storage_account_prefix))
    error_message = "storage_account_prefix must contain 3 to 16 lowercase letters or digits."
  }
}

variable "container_name" {
  description = "Private blob container used for Terraform state."
  type        = string
  default     = "tfstate"
}

variable "tags" {
  description = "Tags applied to bootstrap resources."
  type        = map(string)
  default = {
    environment = "demo"
    managed-by  = "terraform"
  }
}

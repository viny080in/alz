variable "subscription_id" {
  description = "Azure subscription for temporary landing-zone resources."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F-]{36}$", var.subscription_id))
    error_message = "subscription_id must be a subscription GUID."
  }
}

variable "location" {
  description = "Azure region for temporary landing-zone resources."
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Resource group created and destroyed with the demo landing zone."
  type        = string
  default     = "rg-demo-landing-zone"
}

variable "vnet_address_space" {
  description = "Address space for the temporary landing-zone VNet."
  type        = string
  default     = "10.20.0.0/24"
}

variable "aca_subnet_prefix" {
  description = "Dedicated subnet for the internal Azure Container Apps workload-profiles environment."
  type        = string
  default     = "10.20.0.0/27"
}

variable "vm_subnet_prefix" {
  description = "Subnet for the private Ubuntu VM."
  type        = string
  default     = "10.20.0.32/27"
}

variable "dns_resource_group_name" {
  description = "Resource group containing the retained private DNS zone."
  type        = string
  default     = "rg-demo-private-dns"
}

variable "private_dns_zone_name" {
  description = "Retained private DNS zone linked to the temporary VNet."
  type        = string
  default     = "demo.internal"
}

variable "admin_username" {
  description = "Linux administrator username for the Ubuntu VM."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "OpenSSH public key installed on the VM. Password authentication is disabled."
  type        = string
}

variable "vm_size" {
  description = "Azure VM size for the demo Ubuntu host."
  type        = string
  default     = "Standard_B1s"
}

variable "tags" {
  description = "Tags applied to temporary landing-zone resources."
  type        = map(string)
  default = {
    environment = "demo"
    managed-by  = "terraform"
    lifecycle   = "temporary"
  }
}

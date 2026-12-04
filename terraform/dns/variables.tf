variable "subscription_id" {
  description = "Azure subscription that will contain the persistent DNS resources."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F-]{36}$", var.subscription_id))
    error_message = "subscription_id must be a subscription GUID."
  }
}

variable "location" {
  description = "Azure region for the persistent DNS resource group."
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Resource group retained for the demo DNS infrastructure."
  type        = string
  default     = "rg-demo-private-dns"
}

variable "private_dns_zone_name" {
  description = "Private DNS namespace for the demo."
  type        = string
  default     = "demo.internal"
}

variable "tags" {
  description = "Tags applied to persistent DNS resources."
  type        = map(string)
  default = {
    environment = "demo"
    managed-by  = "terraform"
    lifecycle   = "retain"
  }
}

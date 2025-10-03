variable "location" {
  description = "Azure region for resource deployment"
  type        = string
  default     = "westeurope"
}

variable "resource_group_name" {
  description = "Name of the Resource Group"
  type        = string
}

variable "vnet_name" {
  description = "Name of the Virtual Network (VNet)"
  type        = string
  default     = "vnet-main"
}

variable "address_space" {
  description = "Address space (CIDR blocks) for the VNet"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnets" {
  description = "List of subnets to create within the VNet"
  type = list(object({
    name             = string
    address_prefixes = list(string)
    service_endpoints = optional(list(string))
  }))
  default = [
    {
      name             = "subnet-1"
      address_prefixes = ["10.0.1.0/24"]
    }
  ]
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}

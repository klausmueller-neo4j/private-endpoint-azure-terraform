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

# Private Endpoint Variables
variable "private_endpoint_name" {
  description = "Name of the private endpoint"
  type        = string
  default     = "pep-neo4j-aura"
}

variable "private_endpoint_nic_name" {
  description = "Name of the network interface for the private endpoint"
  type        = string
  default     = "nic-pep-neo4j-aura"
}

variable "aura_private_link_service_alias" {
  description = "Private link service alias of the Neo4j Aura instance"
  type        = string
}


variable "private_endpoint_subnet_name" {
  description = "Name of the subnet to use for the private endpoint"
  type        = string
  default     = "snet-private-link-aura-1"
}

# Private DNS Variables
variable "private_dns_zone_name" {
  description = "Name of the Private DNS zone for Neo4j Aura"
  type        = string
}

variable "dns_record_name" {
  description = "Name of the DNS A record"
  type        = string
  default     = "*"
}

variable "dns_vnet_link_name" {
  description = "Name of the Private DNS zone to virtual network link"
  type        = string
  default     = "dns-link-neo4j-aura"
}

# Controls whether to create the test VM resources
variable "create_test_vm" {
  description = "If true, creates a small Ubuntu VM for connectivity testing"
  type        = bool
  default     = false
}

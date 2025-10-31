output "resource_group_name" {
  description = "Name of the created Resource Group"
  value       = azurerm_resource_group.this.name
}

output "vnet_id" {
  description = "ID of the created Virtual Network"
  value       = azurerm_virtual_network.this.id
}

output "subnet_ids" {
  description = "Map of subnet names to their IDs"
  value       = { for name, s in azurerm_subnet.this : name => s.id }
}

# Private Endpoint Outputs
output "private_endpoint_id" {
  description = "ID of the private endpoint for Neo4j Aura"
  value       = azurerm_private_endpoint.aura.id
}

output "private_endpoint_name" {
  description = "Name of the private endpoint"
  value       = azurerm_private_endpoint.aura.name
}

output "private_endpoint_private_ip" {
  description = "Private IP address of the private endpoint (used to connect to Neo4j Aura)"
  value       = azurerm_private_endpoint.aura.private_service_connection[0].private_ip_address
  depends_on  = [azurerm_private_endpoint.aura]
}

output "private_endpoint_network_interface_id" {
  description = "Network interface ID created for the private endpoint"
  value       = azurerm_private_endpoint.aura.network_interface[0].id
}

output "aura_connection_resource_alias" {
  description = "Private link service alias of the connected Neo4j Aura service"
  value       = var.aura_private_link_service_alias
}

# Private DNS Outputs
output "private_dns_zone_id" {
  description = "ID of the Private DNS zone for Neo4j Aura"
  value       = azurerm_private_dns_zone.aura.id
}

output "private_dns_zone_name" {
  description = "Name of the Private DNS zone"
  value       = azurerm_private_dns_zone.aura.name
}

output "private_dns_a_record_id" {
  description = "ID of the DNS A record for the private endpoint"
  value       = azurerm_private_dns_a_record.aura.id
}

output "private_dns_vnet_link_id" {
  description = "ID of the DNS zone to virtual network link"
  value       = azurerm_private_dns_zone_virtual_network_link.aura.id
}

output "neo4j_aura_dns_name" {
  description = "Full DNS name for connecting to Neo4j Aura (e.g., *.production-orch-0611.neo4j.io)"
  value       = "${var.dns_record_name}.${var.private_dns_zone_name}"
}

output "test_vm_public_ip" {
  description = "Public IP of the test VM"
  value       = var.create_test_vm ? azurerm_public_ip.test_vm[0].ip_address : null
}

output "test_vm_private_ip" {
  description = "Private IP of the test VM"
  value       = var.create_test_vm ? azurerm_network_interface.test_vm[0].ip_configuration[0].private_ip_address : null
}
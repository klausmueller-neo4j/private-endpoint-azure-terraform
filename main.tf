resource "azurerm_resource_group" "this" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "this" {
  name                = var.vnet_name
  address_space       = var.address_space
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = var.tags
}

resource "azurerm_subnet" "this" {
  for_each             = { for s in var.subnets : s.name => s }
  name                 = each.value.name
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = each.value.address_prefixes
  service_endpoints    = try(each.value.service_endpoints, [])
}

# Private Endpoint for Neo4j Aura Integration
resource "azurerm_private_endpoint" "aura" {
  name                = var.private_endpoint_name
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  subnet_id           = azurerm_subnet.this[var.private_endpoint_subnet_name].id

  private_service_connection {
    name                           = "${var.private_endpoint_name}-connection"
    is_manual_connection           = true
    private_connection_resource_alias = var.aura_private_link_service_alias
    request_message                = "Private endpoint for Neo4j Aura"
  }

  tags = var.tags
}

# Private DNS Zone for Neo4j Aura
resource "azurerm_private_dns_zone" "aura" {
  name                = var.private_dns_zone_name
  resource_group_name = azurerm_resource_group.this.name
  tags                = var.tags
}

# Private DNS A Record for Neo4j Aura
resource "azurerm_private_dns_a_record" "aura" {
  name                = var.dns_record_name
  zone_name           = azurerm_private_dns_zone.aura.name
  resource_group_name = azurerm_resource_group.this.name
  ttl                 = 300
  records             = [azurerm_private_endpoint.aura.private_service_connection[0].private_ip_address]

  depends_on = [azurerm_private_endpoint.aura]
}

# Private DNS Zone Virtual Network Link
resource "azurerm_private_dns_zone_virtual_network_link" "aura" {
  name                  = var.dns_vnet_link_name
  resource_group_name   = azurerm_resource_group.this.name
  private_dns_zone_name = azurerm_private_dns_zone.aura.name
  virtual_network_id    = azurerm_virtual_network.this.id
  registration_enabled  = false

  tags = var.tags

  depends_on = [azurerm_private_dns_zone.aura]
}

# Simple test VM (Ubuntu) in the same subnet as the Private Endpoint
resource "azurerm_public_ip" "test_vm" {
  count               = var.create_test_vm ? 1 : 0
  name                = "ip-aura-test"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  allocation_method   = "Static"
  sku                 = "Basic"
  tags                = var.tags
}

resource "azurerm_network_interface" "test_vm" {
  count               = var.create_test_vm ? 1 : 0
  name                = "vm-aura-test-nic"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.this[var.private_endpoint_subnet_name].id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = var.create_test_vm ? azurerm_public_ip.test_vm[0].id : null
  }
}

resource "azurerm_linux_virtual_machine" "test_vm" {
  count                           = var.create_test_vm ? 1 : 0
  name                            = "vm-aura-test"
  location                        = azurerm_resource_group.this.location
  resource_group_name             = azurerm_resource_group.this.name
  size                            = "Standard_B1s"
  admin_username                  = "azureuser"
  network_interface_ids           = [azurerm_network_interface.test_vm[0].id]
  disable_password_authentication = true

  admin_ssh_key {
    username   = "azureuser"
    public_key = file("ssh-key/ssh-private-link-lab-unbunto.pem.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  tags = var.tags
}

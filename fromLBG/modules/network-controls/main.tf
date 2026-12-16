resource "azurerm_network_security_group" "labNSG" {
  name                = var.nsg_name
  location            = var.location
  resource_group_name = var.rg_name
  tags                = var.tags

  dynamic "security_rule" {
    for_each = var.security_rules
    content {
      name                       = security_rule.value.name
      priority                   = security_rule.value.priority
      direction                  = security_rule.value.direction
      access                     = security_rule.value.access
      protocol                   = security_rule.value.protocol
      source_port_range          = security_rule.value.source_port_range
      destination_port_range     = security_rule.value.destination_port_range
      destination_port_ranges    = security_rule.value.destination_port_ranges
      source_address_prefix      = security_rule.value.source_address_prefix
      destination_address_prefix = security_rule.value.destination_address_prefix
    }
  }
}

resource "azurerm_subnet_network_security_group_association" "labSubnetNSGAssoc" {
  subnet_id                 = var.subnet_id
  network_security_group_id = azurerm_network_security_group.labNSG.id
}

resource "azurerm_route_table" "labRouteTable" {
  name                = var.route_table_name
  location            = var.location
  resource_group_name = var.rg_name
  tags                = var.tags

  route {
    name           = "AVD"
    address_prefix = "WindowsVirtualDesktop" # Service tag for AVD
    next_hop_type  = "Internet"
  }
}

resource "azurerm_subnet_route_table_association" "labSubnetRouteTableAssoc" {
  subnet_id      = var.subnet_id
  route_table_id = azurerm_route_table.labRouteTable.id
}

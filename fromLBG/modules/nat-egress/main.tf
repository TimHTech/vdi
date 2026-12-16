resource "azurerm_nat_gateway" "natgw" {
  name                    = var.name_ngw
  location                = var.location
  resource_group_name     = var.rg_name
  sku_name                = var.nat_sku
  idle_timeout_in_minutes = 4
  tags                    = var.tags
}

resource "azurerm_public_ip_prefix" "natgw_ip" {
  name                = var.nat_gw_pip_name
  location            = var.location
  resource_group_name = var.rg_name
  sku                 = var.nat_pub_prefix_ip_sku
  tags                = var.tags
  prefix_length       = 31
}

resource "azurerm_nat_gateway_public_ip_prefix_association" "natgw_ip_assoc" {
  nat_gateway_id      = azurerm_nat_gateway.natgw.id
  public_ip_prefix_id = azurerm_public_ip_prefix.natgw_ip.id
}

resource "azurerm_subnet_nat_gateway_association" "subnet_natgw_assoc" {
  subnet_id      = var.subnet_id
  nat_gateway_id = azurerm_nat_gateway.natgw.id
}

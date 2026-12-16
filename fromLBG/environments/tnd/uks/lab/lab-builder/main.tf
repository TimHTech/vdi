data "azurerm_client_config" "current" {
  lifecycle {
    postcondition {
      condition     = lower(trimspace(self.subscription_id)) == lower(trimspace(var.ARM_SUBSCRIPTION_ID))
      error_message = "The authenticated Azure subscription does not match var.ARM_SUBSCRIPTION_ID."
    }
  }
}

module "resource_group" {
  source   = "../../../../../modules/resource-group"
  for_each = local.resource_groups
  rg_name  = each.value
  location = local.region.config.location
  tags     = local.tags
}

resource "azurerm_virtual_network" "labvnet" {
  name                = "vNet-${var.lab_id}"
  resource_group_name = module.resource_group["rg_name_net"].rg_name
  location            = local.region.config.location
  address_space       = [local.lab.config.network.address_space]
  tags                = local.tags
}

resource "azurerm_subnet" "labsubnet" {
  name                 = "subnet-${var.lab_id}"
  resource_group_name  = module.resource_group["rg_name_net"].rg_name
  virtual_network_name = azurerm_virtual_network.labvnet.name
  address_prefixes     = [local.lab.config.network.address_space]
}

module "nat_egress" {
  source                = "../../../../../modules/nat-egress"
  name_ngw              = local.lab.config.network.nat_gw_name
  rg_name               = module.resource_group["rg_name_net"].rg_name
  location              = local.region.config.location
  nat_sku               = local.lab.config.network.nat_sku
  nat_pub_prefix_ip_sku = local.lab.config.network.nat_public_ip_sku
  subnet_id             = azurerm_subnet.labsubnet.id
  nat_gw_pip_name       = local.lab.config.network.nat_gw_pip_name
  tags                  = local.tags
}

module "network_controls" {
  source           = "../../../../../modules/network-controls"
  for_each         = local.lab.config.network_security_group
  nsg_name         = local.lab.config.network_security_group.nsg_name
  location         = local.region.config.location
  rg_name          = module.resource_group["rg_name_net"].rg_name
  tags             = local.tags
  security_rules   = local.nsg.security_rules
  route_table_name = local.lab.config.network.route_table_name
  subnet_id        = azurerm_subnet.labsubnet.id
}

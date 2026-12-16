locals {
  environment = yamldecode(
    file("${path.module}/../../../../../config/tnd_environment_conf.yaml")
  )

  region = yamldecode(
    file("${path.module}/../../../../../config/tnd_uks_region_conf.yaml")
  )

  # Extract the lab ID and desktop type from the lab folder name
  #lab_id       = regex("^[^-]+-(?P<lab_id>[0-9]+)$", basename(abspath(path.root)))["lab_id"]
  #desktop_type = regex("^(?P<desktop_type>[^-]+)-[0-9]+$", basename(abspath(path.root)))["desktop_type"]

  lab = yamldecode(
    templatefile("${path.module}/lab_conf.yaml", {
      lab_id           = var.lab_id
      desktop_type     = var.desktop_type
      location_short   = local.region.config.location_short
      env              = local.environment.config.env
      management_group = local.environment.config.management_group_lab  
      address-space    = var.address-space
    })
  )

  nsg = yamldecode(
    templatefile("${path.module}/../../../../../config/tnd_nsg_conf.yaml", {
      lab_id           = var.lab_id
      source           = local.lab.config.network.address_space
      destination      = local.lab.config.network.address_space
    })
  )
  combined_nsg = merge(local.nsg, {
  security_rules = merge(
    local.nsg.security_rules,
    var.nsg.security_rules
  )
})

  resource_groups = local.lab.config.resource_groups

  tags = merge(
    local.environment.tags,
    local.region.tags,
    local.lab.tags
  )

}


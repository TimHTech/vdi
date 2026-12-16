locals {
  environment = yamldecode(
    file("${path.root}/../../../../../config/tnd_environment_conf.yaml")
  )

  region = yamldecode(
    file("${path.root}/../../../../../config/tnd_itn_region_conf.yaml")
  )

  # Extract the lab ID and desktop type from the lab folder name
  lab_id       = regex("^[^-]+-(?P<lab_id>[0-9]+)$", basename(abspath(path.root)))["lab_id"]
  desktop_type = regex("^(?P<desktop_type>[^-]+)-[0-9]+$", basename(abspath(path.root)))["desktop_type"]

  lab = yamldecode(
    templatefile("${path.root}/lab_conf.yaml", {
      lab_id           = local.lab_id
      desktop_type     = local.desktop_type
      location_short   = local.region.config.location_short
      env              = local.environment.config.env
      management_group = local.environment.config.management_group_lab
    })
  )

  resource_groups = local.lab.config.resource_groups

  tags = merge(
    local.environment.tags,
    local.region.tags,
    local.lab.tags
  )
}

locals {


  # Extract the lab ID and desktop type from the lab folder name
  lab_id       = regex("^[^-]+-(?P<lab_id>[0-9]+)$", basename(abspath(path.root)))["lab_id"]
  desktop_type = regex("^(?P<desktop_type>[^-]+)-[0-9]+$", basename(abspath(path.root)))["desktop_type"]


  nsg = yamldecode(
    templatefile("${path.root}/above_and_beyond_nsg.yaml", {
      lab_id           = local.lab_id
    })
  )

  }
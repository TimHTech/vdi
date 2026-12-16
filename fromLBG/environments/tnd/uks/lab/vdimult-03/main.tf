
module "Build_me_a_lab" {
  source   = "./../lab-builder"
  lab_id  = local.lab_id
  desktop_type = local.desktop_type
  address-space = var.address-space
  nsg = local.nsg
}
output "nsg" {

  value = {
    nsg = local.nsg
  }
}
output "lab" {

  value = {
    nsg = local.lab
  }
}
output "environment" {

  value = {
    nsg = local.environment
  }
}
output "region" {

  value = {
    nsg = local.region
  }
}
 
 output "combined_nsg" {

  value = {
    nsg = local.combined_nsg
  }
}
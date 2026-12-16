variable "location" {
  type        = string
  description = "Azure region"
}

variable "name_ngw" {
  type        = string
  description = "The name of NAT Gateway"
}

variable "nat_sku" {
  type        = string
  description = "The SKU of the NAT Gateway"
}

variable "nat_pub_prefix_ip_sku" {
  type        = string
  description = "The SKU of the public IP prefix for the NAT Gateway"
}

variable "nat_gw_pip_name" {
  type        = string
  description = "The name of the public IP prefix for the NAT Gateway"
}

variable "rg_name" {
  type        = string
  description = "Name of the Lab Resource Group"
}
variable "subnet_id" {
  type        = string
  description = "The ID of the subnet to associate with the NAT Gateway"
}
variable "tags" {
  type        = map(string)
  description = "Tags to apply"
}

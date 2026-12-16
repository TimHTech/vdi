variable "location" {
  type        = string
  description = "Azure region"
}

variable "rg_name" {
  type        = string
  description = "Name of the Lab Resource Group"
}
variable "tags" {
  type        = map(string)
  description = "Tags to apply to the resource group"
}

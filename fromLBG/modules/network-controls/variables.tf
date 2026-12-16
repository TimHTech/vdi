variable "location" {
  type        = string
  description = "Azure region"
}

variable "nsg_name" {
  type        = string
  description = "Name of the Lab NSG"
}

variable "rg_name" {
  type        = string
  description = "Name of the Lab Resource Group"
}

variable "route_table_name" {
  type        = string
  description = "Name of the Lab Route Table"
}

variable "security_rules" {
  description = "List of NSG security rules"
  type = map(object({
    name                       = string
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    source_port_range          = optional(string, "*")
    destination_port_range     = optional(string)
    destination_port_ranges    = optional(list(string))
    source_address_prefix      = optional(string, "*")
    destination_address_prefix = optional(string, "*")
  }))
}

variable "subnet_id" {
  type        = string
  description = "The ID of the subnet to associate with the Route Table and NSG"
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply"
}

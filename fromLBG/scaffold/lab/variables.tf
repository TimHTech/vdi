variable "ARM_SUBSCRIPTION_ID" {
  type        = string
  description = "Subscription"
  default     = "cc1ccb8d-18a1-4dca-aa5a-54607876c990"
}

variable "ARM_TENANT_ID" {
  type        = string
  description = "Tenant"
  default     = "a22ff489-2ea9-48de-8d58-fa130b532d5d"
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

  default = {
    "allow-inbound-do-tcp-subnet" = {
      "access"                     = "Allow"
      "destination_address_prefix" = "10.170.128.0/28"
      "destination_port_ranges"    = ["7680", "3544"]
      "destination_port_range"     = null
      "direction"                  = "Inbound"
      "name"                       = "allow-inbound-do-tcp-subnet"
      "priority"                   = 100
      "protocol"                   = "Tcp"
      "source_address_prefix"      = "10.170.128.0/28"
      "source_port_range"          = "*"
    },
    "allow-do-UDP-inbound-subnet" = {
      "access"                     = "Allow"
      "destination_address_prefix" = "10.170.128.0/28"
      "destination_port_ranges"    = ["7680", "3544"]
      "destination_port_range"     = null
      "direction"                  = "Inbound"
      "name"                       = "allow-do-UDP-inbound-subnet"
      "priority"                   = 110
      "protocol"                   = "Udp"
      "source_address_prefix"      = "10.170.128.0/28"
      "source_port_range"          = "*"
    },
    "deny-inbound-subnet-subnet" = {
      "access"                     = "Deny"
      "destination_address_prefix" = "10.170.128.0/28"
      "destination_port_ranges"    = null
      "destination_port_range"     = "*"
      "direction"                  = "Inbound"
      "name"                       = "deny-inbound-subnet-subnet"
      "priority"                   = 2000
      "protocol"                   = "*"
      "source_address_prefix"      = "10.170.128.0/28"
      "source_port_range"          = "*"
    }
  }
}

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


variable "desktop_type" {
  type        = string
  description = "Desktop type"
}
variable "lab_id" {
  type        = string
  description = "lab_ID"
}

variable "address-space" {
  type        = string
  description = "Tags to apply to the resource group"
}


variable "tfc_azure_dynamic_credentials" {
  description = "Object containing Azure dynamic credentials configuration"
  type = object({
    default = object({
      client_id_file_path = string
      oidc_token_file_path = string
    })
    aliases = map(object({
      client_id_file_path = string
      oidc_token_file_path = string
    }))
  })
}

variable "nsg" {
  type        = any
  description = "Tags to apply to the resource group"
}

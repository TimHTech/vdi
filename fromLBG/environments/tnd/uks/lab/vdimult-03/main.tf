data "azurerm_client_config" "current" {
  lifecycle {
    postcondition {
      condition     = lower(trimspace(self.subscription_id)) == lower(trimspace(var.ARM_SUBSCRIPTION_ID))
      error_message = "The authenticated Azure subscription does not match var.ARM_SUBSCRIPTION_ID."
    }
  }
}

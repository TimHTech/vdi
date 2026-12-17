terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "=5.0"
    }
  }
  
  /*cloud {
    organization = "lbg-cloud-platform"
    workspaces {
      name = "lcp-azure-{env}-{region}-{desktop_type}-{lab_id}"
    }
  }
*/
}

data "azurerm_client_config" "current" {
  lifecycle {
    postcondition {
      condition     = lower(trimspace(self.subscription_id)) == lower(trimspace(var.ARM_SUBSCRIPTION_ID))
      error_message = "The authenticated Azure subscription does not match var.ARM_SUBSCRIPTION_ID."
    }
  }
}

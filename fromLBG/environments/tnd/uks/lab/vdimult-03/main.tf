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
provider "azurerm" {
  features {}
  // use_cli should be set to false to yield more accurate error messages on auth failure.
  use_cli              = false
  // use_oidc must be explicitly set to true when using multiple configurations.
  use_oidc             = true
  client_id_file_path  = var.tfc_azure_dynamic_credentials.default.client_id_file_path
  oidc_token_file_path = var.tfc_azure_dynamic_credentials.default.oidc_token_file_path
  subscription_id      = var.ARM_SUBSCRIPTION_ID
  tenant_id            = var.ARM_TENANT_ID
}

resource "azurerm_resource_group" "rg" {
  name     = var.rg_name
  location = var.location
  tags     = var.tags
}

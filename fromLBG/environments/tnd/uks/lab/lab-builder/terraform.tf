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

provider "azurerm" {
  features {}

ARM_SUBSCRIPTION_ID
}

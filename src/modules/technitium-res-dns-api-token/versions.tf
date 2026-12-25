terraform {
  required_version = ">= 1.15"

  required_providers {
    technitium = {
      source  = "darkhonor/technitium"
      version = ">= 1.3, < 2.0"
    }
    azapi = {
      source  = "azure/azapi"
      version = ">= 2.12, < 3.0"
    }
  }
}

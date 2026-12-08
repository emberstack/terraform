terraform {
  required_version = ">= 1.15"

  required_providers {
    synology = {
      source  = "emberstack/synology"
      version = ">= 0.3, < 1.0"
    }
  }
}

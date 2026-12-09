terraform {
  required_version = ">= 1.15"

  required_providers {
    synology = {
      source  = "emberstack/synology"
      version = ">= 0.4, < 1.0"
    }
  }
}

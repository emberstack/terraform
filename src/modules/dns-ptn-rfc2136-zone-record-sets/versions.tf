terraform {
  required_version = ">= 1.15"

  required_providers {
    dns = {
      source  = "hashicorp/dns"
      version = ">= 3.6, < 4.0"
    }
  }
}

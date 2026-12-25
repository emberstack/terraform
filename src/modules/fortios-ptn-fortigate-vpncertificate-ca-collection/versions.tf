terraform {
  required_version = ">= 1.15"

  required_providers {
    fortios = {
      source  = "fortinetdev/fortios"
      version = ">= 1.26, < 2.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = ">= 4.0, < 5.0"
    }
  }
}

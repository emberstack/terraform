variable "plugin" {
  description = "Plugin ID, the name a node's ACME domains refer to, such as `azure-dns`."
  type        = string
  nullable    = false
}

variable "api" {
  description = "acme.sh DNS API the plugin drives, such as `azure` for Azure DNS or `cf` for Cloudflare."
  type        = string
  nullable    = false
}

variable "data" {
  description = "Settings and credentials the DNS API reads, keyed by its acme.sh variable names, such as `AZUREDNS_TENANTID`. Ephemeral and write-only: sent to Proxmox VE and never stored in plan or state. `null` sends none."
  type        = map(string)
  default     = null
  sensitive   = true
  ephemeral   = true

  validation {
    condition     = var.data == null || var.data_version != null
    error_message = "data_version is required with data."
  }
}

variable "data_version" {
  description = "Version of `data`: a change sends it again. Required with `data`, because a write-only value cannot be compared with what Proxmox VE holds; derive it from whatever changes with the credentials, such as their secret's version."
  type        = number
  default     = null
}

variable "validation_delay" {
  description = "Seconds to wait after publishing the challenge record before asking the CA to validate it. `null` leaves it unmanaged; Proxmox VE waits 30."
  type        = number
  default     = null

  validation {
    condition     = var.validation_delay == null || try(var.validation_delay >= 0 && var.validation_delay <= 172800, false)
    error_message = "validation_delay must be between 0 and 172800 seconds."
  }
}

variable "disable" {
  description = "Disable the plugin without removing it. `null` leaves it unmanaged."
  type        = bool
  default     = null
}

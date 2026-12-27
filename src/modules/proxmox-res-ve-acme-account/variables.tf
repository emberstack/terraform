variable "name" {
  description = "Account name, which a node's certificate order refers to. A change registers a new account and deactivates this one at the CA."
  type        = string
  default     = "default"
  nullable    = false
}

variable "contact" {
  description = "Email address the CA sends account and expiry notices to, such as `admin@example.com`. One address: the provider reads back only the first. Changes in place."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[^@,\\s]+@[^@,\\s]+$", var.contact))
    error_message = "contact must be a single email address."
  }
}

# Not nullable: the provider always reads the directory back, so a null would
# plan a replacement of every existing account.
variable "directory" {
  description = "ACME directory URL of the CA. Defaults to Let's Encrypt's production directory, as Proxmox VE does. A change registers a new account and deactivates this one at the CA."
  type        = string
  default     = "https://acme-v02.api.letsencrypt.org/directory"
  nullable    = false

  validation {
    condition     = can(regex("^https?://", var.directory))
    error_message = "directory must be an http or https URL."
  }
}

variable "tos" {
  description = "URL of the CA's terms of service; setting it agrees to them, which Let's Encrypt requires. `null` for a CA without terms. An imported account needs the exact URL it was registered with. A change registers a new account and deactivates this one at the CA."
  type        = string
}

variable "eab_kid" {
  description = "Key identifier for External Account Binding, which CAs such as ZeroSSL require. Requires `eab_hmac_key`. Sent at registration and never read back, so leave it `null` when importing an account. A change registers a new account and deactivates this one at the CA."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = (var.eab_kid == null) == (var.eab_hmac_key == null)
    error_message = "eab_kid and eab_hmac_key must be set together."
  }
}

variable "eab_hmac_key" {
  description = "HMAC key for External Account Binding. Requires `eab_kid`. Sent at registration and never read back, so leave it `null` when importing an account."
  type        = string
  default     = null
  sensitive   = true
}

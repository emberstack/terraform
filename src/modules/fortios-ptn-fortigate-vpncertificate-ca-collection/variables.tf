variable "bundles" {
  description = "PEM bundles, each holding one or more certificates (`-----BEGIN CERTIFICATE-----` blocks, no private keys). Every CA certificate in them that is not self-signed is installed once, so a full chain (leaf, intermediates, cross-signs) can be passed as is."
  type        = list(string)
  default     = []
  nullable    = false

  validation {
    condition     = alltrue([for b in var.bundles : length(regexall("-----BEGIN CERTIFICATE-----", b)) >= 1])
    error_message = "Each bundle must hold at least one PEM certificate."
  }

  validation {
    condition     = alltrue([for b in var.bundles : length(regexall("PRIVATE KEY-----", b)) == 0])
    error_message = "Bundles must not contain private keys."
  }
}

variable "range" {
  description = "Scope of the installed CA certificates: `global` (default) or `vdom`."
  type        = string
  default     = "global"
  nullable    = false

  validation {
    condition     = contains(["global", "vdom"], var.range)
    error_message = "range must be global or vdom."
  }
}

variable "ssl_inspection_trusted" {
  description = "`enable` or `disable`: trust the installed certificates when validating servers during SSL inspection. `null` leaves the FortiOS default (`enable`)."
  type        = string
  default     = null

  validation {
    condition     = var.ssl_inspection_trusted == null || contains(["enable", "disable"], coalesce(var.ssl_inspection_trusted, "enable"))
    error_message = "ssl_inspection_trusted must be enable or disable."
  }
}

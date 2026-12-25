variable "name" {
  description = "The TSIG key's name, a domain-style name such as `updates` or `updates.example.com`, without a trailing dot. Clients send it with each signed message; many expect it with a trailing dot. Changing it replaces the key."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?(\\.[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?)*$", var.name)) && length(var.name) <= 253
    error_message = "name must be lowercase domain-style labels without a trailing dot."
  }
}

variable "algorithm" {
  description = "HMAC algorithm: `hmac-sha256` (the default), `hmac-sha384`, `hmac-sha512`, their truncated forms `hmac-sha256-128`, `hmac-sha384-192` and `hmac-sha512-256`, or the legacy `hmac-sha1` and `hmac-md5.sig-alg.reg.int`. Changing it replaces the key."
  type        = string
  default     = "hmac-sha256"
  nullable    = false

  validation {
    condition     = contains(["hmac-md5.sig-alg.reg.int", "hmac-sha1", "hmac-sha256", "hmac-sha256-128", "hmac-sha384", "hmac-sha384-192", "hmac-sha512", "hmac-sha512-256"], var.algorithm)
    error_message = "algorithm must be one Technitium supports, such as hmac-sha256."
  }
}

variable "shared_secret" {
  description = "Base64-encoded shared secret, such as one read from Key Vault, where the key's clients read it too. `null` (the default) lets the server generate one. The provider has no write-only argument for it, so it is stored in state either way."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.shared_secret == null || (can(regex("^[A-Za-z0-9+/]+={0,2}$", var.shared_secret)) && length(var.shared_secret) % 4 == 0)
    error_message = "shared_secret must be base64-encoded."
  }
}

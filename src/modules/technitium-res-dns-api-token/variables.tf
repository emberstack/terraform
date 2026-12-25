variable "user" {
  description = "The existing Technitium user the token is created for; the token carries that user's permissions. Changing it replaces the token."
  type        = string
  nullable    = false

  validation {
    condition     = length(trimspace(var.user)) > 0
    error_message = "user must not be empty."
  }
}

variable "name" {
  description = "The token's name, unique per user. Changing it replaces the token."
  type        = string
  nullable    = false

  validation {
    condition     = length(trimspace(var.name)) > 0
    error_message = "name must not be empty."
  }
}

variable "key_vault_secret" {
  description = <<-EOT
    Key Vault secret to copy the token to. Leave null to skip.

    - `key_vault_id` — resource ID of the vault.
    - `name` — secret name: 1–127 letters, digits and hyphens.
    - `content_type` — content type recorded on the secret.
    - `tags` — tags on the secret. Key Vault allows at most 15.

    Every new token writes a new version. The write goes through the ARM
    control plane, which needs `Microsoft.KeyVault/vaults/secrets/write`
    (Owner, Contributor, Key Vault Contributor). ARM has no delete for vault
    secrets: destroying the module, or setting this back to null, leaves the
    secret in the vault.
  EOT

  type = object({
    key_vault_id = string
    name         = string
    content_type = optional(string)
    tags         = optional(map(string), {})
  })
  default = null

  validation {
    condition = var.key_vault_secret == null || can(regex(
      "(?i)^/subscriptions/[^/]+/resourceGroups/[^/]+/providers/Microsoft\\.KeyVault/vaults/[^/]+$",
      var.key_vault_secret.key_vault_id
    ))
    error_message = "key_vault_secret.key_vault_id must be a Key Vault resource ID (/subscriptions/.../resourceGroups/.../providers/Microsoft.KeyVault/vaults/<name>)."
  }

  validation {
    condition     = var.key_vault_secret == null || can(regex("^[a-zA-Z0-9-]{1,127}$", var.key_vault_secret.name))
    error_message = "key_vault_secret.name must be 1–127 letters, digits and hyphens."
  }

  validation {
    condition     = var.key_vault_secret == null || length(var.key_vault_secret.tags) <= 15
    error_message = "key_vault_secret.tags allows at most 15 tags."
  }
}

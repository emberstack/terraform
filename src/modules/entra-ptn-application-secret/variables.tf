variable "application_id" {
  description = <<-EOT
    Resource ID of the application that gets the client secret, in the form
    `/applications/<object_id>`: the `application.id` output of
    `entra-res-application`, or `azuread_application.id`.
  EOT

  type = string

  validation {
    condition     = can(regex("^/applications/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.application_id))
    error_message = "application_id must be /applications/<object_id>."
  }
}

variable "display_name" {
  description = "Label shown against the secret in Entra. Changing it replaces the secret."
  type        = string
  default     = null
}

variable "rotation" {
  description = <<-EOT
    When the secret is replaced, and how long it stays valid past that point.

    - `days` — days from creation until the secret is due for rotation.
      Terraform has no clock of its own: the replacement happens on the first
      plan and apply after that date, not on the date itself.
    - `grace_days` — days the secret stays valid after its rotation date: the
      window in which an apply has to run. The secret expires `days +
      grace_days` after it was created.

    Changing either value replaces the secret. A tenant app management policy
    can cap secret lifetime, and Entra rejects an expiry beyond it.
  EOT

  type = object({
    days       = optional(number, 180)
    grace_days = optional(number, 30)
  })
  default  = {}
  nullable = false

  validation {
    condition     = var.rotation.days >= 1 && floor(var.rotation.days) == var.rotation.days
    error_message = "rotation.days must be a whole number of at least 1."
  }

  validation {
    condition     = var.rotation.grace_days >= 1 && floor(var.rotation.grace_days) == var.rotation.grace_days
    error_message = "rotation.grace_days must be a whole number of at least 1."
  }
}

variable "output_value" {
  description = <<-EOT
    Expose the secret value through the `value` output. Off by default.

    With it on, the value is part of `terraform output -json`, so anything
    that publishes a configuration's outputs publishes the secret with it. The
    value is in state either way.
  EOT

  type     = bool
  default  = false
  nullable = false
}

variable "key_vault_secret" {
  description = <<-EOT
    Key Vault secret to write the value to. Leave null to skip.

    - `key_vault_id` — resource ID of the vault.
    - `name` — secret name: 1–127 letters, digits and hyphens.
    - `content_type` — content type recorded on the secret.
    - `tags` — tags on the secret. Key Vault allows at most 15.

    The secret's expiry follows the client secret's, and every rotation
    writes a new version.

    The write goes through the ARM control plane, which needs
    `Microsoft.KeyVault/vaults/secrets/write` (Owner, Contributor, Key Vault
    Contributor). Data-plane roles such as Key Vault Secrets Officer do not
    carry it.

    ARM has no delete for vault secrets: destroying the module, or setting
    this back to null, leaves the secret in the vault.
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

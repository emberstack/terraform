# =============================================================================
# APPLICATION CLIENT SECRET
# =============================================================================
# Client secret for an existing application, replaced on a schedule and
# optionally written to a Key Vault secret.
#
# ROTATION RUNS ON APPLY
# `time_rotating` only notices its rotation date during a plan. The first
# apply after that date creates the replacement secret, rewrites the vault
# secret, then deletes the old client secret. With no apply inside the grace
# window, the secret expires.
# =============================================================================

locals {
  # Seconds since the epoch, which Key Vault wants for `exp`. Same instant as
  # the client secret's `end_date`. `time_rotating`'s `unix` is its rotation
  # instant, not its creation time, so only the grace period is added.
  expires_unix = time_rotating.this.unix + var.rotation.grace_days * 86400
}

# -----------------------------------------------------------------------------
# Rotation schedule
# -----------------------------------------------------------------------------

resource "time_rotating" "this" {
  rotation_days = var.rotation.days
}

# -----------------------------------------------------------------------------
# Client secret
# -----------------------------------------------------------------------------

resource "azuread_application_password" "this" {
  application_id = var.application_id
  display_name   = var.display_name
  end_date       = timeadd(time_rotating.this.rotation_rfc3339, "${var.rotation.grace_days * 24}h")

  rotate_when_changed = {
    rotation = time_rotating.this.id
  }

  # The replacement exists, and the vault holds it, before the old secret is
  # deleted.
  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------------------------------------------------------
# Key Vault secret
# -----------------------------------------------------------------------------
# A resource action rather than an azapi_resource: ARM can create and update
# vault secrets but cannot delete them, so a managed resource would fail every
# destroy. The value travels in `sensitive_body`, which is write-only and stays
# out of this resource's state.
#
# A PUT without `value` is rejected (ParameterNotSpecified), and
# `sensitive_body_version` decides when the value is sent. Its version is a
# hash of the client secret's key ID and the rest of the body, so every PUT,
# whether from a rotation or from a change of expiry, tags or content type,
# carries the value.

locals {
  key_vault_secret_body = var.key_vault_secret == null ? null : {
    tags = var.key_vault_secret.tags
    properties = merge(
      {
        attributes = {
          enabled = true
          exp     = local.expires_unix
        }
      },
      { for k, v in { contentType = var.key_vault_secret.content_type } : k => v if v != null },
    )
  }
}

resource "azapi_resource_action" "key_vault_secret" {
  count = var.key_vault_secret != null ? 1 : 0

  type        = "Microsoft.KeyVault/vaults/secrets@2024-11-01"
  resource_id = "${var.key_vault_secret.key_vault_id}/secrets/${var.key_vault_secret.name}"
  method      = "PUT"

  body = local.key_vault_secret_body

  sensitive_body = {
    properties = {
      value = azuread_application_password.this.value
    }
  }

  sensitive_body_version = {
    "properties.value" = sha256(jsonencode({
      key_id = azuread_application_password.this.key_id
      body   = local.key_vault_secret_body
    }))
  }

  response_export_values = ["properties.secretUri", "properties.secretUriWithVersion"]
}

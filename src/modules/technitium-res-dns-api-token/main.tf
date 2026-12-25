# =============================================================================
# TECHNITIUM API TOKEN (technitium_api_token)
# =============================================================================
# A non-expiring API token for an existing Technitium user, for automation.
# The token carries the user's permissions. Technitium returns its value only
# when it creates it, so the value is stored in state and can only be copied
# out, here to an optional Key Vault secret its clients read; it cannot be
# supplied. Destroying the token revokes it.
# =============================================================================

# -----------------------------------------------------------------------------
# Token
# -----------------------------------------------------------------------------

resource "technitium_api_token" "this" {
  user       = var.user
  token_name = var.name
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
# `sensitive_body_version` decides when the value is sent. Its version hashes
# a digest of the token with the rest of the body, so a new token and every
# change of tags or content type each send the value again.

locals {
  key_vault_secret_body = var.key_vault_secret == null ? null : {
    tags = var.key_vault_secret.tags
    properties = merge(
      { attributes = { enabled = true } },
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
      value = technitium_api_token.this.token
    }
  }

  sensitive_body_version = {
    "properties.value" = sha256(jsonencode({
      token = nonsensitive(sha256(technitium_api_token.this.token))
      body  = local.key_vault_secret_body
    }))
  }

  response_export_values = ["properties.secretUri", "properties.secretUriWithVersion"]
}

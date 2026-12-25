output "id" {
  description = "The token's identifier, `<user>/<name>`."
  value       = technitium_api_token.this.id
}

output "user" {
  description = "The user the token belongs to."
  value       = technitium_api_token.this.user
}

output "name" {
  description = "The token's name."
  value       = technitium_api_token.this.token_name
}

output "token" {
  description = "The token's value."
  value       = technitium_api_token.this.token
  sensitive   = true
}

output "key_vault_secret" {
  description = <<-EOT
    The vault secret the token was copied to, or null when `key_vault_secret`
    is unset: `id` (resource ID), `uri` (versionless secret URI) and
    `version_uri` (URI of the version holding the current value).
  EOT

  value = var.key_vault_secret != null ? {
    id          = azapi_resource_action.key_vault_secret[0].resource_id
    uri         = azapi_resource_action.key_vault_secret[0].output.properties.secretUri
    version_uri = azapi_resource_action.key_vault_secret[0].output.properties.secretUriWithVersion
  } : null
}

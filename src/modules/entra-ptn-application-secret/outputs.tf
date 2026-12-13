output "password" {
  description = <<-EOT
    The client secret's `key_id`, `display_name`, `start_date` and `end_date`,
    plus `rotation_date`: the first apply after it replaces the secret. Never
    the value — see `value`.
  EOT

  value = {
    key_id        = azuread_application_password.this.key_id
    display_name  = azuread_application_password.this.display_name
    start_date    = azuread_application_password.this.start_date
    end_date      = azuread_application_password.this.end_date
    rotation_date = time_rotating.this.rotation_rfc3339
  }
}

output "value" {
  description = "The client secret value, or null unless `output_value` is true."
  sensitive   = true
  value       = var.output_value ? azuread_application_password.this.value : null
}

output "key_vault_secret" {
  description = <<-EOT
    The vault secret the value was written to, or null when `key_vault_secret`
    is unset: `id` (resource ID), `uri` (versionless secret URI) and
    `version_uri` (URI of the version holding the current value).
  EOT

  value = var.key_vault_secret != null ? {
    id          = azapi_resource_action.key_vault_secret[0].resource_id
    uri         = azapi_resource_action.key_vault_secret[0].output.properties.secretUri
    version_uri = azapi_resource_action.key_vault_secret[0].output.properties.secretUriWithVersion
  } : null
}

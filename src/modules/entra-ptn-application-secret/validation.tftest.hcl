# =============================================================================
# entra-ptn-application-secret tests
# =============================================================================
# Offline: every provider is mocked. The positive runs use `command = apply` so
# computed attributes resolve and the outputs actually evaluate. The time and
# azapi mocks pin values the module does arithmetic on or reads back; random
# mock strings would break `timeadd` and the response lookups.
# =============================================================================

mock_provider "azuread" {}

mock_provider "time" {
  mock_resource "time_rotating" {
    defaults = {
      id               = "2027-01-01T00:00:00Z"
      unix             = 1814313600 # rotation_rfc3339, as the real resource reports it
      rotation_rfc3339 = "2027-06-30T00:00:00Z"
    }
  }
}

mock_provider "azapi" {
  mock_resource "azapi_resource_action" {
    defaults = {
      output = {
        properties = {
          secretUri            = "https://kv.vault.azure.net/secrets/app-secret"
          secretUriWithVersion = "https://kv.vault.azure.net/secrets/app-secret/0123456789abcdef"
        }
      }
    }
  }
}

variables {
  application_id = "/applications/00000000-0000-0000-0000-000000000001"
}

# =============================================================================
# POSITIVE
# =============================================================================

run "defaults_write_nothing_extra" {
  command = apply

  assert {
    condition     = length(azapi_resource_action.key_vault_secret) == 0
    error_message = "No vault write expected without key_vault_secret."
  }

  assert {
    condition     = output.value == null
    error_message = "value must stay null without output_value."
  }

  assert {
    condition     = output.key_vault_secret == null
    error_message = "key_vault_secret output must be null without key_vault_secret."
  }

  assert {
    condition     = azuread_application_password.this.end_date == "2027-07-30T00:00:00Z"
    error_message = "end_date must be the rotation date plus 30 grace days."
  }

  assert {
    condition     = output.password.rotation_date == "2027-06-30T00:00:00Z"
    error_message = "rotation_date must come from time_rotating."
  }
}

run "output_and_vault_opt_ins" {
  command = apply

  variables {
    output_value = true
    rotation     = { days = 90, grace_days = 14 }
    key_vault_secret = {
      key_vault_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.KeyVault/vaults/kv"
      name         = "app-secret"
      tags         = { owner = "ops" }
    }
  }

  assert {
    condition     = output.value != null
    error_message = "value must be exposed with output_value."
  }

  assert {
    condition     = azapi_resource_action.key_vault_secret[0].resource_id == "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.KeyVault/vaults/kv/secrets/app-secret"
    error_message = "Vault secret resource ID is wrong."
  }

  assert {
    condition     = azapi_resource_action.key_vault_secret[0].body.properties.attributes.exp == 1814313600 + 14 * 86400
    error_message = "Vault expiry must be the rotation date + grace_days (the client secret's end_date), in epoch seconds."
  }

  assert {
    condition     = !contains(keys(azapi_resource_action.key_vault_secret[0].body.properties), "contentType")
    error_message = "A null content_type must be left out of the request."
  }

  assert {
    condition     = output.key_vault_secret.version_uri == "https://kv.vault.azure.net/secrets/app-secret/0123456789abcdef"
    error_message = "key_vault_secret output must read the PUT response."
  }
}

# =============================================================================
# NEGATIVE
# =============================================================================

run "rejects_bare_object_id" {
  command = plan

  variables {
    application_id = "00000000-0000-0000-0000-000000000001"
  }

  expect_failures = [var.application_id]
}

run "rejects_zero_rotation_days" {
  command = plan

  variables {
    rotation = { days = 0 }
  }

  expect_failures = [var.rotation]
}

run "rejects_fractional_grace_days" {
  command = plan

  variables {
    rotation = { grace_days = 1.5 }
  }

  expect_failures = [var.rotation]
}

run "rejects_non_vault_id" {
  command = plan

  variables {
    key_vault_secret = {
      key_vault_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Storage/storageAccounts/sa"
      name         = "app-secret"
    }
  }

  expect_failures = [var.key_vault_secret]
}

run "rejects_bad_secret_name" {
  command = plan

  variables {
    key_vault_secret = {
      key_vault_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.KeyVault/vaults/kv"
      name         = "app_secret"
    }
  }

  expect_failures = [var.key_vault_secret]
}

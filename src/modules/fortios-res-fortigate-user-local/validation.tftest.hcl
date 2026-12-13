# =============================================================================
# fortios-res-fortigate-user-local tests
# =============================================================================
# Offline: the provider is mocked. The positive run uses `command = apply` so
# the outputs evaluate.
# =============================================================================

mock_provider "fortios" {}

variables {
  name   = "alice"
  passwd = "correct-horse-battery-staple"
}

# =============================================================================
# POSITIVE
# =============================================================================

run "defaults" {
  command = apply

  assert {
    condition     = fortios_user_local.this.type == "password" && fortios_user_local.this.status == "enable"
    error_message = "A user must default to an enabled password user."
  }

  assert {
    condition     = fortios_user_local.this.authtimeout == null
    error_message = "authtimeout must stay unmanaged by default."
  }

  assert {
    condition     = output.name == "alice"
    error_message = "The name output must echo the user name."
  }
}

run "disabled_with_timeout" {
  command = plan

  variables {
    status      = "disable"
    authtimeout = 0
  }

  assert {
    condition     = fortios_user_local.this.status == "disable" && fortios_user_local.this.authtimeout == 0
    error_message = "status and authtimeout must pass through."
  }
}

# =============================================================================
# NEGATIVE
# =============================================================================

run "rejects_empty_name" {
  command = plan

  variables {
    name = ""
  }

  expect_failures = [var.name]
}

run "rejects_long_name" {
  command = plan

  variables {
    name = join("", [for i in range(65) : "a"])
  }

  expect_failures = [var.name]
}

run "rejects_empty_passwd" {
  command = plan

  variables {
    passwd = ""
  }

  expect_failures = [var.passwd]
}

run "rejects_long_passwd" {
  command = plan

  variables {
    passwd = join("", [for i in range(129) : "a"])
  }

  expect_failures = [var.passwd]
}

run "rejects_unknown_status" {
  command = plan

  variables {
    status = "enabled"
  }

  expect_failures = [var.status]
}

run "rejects_authtimeout_out_of_range" {
  command = plan

  variables {
    authtimeout = 1441
  }

  expect_failures = [var.authtimeout]
}

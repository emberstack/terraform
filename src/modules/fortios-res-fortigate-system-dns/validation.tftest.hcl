# =============================================================================
# fortios-res-fortigate-system-dns tests
# =============================================================================
# Offline: the provider is mocked.
# =============================================================================

mock_provider "fortios" {}

variables {
  primary = "1.1.1.1"
}

# =============================================================================
# POSITIVE
# =============================================================================

# interface_select_method is optional and computed: left unset, the plan
# shows it unknown and the device keeps its value, so only `interface` can be
# asserted here.
run "defaults" {
  command = plan

  assert {
    condition     = fortios_system_dns.this.interface == null
    error_message = "interface must stay unset by default."
  }
}

run "auto" {
  command = plan

  variables {
    interface_select_method = "auto"
  }

  assert {
    condition     = fortios_system_dns.this.interface_select_method == "auto"
    error_message = "interface_select_method must be passed through."
  }
}

run "specify_with_interface" {
  command = plan

  variables {
    interface_select_method = "specify"
    interface               = "wan1"
  }

  assert {
    condition     = fortios_system_dns.this.interface == "wan1"
    error_message = "interface must be passed through with specify."
  }
}

# =============================================================================
# NEGATIVE
# =============================================================================

run "rejects_unknown_method" {
  command = plan

  variables {
    interface_select_method = "manual"
  }

  expect_failures = [var.interface_select_method]
}

run "rejects_specify_without_interface" {
  command = plan

  variables {
    interface_select_method = "specify"
  }

  expect_failures = [var.interface]
}

run "rejects_interface_without_specify" {
  command = plan

  variables {
    interface_select_method = "sdwan"
    interface               = "wan1"
  }

  expect_failures = [var.interface]
}

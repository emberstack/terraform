# =============================================================================
# FortiExtender
# =============================================================================
# FortiOS creates an extender entry as `discovered` when an extender first
# calls in, under a name it chooses. `update_if_exist` defaults to true, so an
# entry with the same `name` is updated instead of failing on the duplicate:
# use the discovered entry's name to adopt it, or import it.
#
# `fosid` (the serial number), `extension_type`, `profile` and the
# `wan_extension` fields are Optional without Computed in the provider:
# leaving one unset while the device holds a value plans it to null.
#
# Per-extender `allowaccess` only applies when `override_allowaccess` is
# enabled; otherwise the extender inherits it from its profile and the device
# stores nothing, so the module sends it only with the override.
#
# The provider never reads `login_password` back, so a change made on the
# device is not detected.
# =============================================================================

resource "fortios_extensioncontroller_extender" "this" {
  update_if_exist = var.update_if_exist

  name                           = var.name
  fosid                          = var.fosid
  authorized                     = var.authorized
  ext_name                       = var.ext_name
  description                    = var.description
  device_id                      = var.device_id
  extension_type                 = var.extension_type
  profile                        = var.profile
  override_allowaccess           = var.override_allowaccess
  allowaccess                    = var.override_allowaccess == "enable" && length(var.allowaccess) > 0 ? join(" ", var.allowaccess) : null
  override_login_password_change = var.override_login_password_change
  login_password_change          = var.login_password_change
  login_password                 = var.login_password
  override_enforce_bandwidth     = var.override_enforce_bandwidth
  enforce_bandwidth              = var.enforce_bandwidth
  bandwidth_limit                = var.bandwidth_limit
  firmware_provision_latest      = var.firmware_provision_latest

  dynamic "wan_extension" {
    for_each = var.wan_extension == null ? [] : [var.wan_extension]
    content {
      modem1_extension      = wan_extension.value.modem1_extension
      modem1_pdn1_interface = wan_extension.value.modem1_pdn1_interface
      modem1_pdn2_interface = wan_extension.value.modem1_pdn2_interface
      modem1_pdn3_interface = wan_extension.value.modem1_pdn3_interface
      modem1_pdn4_interface = wan_extension.value.modem1_pdn4_interface
      modem2_extension      = wan_extension.value.modem2_extension
      modem2_pdn1_interface = wan_extension.value.modem2_pdn1_interface
      modem2_pdn2_interface = wan_extension.value.modem2_pdn2_interface
      modem2_pdn3_interface = wan_extension.value.modem2_pdn3_interface
      modem2_pdn4_interface = wan_extension.value.modem2_pdn4_interface
    }
  }
}

# =============================================================================
# FortiExtender profile
# =============================================================================
# Covers the profile's top-level settings and its cellular block. The Wi-Fi,
# LAN-extension and SMS-notification blocks are not managed: the provider marks
# them Computed, so FortiOS keeps whatever the profile holds.
#
# Inside `cellular`, a modem block that is omitted is left as FortiOS holds it.
# `allowaccess`, the cellular `dataplans` list, `preferred_carrier`,
# `redundant_intf`, the `pdn*_dataplan` fields and `auto_switch.switch_back`
# are Optional without Computed in the provider: leaving one unset while the
# device holds a value plans it to null, and with `cellular` set an empty
# `dataplans` list removes the profile's data plan bindings.
#
# The provider never reads `login_password` or the SIM PIN codes back, so a
# change made on the device is not detected.
# =============================================================================

locals {
  pin_codes = {
    modem1 = { sim1 = var.sim_pin_codes.modem1_sim1, sim2 = var.sim_pin_codes.modem1_sim2 }
    modem2 = { sim1 = var.sim_pin_codes.modem2_sim1, sim2 = var.sim_pin_codes.modem2_sim2 }
  }
}

resource "fortios_extensioncontroller_extenderprofile" "this" {
  update_if_exist = var.update_if_exist

  name                  = var.name
  fosid                 = var.fosid
  model                 = var.model
  extension             = var.extension
  allowaccess           = length(var.allowaccess) == 0 ? null : join(" ", var.allowaccess)
  login_password_change = var.login_password_change
  login_password        = var.login_password
  enforce_bandwidth     = var.enforce_bandwidth
  bandwidth_limit       = var.bandwidth_limit

  dynamic "cellular" {
    for_each = var.cellular == null ? [] : [var.cellular]
    content {
      dynamic "dataplan" {
        for_each = toset(cellular.value.dataplans)
        content {
          name = dataplan.value
        }
      }

      dynamic "controller_report" {
        for_each = cellular.value.controller_report == null ? [] : [cellular.value.controller_report]
        content {
          status           = controller_report.value.status
          interval         = controller_report.value.interval
          signal_threshold = controller_report.value.signal_threshold
        }
      }

      dynamic "modem1" {
        for_each = cellular.value.modem1 == null ? [] : [cellular.value.modem1]
        content {
          redundant_mode    = modem1.value.redundant_mode
          redundant_intf    = modem1.value.redundant_intf
          default_sim       = modem1.value.default_sim
          gps               = modem1.value.gps
          sim1_pin          = modem1.value.sim1_pin
          sim2_pin          = modem1.value.sim2_pin
          sim1_pin_code     = local.pin_codes.modem1.sim1
          sim2_pin_code     = local.pin_codes.modem1.sim2
          preferred_carrier = modem1.value.preferred_carrier
          multiple_pdn      = modem1.value.multiple_pdn
          pdn1_dataplan     = modem1.value.pdn1_dataplan
          pdn2_dataplan     = modem1.value.pdn2_dataplan
          pdn3_dataplan     = modem1.value.pdn3_dataplan
          pdn4_dataplan     = modem1.value.pdn4_dataplan

          dynamic "auto_switch" {
            for_each = modem1.value.auto_switch == null ? [] : [modem1.value.auto_switch]
            content {
              disconnect           = auto_switch.value.disconnect
              disconnect_threshold = auto_switch.value.disconnect_threshold
              disconnect_period    = auto_switch.value.disconnect_period
              signal               = auto_switch.value.signal
              dataplan             = auto_switch.value.dataplan
              switch_back          = length(auto_switch.value.switch_back) == 0 ? null : join(" ", auto_switch.value.switch_back)
              switch_back_time     = auto_switch.value.switch_back_time
              switch_back_timer    = auto_switch.value.switch_back_timer
            }
          }
        }
      }

      dynamic "modem2" {
        for_each = cellular.value.modem2 == null ? [] : [cellular.value.modem2]
        content {
          redundant_mode    = modem2.value.redundant_mode
          redundant_intf    = modem2.value.redundant_intf
          default_sim       = modem2.value.default_sim
          gps               = modem2.value.gps
          sim1_pin          = modem2.value.sim1_pin
          sim2_pin          = modem2.value.sim2_pin
          sim1_pin_code     = local.pin_codes.modem2.sim1
          sim2_pin_code     = local.pin_codes.modem2.sim2
          preferred_carrier = modem2.value.preferred_carrier
          multiple_pdn      = modem2.value.multiple_pdn
          pdn1_dataplan     = modem2.value.pdn1_dataplan
          pdn2_dataplan     = modem2.value.pdn2_dataplan
          pdn3_dataplan     = modem2.value.pdn3_dataplan
          pdn4_dataplan     = modem2.value.pdn4_dataplan

          dynamic "auto_switch" {
            for_each = modem2.value.auto_switch == null ? [] : [modem2.value.auto_switch]
            content {
              disconnect           = auto_switch.value.disconnect
              disconnect_threshold = auto_switch.value.disconnect_threshold
              disconnect_period    = auto_switch.value.disconnect_period
              signal               = auto_switch.value.signal
              dataplan             = auto_switch.value.dataplan
              switch_back          = length(auto_switch.value.switch_back) == 0 ? null : join(" ", auto_switch.value.switch_back)
              switch_back_time     = auto_switch.value.switch_back_time
              switch_back_timer    = auto_switch.value.switch_back_timer
            }
          }
        }
      }
    }
  }
}

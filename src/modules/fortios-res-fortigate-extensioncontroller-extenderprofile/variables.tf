variable "update_if_exist" {
  description = "If true, an existing extender profile with the same name is updated in place instead of erroring on duplicate-mkey. FortiOS ships a default profile per model, so this is how one of those is adopted."
  type        = bool
  default     = true
}

variable "name" {
  description = "Name of the extender profile, at most 31 characters. This is the FortiOS mkey and the value an extender references via its `profile` field."
  type        = string

  validation {
    condition     = length(var.name) >= 1 && length(var.name) <= 31
    error_message = "name must be 1 to 31 characters."
  }
}

variable "fosid" {
  description = "Numeric profile ID, 0 to 32. Null lets FortiOS assign one."
  type        = number
  default     = null

  validation {
    condition     = var.fosid == null || (coalesce(var.fosid, 0) >= 0 && coalesce(var.fosid, 0) <= 32)
    error_message = "fosid must be 0 to 32."
  }
}

variable "model" {
  description = "FortiExtender model the profile is for, e.g. `FX511F` or `FXW51G`. The accepted list depends on the FortiOS version."
  type        = string

  validation {
    condition     = length(var.model) >= 1
    error_message = "model must not be empty."
  }
}

variable "extension" {
  description = "Extension mode: `wan-extension` (the extender is a WAN uplink of the FortiGate) or `lan-extension` (the extender extends a FortiGate LAN to a remote site). Null leaves the FortiOS default (`wan-extension`)."
  type        = string
  default     = null

  validation {
    condition     = var.extension == null || contains(["wan-extension", "lan-extension"], coalesce(var.extension, "wan-extension"))
    error_message = "extension must be wan-extension or lan-extension."
  }
}

variable "allowaccess" {
  description = "Management protocols the extender accepts: any of `ping`, `telnet`, `http`, `https`, `ssh`, `snmp`. Empty sends nothing."
  type        = list(string)
  default     = []
  nullable    = false

  validation {
    condition     = alltrue([for p in var.allowaccess : contains(["ping", "telnet", "http", "https", "ssh", "snmp"], p)])
    error_message = "allowaccess entries must be ping, telnet, http, https, ssh or snmp."
  }
}

variable "login_password_change" {
  description = "Extender admin password handling: `yes` sets `login_password`, `default` resets it to the factory default, `no` leaves it unchanged. Null leaves the FortiOS setting as it is."
  type        = string
  default     = null

  validation {
    condition     = var.login_password_change == null || contains(["yes", "default", "no"], coalesce(var.login_password_change, "no"))
    error_message = "login_password_change must be yes, default or no."
  }
}

variable "login_password" {
  description = "Extender admin password when `login_password_change` is `yes`, at most 27 characters. Never read back: a change made on the device is not detected."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.login_password == null || length(coalesce(var.login_password, "x")) <= 27
    error_message = "login_password must be at most 27 characters."
  }
}

variable "enforce_bandwidth" {
  description = "`enable` caps throughput on the LAN-extension interface at `bandwidth_limit`. Null leaves the FortiOS setting as it is."
  type        = string
  default     = null

  validation {
    condition     = var.enforce_bandwidth == null || contains(["enable", "disable"], coalesce(var.enforce_bandwidth, "disable"))
    error_message = "enforce_bandwidth must be enable or disable."
  }
}

variable "bandwidth_limit" {
  description = "LAN-extension throughput cap in Mbps, 1 to 16776000, applied when `enforce_bandwidth` is `enable`. Null leaves the FortiOS setting as it is."
  type        = number
  default     = null

  validation {
    condition     = var.bandwidth_limit == null || (coalesce(var.bandwidth_limit, 1) >= 1 && coalesce(var.bandwidth_limit, 1) <= 16776000)
    error_message = "bandwidth_limit must be 1 to 16776000."
  }
}

variable "cellular" {
  description = <<-EOT
    Cellular settings. `null` (the default) omits the block and leaves FortiOS's.
    - dataplans:         names of the data plans the profile may use. Not
                         Computed: an empty list removes the bindings.
    - controller_report: periodic modem status report to the FortiGate.
      - status:           `enable` or `disable`.
      - interval:         report interval in seconds.
      - signal_threshold: signal level (10 to 50) that triggers a report.
    - modem1, modem2:    per-modem settings; an omitted modem is left as FortiOS
                         holds it.
      - redundant_mode:    `enable` turns on redundant mode with `redundant_intf`.
      - redundant_intf:    interface used when `redundant_mode` is enabled.
      - default_sim:       `sim1`, `sim2`, `carrier` or `cost`.
      - gps:               `enable` or `disable`.
      - sim1_pin, sim2_pin: `enable` unlocks the SIM with its PIN code (see
                           `sim_pin_codes`).
      - preferred_carrier: carrier preferred when `default_sim` is `carrier`.
      - multiple_pdn:      `enable` allows up to four PDN connections.
      - pdn1_dataplan..pdn4_dataplan: data plan per PDN when `multiple_pdn` is
                           enabled.
      - auto_switch:       SIM switching rules.
        - disconnect, signal, dataplan: `enable` switches SIM on repeated
                           disconnects, low signal, or an exhausted data plan.
        - disconnect_threshold: disconnects (1 to 100) within
                           `disconnect_period` (600 to 18000 s) that trigger a
                           switch.
        - switch_back:     list of `time` and/or `timer`: when to return to the
                           default SIM.
        - switch_back_time: time of day in UTC (HH:MM) for `time`.
        - switch_back_timer: seconds (3600 or more) for `timer`.
  EOT
  type = object({
    dataplans = optional(list(string), [])
    controller_report = optional(object({
      status           = optional(string)
      interval         = optional(number)
      signal_threshold = optional(number)
    }))
    modem1 = optional(object({
      redundant_mode    = optional(string)
      redundant_intf    = optional(string)
      default_sim       = optional(string)
      gps               = optional(string)
      sim1_pin          = optional(string)
      sim2_pin          = optional(string)
      preferred_carrier = optional(string)
      multiple_pdn      = optional(string)
      pdn1_dataplan     = optional(string)
      pdn2_dataplan     = optional(string)
      pdn3_dataplan     = optional(string)
      pdn4_dataplan     = optional(string)
      auto_switch = optional(object({
        disconnect           = optional(string)
        disconnect_threshold = optional(number)
        disconnect_period    = optional(number)
        signal               = optional(string)
        dataplan             = optional(string)
        switch_back          = optional(list(string), [])
        switch_back_time     = optional(string)
        switch_back_timer    = optional(number)
      }))
    }))
    modem2 = optional(object({
      redundant_mode    = optional(string)
      redundant_intf    = optional(string)
      default_sim       = optional(string)
      gps               = optional(string)
      sim1_pin          = optional(string)
      sim2_pin          = optional(string)
      preferred_carrier = optional(string)
      multiple_pdn      = optional(string)
      pdn1_dataplan     = optional(string)
      pdn2_dataplan     = optional(string)
      pdn3_dataplan     = optional(string)
      pdn4_dataplan     = optional(string)
      auto_switch = optional(object({
        disconnect           = optional(string)
        disconnect_threshold = optional(number)
        disconnect_period    = optional(number)
        signal               = optional(string)
        dataplan             = optional(string)
        switch_back          = optional(list(string), [])
        switch_back_time     = optional(string)
        switch_back_timer    = optional(number)
      }))
    }))
  })
  default = null

  validation {
    condition = alltrue([
      for m in [try(var.cellular.modem1, null), try(var.cellular.modem2, null)] :
      m == null ? true : contains(["sim1", "sim2", "carrier", "cost"], coalesce(m.default_sim, "sim1"))
    ])
    error_message = "cellular.modem*.default_sim must be sim1, sim2, carrier or cost."
  }

  validation {
    condition = alltrue([
      for m in [try(var.cellular.modem1, null), try(var.cellular.modem2, null)] :
      alltrue([for s in try(m.auto_switch.switch_back, []) : contains(["time", "timer"], s)])
    ])
    error_message = "cellular.modem*.auto_switch.switch_back entries must be time or timer."
  }
}

variable "sim_pin_codes" {
  description = "SIM PIN codes, at most 27 characters each, sent with the matching modem block when its `sim*_pin` is `enable`. Never read back: a change made on the device is not detected."
  type = object({
    modem1_sim1 = optional(string)
    modem1_sim2 = optional(string)
    modem2_sim1 = optional(string)
    modem2_sim2 = optional(string)
  })
  default   = {}
  nullable  = false
  sensitive = true

  validation {
    condition     = alltrue([for v in values(var.sim_pin_codes) : v == null ? true : length(v) <= 27])
    error_message = "sim_pin_codes entries must be at most 27 characters."
  }
}

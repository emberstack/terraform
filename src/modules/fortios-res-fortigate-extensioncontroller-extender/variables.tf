variable "update_if_exist" {
  description = "If true, an existing extender entry with the same name is updated in place instead of erroring on duplicate-mkey. FortiOS creates a `discovered` entry when an extender first calls in; use that entry's name to adopt it."
  type        = bool
  default     = true
}

variable "name" {
  description = "Name of the extender entry, at most 19 characters. This is the FortiOS mkey, distinct from `fosid` (the serial number)."
  type        = string

  validation {
    condition     = length(var.name) >= 1 && length(var.name) <= 19
    error_message = "name must be 1 to 19 characters."
  }
}

variable "fosid" {
  description = "Serial number of the FortiExtender, at most 19 characters (e.g. FX511FTQ00000000)."
  type        = string

  validation {
    condition     = length(var.fosid) >= 1 && length(var.fosid) <= 19
    error_message = "fosid must be 1 to 19 characters."
  }
}

variable "authorized" {
  description = "`enable` authorizes the extender, `disable` rejects it, `discovered` leaves it pending. Null leaves the FortiOS setting as it is."
  type        = string
  default     = null

  validation {
    condition     = var.authorized == null || contains(["discovered", "disable", "enable"], coalesce(var.authorized, "enable"))
    error_message = "authorized must be discovered, disable or enable."
  }
}

variable "ext_name" {
  description = "Friendly name pushed to the extender, at most 31 characters."
  type        = string
  default     = null

  validation {
    condition     = var.ext_name == null || length(coalesce(var.ext_name, "x")) <= 31
    error_message = "ext_name must be at most 31 characters."
  }
}

variable "description" {
  description = "Free-text description, at most 255 characters."
  type        = string
  default     = null

  validation {
    condition     = var.description == null || length(coalesce(var.description, "x")) <= 255
    error_message = "description must be at most 255 characters."
  }
}

variable "device_id" {
  description = "Device ID, 0 to 1026. Null lets FortiOS assign one."
  type        = number
  default     = null

  validation {
    condition     = var.device_id == null || (coalesce(var.device_id, 0) >= 0 && coalesce(var.device_id, 0) <= 1026)
    error_message = "device_id must be 0 to 1026."
  }
}

variable "extension_type" {
  description = "Extension mode: `wan-extension` or `lan-extension`. Must match the extension mode of `profile`."
  type        = string
  default     = null

  validation {
    condition     = var.extension_type == null || contains(["wan-extension", "lan-extension"], coalesce(var.extension_type, "wan-extension"))
    error_message = "extension_type must be wan-extension or lan-extension."
  }
}

variable "profile" {
  description = "Name of the extender profile the extender runs, at most 31 characters."
  type        = string
  default     = null

  validation {
    condition     = var.profile == null || length(coalesce(var.profile, "x")) <= 31
    error_message = "profile must be at most 31 characters."
  }
}

variable "override_allowaccess" {
  description = "`enable` uses this extender's `allowaccess` instead of the profile's. Null leaves the FortiOS setting as it is."
  type        = string
  default     = null

  validation {
    condition     = var.override_allowaccess == null || contains(["enable", "disable"], coalesce(var.override_allowaccess, "disable"))
    error_message = "override_allowaccess must be enable or disable."
  }
}

variable "allowaccess" {
  description = "Management protocols the extender accepts when `override_allowaccess` is `enable`: any of `ping`, `telnet`, `http`, `https`, `ssh`, `snmp`. Ignored otherwise."
  type        = list(string)
  default     = []
  nullable    = false

  validation {
    condition     = alltrue([for p in var.allowaccess : contains(["ping", "telnet", "http", "https", "ssh", "snmp"], p)])
    error_message = "allowaccess entries must be ping, telnet, http, https, ssh or snmp."
  }
}

variable "override_login_password_change" {
  description = "`enable` uses this extender's `login_password_change` instead of the profile's. Null leaves the FortiOS setting as it is."
  type        = string
  default     = null

  validation {
    condition     = var.override_login_password_change == null || contains(["enable", "disable"], coalesce(var.override_login_password_change, "disable"))
    error_message = "override_login_password_change must be enable or disable."
  }
}

variable "login_password_change" {
  description = "Extender admin password handling when overridden: `yes` sets `login_password`, `default` resets it to the factory default, `no` leaves it unchanged. Null leaves the FortiOS setting as it is."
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

variable "override_enforce_bandwidth" {
  description = "`enable` uses this extender's `enforce_bandwidth` and `bandwidth_limit` instead of the profile's. Null leaves the FortiOS setting as it is."
  type        = string
  default     = null

  validation {
    condition     = var.override_enforce_bandwidth == null || contains(["enable", "disable"], coalesce(var.override_enforce_bandwidth, "disable"))
    error_message = "override_enforce_bandwidth must be enable or disable."
  }
}

variable "enforce_bandwidth" {
  description = "`enable` caps throughput on the LAN-extension interface at `bandwidth_limit` when overridden. Null leaves the FortiOS setting as it is."
  type        = string
  default     = null

  validation {
    condition     = var.enforce_bandwidth == null || contains(["enable", "disable"], coalesce(var.enforce_bandwidth, "disable"))
    error_message = "enforce_bandwidth must be enable or disable."
  }
}

variable "bandwidth_limit" {
  description = "LAN-extension throughput cap in Mbps, 1 to 16776000. Null leaves the FortiOS setting as it is."
  type        = number
  default     = null

  validation {
    condition     = var.bandwidth_limit == null || (coalesce(var.bandwidth_limit, 1) >= 1 && coalesce(var.bandwidth_limit, 1) <= 16776000)
    error_message = "bandwidth_limit must be 1 to 16776000."
  }
}

variable "firmware_provision_latest" {
  description = "`once` upgrades the extender to the latest firmware one time; `disable` does not. Null leaves the FortiOS setting as it is."
  type        = string
  default     = null

  validation {
    condition     = var.firmware_provision_latest == null || contains(["disable", "once"], coalesce(var.firmware_provision_latest, "disable"))
    error_message = "firmware_provision_latest must be disable or once."
  }
}

variable "wan_extension" {
  description = <<-EOT
    WAN-extension bindings, for an extender with `extension_type` of
    `wan-extension`. `null` (the default) omits the block. Each field names a
    FortiGate interface of type `fext-wan`, at most 31 characters.
    - modem1_extension, modem2_extension: interface carrying the modem's traffic.
    - modem1_pdn1_interface..modem1_pdn4_interface,
      modem2_pdn1_interface..modem2_pdn4_interface: interface per PDN
      connection when the profile enables multiple PDNs.
  EOT
  type = object({
    modem1_extension      = optional(string)
    modem1_pdn1_interface = optional(string)
    modem1_pdn2_interface = optional(string)
    modem1_pdn3_interface = optional(string)
    modem1_pdn4_interface = optional(string)
    modem2_extension      = optional(string)
    modem2_pdn1_interface = optional(string)
    modem2_pdn2_interface = optional(string)
    modem2_pdn3_interface = optional(string)
    modem2_pdn4_interface = optional(string)
  })
  default = null

  validation {
    condition     = alltrue([for v in try(values(var.wan_extension), []) : v == null ? true : length(v) <= 31])
    error_message = "wan_extension fields must be at most 31 characters."
  }
}

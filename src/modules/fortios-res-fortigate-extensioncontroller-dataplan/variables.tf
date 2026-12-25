variable "name" {
  description = "Name of the data plan, at most 31 characters. This is the FortiOS mkey and the value an extender profile references in its cellular `dataplans` list or a modem's `pdn*_dataplan`."
  type        = string

  validation {
    condition     = length(var.name) >= 1 && length(var.name) <= 31
    error_message = "name must be 1 to 31 characters."
  }
}

variable "modem_id" {
  description = "Modem the plan applies to: `modem1`, `modem2` or `all`. Null leaves the FortiOS default (`all`)."
  type        = string
  default     = null

  validation {
    condition     = var.modem_id == null || contains(["modem1", "modem2", "all"], coalesce(var.modem_id, "all"))
    error_message = "modem_id must be modem1, modem2 or all."
  }
}

variable "type" {
  description = "How the plan matches a SIM: `carrier` (by `carrier` name), `slot` (by `slot`), `iccid` (by `iccid`) or `generic` (any SIM). Null leaves the FortiOS default (`generic`)."
  type        = string
  default     = null

  validation {
    condition     = var.type == null || contains(["carrier", "slot", "iccid", "generic"], coalesce(var.type, "generic"))
    error_message = "type must be carrier, slot, iccid or generic."
  }
}

variable "slot" {
  description = "SIM slot the plan matches when `type` is `slot`: `sim1` or `sim2`."
  type        = string
  default     = null

  validation {
    condition     = var.slot == null || contains(["sim1", "sim2"], coalesce(var.slot, "sim1"))
    error_message = "slot must be sim1 or sim2."
  }
}

variable "iccid" {
  description = "SIM ICCID the plan matches when `type` is `iccid`, at most 31 characters."
  type        = string
  default     = null

  validation {
    condition     = var.iccid == null || length(coalesce(var.iccid, "x")) <= 31
    error_message = "iccid must be at most 31 characters."
  }
}

variable "carrier" {
  description = "Carrier name the plan matches when `type` is `carrier`, at most 31 characters."
  type        = string
  default     = null

  validation {
    condition     = var.carrier == null || length(coalesce(var.carrier, "x")) <= 31
    error_message = "carrier must be at most 31 characters."
  }
}

variable "apn" {
  description = "Access point name the modem connects with, at most 63 characters."
  type        = string
  default     = null

  validation {
    condition     = var.apn == null || length(coalesce(var.apn, "x")) <= 63
    error_message = "apn must be at most 63 characters."
  }
}

variable "auth_type" {
  description = "APN authentication: `none`, `pap` or `chap`. Null leaves the FortiOS default (`none`)."
  type        = string
  default     = null

  validation {
    condition     = var.auth_type == null || contains(["none", "pap", "chap"], coalesce(var.auth_type, "none"))
    error_message = "auth_type must be none, pap or chap."
  }
}

variable "username" {
  description = "APN username when `auth_type` is `pap` or `chap`, at most 127 characters."
  type        = string
  default     = null

  validation {
    condition     = var.username == null || length(coalesce(var.username, "x")) <= 127
    error_message = "username must be at most 127 characters."
  }
}

variable "password" {
  description = "APN password when `auth_type` is `pap` or `chap`, at most 64 characters. Never read back: a change made on the device is not detected."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.password == null || length(coalesce(var.password, "x")) <= 64
    error_message = "password must be at most 64 characters."
  }
}

variable "pdn" {
  description = "PDN type: `ipv4-only`, `ipv6-only` or `ipv4-ipv6`. Null leaves the FortiOS default (`ipv4-only`)."
  type        = string
  default     = null

  validation {
    condition     = var.pdn == null || contains(["ipv4-only", "ipv6-only", "ipv4-ipv6"], coalesce(var.pdn, "ipv4-only"))
    error_message = "pdn must be ipv4-only, ipv6-only or ipv4-ipv6."
  }
}

variable "signal_threshold" {
  description = "Signal strength threshold, 50 to 100, read as negative dBm (50 means -50 dBm, 100 means -100 dBm). Null leaves the FortiOS default (100)."
  type        = number
  default     = null

  validation {
    condition     = var.signal_threshold == null || (coalesce(var.signal_threshold, 100) >= 50 && coalesce(var.signal_threshold, 100) <= 100)
    error_message = "signal_threshold must be 50 to 100."
  }
}

variable "signal_period" {
  description = "Signal monitoring period in seconds, 600 to 18000. Null leaves the FortiOS default (3600)."
  type        = number
  default     = null

  validation {
    condition     = var.signal_period == null || (coalesce(var.signal_period, 3600) >= 600 && coalesce(var.signal_period, 3600) <= 18000)
    error_message = "signal_period must be 600 to 18000."
  }
}

variable "capacity" {
  description = "Monthly data allowance in MB, 0 to 102400000. 0 means unlimited."
  type        = number
  default     = null

  validation {
    condition     = var.capacity == null || (coalesce(var.capacity, 0) >= 0 && coalesce(var.capacity, 0) <= 102400000)
    error_message = "capacity must be 0 to 102400000."
  }
}

variable "monthly_fee" {
  description = "Monthly fee, 0 to 1000000, in the local currency. Informational only."
  type        = number
  default     = null

  validation {
    condition     = var.monthly_fee == null || (coalesce(var.monthly_fee, 0) >= 0 && coalesce(var.monthly_fee, 0) <= 1000000)
    error_message = "monthly_fee must be 0 to 1000000."
  }
}

variable "billing_date" {
  description = "Day of the month the data counter resets, 1 to 31. Null leaves the FortiOS default (1)."
  type        = number
  default     = null

  validation {
    condition     = var.billing_date == null || (coalesce(var.billing_date, 1) >= 1 && coalesce(var.billing_date, 1) <= 31)
    error_message = "billing_date must be 1 to 31."
  }
}

variable "overage" {
  description = "`enable` turns on overage detection, which tracks usage beyond `capacity`. Null leaves the FortiOS default (`disable`)."
  type        = string
  default     = null

  validation {
    condition     = var.overage == null || contains(["enable", "disable"], coalesce(var.overage, "disable"))
    error_message = "overage must be enable or disable."
  }
}

variable "preferred_subnet" {
  description = "Preferred subnet mask length for the cellular address, 0 to 32. 0 lets the carrier decide."
  type        = number
  default     = null

  validation {
    condition     = var.preferred_subnet == null || (coalesce(var.preferred_subnet, 0) >= 0 && coalesce(var.preferred_subnet, 0) <= 32)
    error_message = "preferred_subnet must be 0 to 32."
  }
}

variable "private_network" {
  description = "`enable` marks the APN as a private network. Null leaves the FortiOS default (`disable`)."
  type        = string
  default     = null

  validation {
    condition     = var.private_network == null || contains(["enable", "disable"], coalesce(var.private_network, "disable"))
    error_message = "private_network must be enable or disable."
  }
}

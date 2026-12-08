variable "enabled" {
  description = "Whether Account Protection is on. While it is on, failed sign-ins of the account Terraform uses can lock Terraform out. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "untrusted_attempts" {
  description = "Failed sign-ins from an untrusted client (one that never signed in before) that lock the account out of it, 1 to 999. Null leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.untrusted_attempts == null ? true : var.untrusted_attempts >= 1 && var.untrusted_attempts <= 999 && floor(var.untrusted_attempts) == var.untrusted_attempts
    error_message = "untrusted_attempts must be a whole number from 1 to 999, or null."
  }
}

variable "untrusted_within_minutes" {
  description = "The window, in minutes, for `untrusted_attempts`, 1 to 999. Null leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.untrusted_within_minutes == null ? true : var.untrusted_within_minutes >= 1 && var.untrusted_within_minutes <= 999 && floor(var.untrusted_within_minutes) == var.untrusted_within_minutes
    error_message = "untrusted_within_minutes must be a whole number from 1 to 999, or null."
  }
}

variable "untrusted_lock_minutes" {
  description = "How long an untrusted client stays locked out, in minutes, 0 to 999. Null leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.untrusted_lock_minutes == null ? true : var.untrusted_lock_minutes >= 0 && var.untrusted_lock_minutes <= 999 && floor(var.untrusted_lock_minutes) == var.untrusted_lock_minutes
    error_message = "untrusted_lock_minutes must be a whole number from 0 to 999, or null."
  }
}

variable "trusted_attempts" {
  description = "Failed sign-ins from a trusted client (one that signed in before) that lock the account out of it, 1 to 999. Null leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.trusted_attempts == null ? true : var.trusted_attempts >= 1 && var.trusted_attempts <= 999 && floor(var.trusted_attempts) == var.trusted_attempts
    error_message = "trusted_attempts must be a whole number from 1 to 999, or null."
  }
}

variable "trusted_within_minutes" {
  description = "The window, in minutes, for `trusted_attempts`, 1 to 999. Null leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.trusted_within_minutes == null ? true : var.trusted_within_minutes >= 1 && var.trusted_within_minutes <= 999 && floor(var.trusted_within_minutes) == var.trusted_within_minutes
    error_message = "trusted_within_minutes must be a whole number from 1 to 999, or null."
  }
}

variable "trusted_lock_minutes" {
  description = "How long a trusted client stays locked out, in minutes, 0 to 999. Null leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.trusted_lock_minutes == null ? true : var.trusted_lock_minutes >= 0 && var.trusted_lock_minutes <= 999 && floor(var.trusted_lock_minutes) == var.trusted_lock_minutes
    error_message = "trusted_lock_minutes must be a whole number from 0 to 999, or null."
  }
}

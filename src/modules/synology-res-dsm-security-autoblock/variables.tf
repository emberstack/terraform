variable "enabled" {
  description = "Whether Auto Block is on. While it is on, failed sign-ins from the address Terraform connects from can block Terraform too; allow-list that address. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "attempts" {
  description = "How many failed sign-ins block an address, at least 1. DSM keeps it only while Auto Block is on, so setting it needs `enabled = true`. Null leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.attempts == null ? true : var.attempts >= 1 && floor(var.attempts) == var.attempts
    error_message = "attempts must be a whole number of at least 1, or null."
  }
}

variable "within_minutes" {
  description = "The window, in minutes, in which `attempts` failed sign-ins block an address, at least 1. Setting it needs `enabled = true`. Null leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.within_minutes == null ? true : var.within_minutes >= 1 && floor(var.within_minutes) == var.within_minutes
    error_message = "within_minutes must be a whole number of at least 1, or null."
  }
}

variable "expire_days" {
  description = "How many days a block lasts, 1 to 999; 0 keeps blocked addresses blocked until they are removed. Setting it needs `enabled = true`. Null leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.expire_days == null ? true : var.expire_days >= 0 && var.expire_days <= 999 && floor(var.expire_days) == var.expire_days
    error_message = "expire_days must be a whole number from 0 to 999, or null."
  }
}

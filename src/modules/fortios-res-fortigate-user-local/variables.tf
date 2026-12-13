variable "name" {
  description = "Name of the local user, at most 64 characters. User groups reference the user by this name. With a dial-up IPsec phase1 (`peertype = \"dialup\"`) it is also the IKE Local ID the client must send. Changing it replaces the user."
  type        = string
  nullable    = false

  validation {
    condition     = length(var.name) >= 1 && length(var.name) <= 64
    error_message = "name must be 1 to 64 characters."
  }
}

variable "passwd" {
  description = "The user's password, at most 128 characters. With a dial-up IPsec phase1 (`peertype = \"dialup\"`) it is also the user's pre-shared key, so use a long random value. FortiOS never returns it: a password changed on the device is not detected."
  type        = string
  sensitive   = true
  nullable    = false

  validation {
    condition     = length(var.passwd) >= 1 && length(var.passwd) <= 128
    error_message = "passwd must be 1 to 128 characters."
  }
}

variable "status" {
  description = "`enable` lets the user authenticate; `disable` keeps the user and its group memberships but blocks sign-in."
  type        = string
  default     = "enable"
  nullable    = false

  validation {
    condition     = contains(["enable", "disable"], var.status)
    error_message = "status must be enable or disable."
  }
}

variable "authtimeout" {
  description = "Authentication timeout for this user, in minutes (0-1440). 0 uses the user group's or the global `user setting` auth-timeout. `null` leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.authtimeout == null || (var.authtimeout >= 0 && var.authtimeout <= 1440)
    error_message = "authtimeout must be between 0 and 1440."
  }
}

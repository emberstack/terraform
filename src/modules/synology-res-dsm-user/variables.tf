variable "name" {
  description = "User name, such as `backup-agent`. Changing it is refused: replacing a user would drop every permission that names it."
  type        = string
  nullable    = false

  validation {
    condition     = length(trimspace(var.name)) > 0
    error_message = "name must not be empty."
  }
}

variable "description" {
  description = "Description."
  type        = string
  default     = ""
  nullable    = false
}

variable "email" {
  description = "Email address. Empty for none."
  type        = string
  default     = ""
  nullable    = false
}

variable "password" {
  description = "The user's password. Ephemeral and write-only: never stored in plan or state. Sent on create and whenever `password_version` changes."
  type        = string
  sensitive   = true
  ephemeral   = true
  nullable    = false
}

variable "password_version" {
  description = "Version of `password`. Change it to send the password again, such as after rotating it; a number derived from the secret's version works."
  type        = number
  nullable    = false
}

variable "deletion_protection" {
  description = "While true, Terraform refuses to delete the user, a destroy included. Set it to false and apply before deleting one."
  type        = bool
  default     = true
  nullable    = false
}

variable "cannot_change_password" {
  description = "Bar the user from changing their own password, which a service account's password in a vault needs. Null leaves DSM's value as it is."
  type        = bool
  default     = null
}

variable "disabled" {
  description = "Disable the account so it cannot sign in; clears `expiration_date`. Null leaves DSM's value as it is."
  type        = bool
  default     = null

  validation {
    condition     = !(var.disabled == true && var.expiration_date != null && var.expiration_date != "")
    error_message = "disabled = true cannot be combined with an expiration_date."
  }
}

variable "expiration_date" {
  description = "Date the account expires, as `YYYY-MM-DD`; empty for none. Null leaves DSM's value as it is."
  type        = string
  default     = null

  validation {
    condition     = var.expiration_date == null || var.expiration_date == "" || can(regex("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", coalesce(var.expiration_date, "x")))
    error_message = "expiration_date must be YYYY-MM-DD or empty."
  }
}

variable "password_never_expires" {
  description = "Exempt the password from DSM's password expiry. DSM keeps it true while password expiry is off, so false is refused then. Null leaves DSM's value as it is."
  type        = bool
  default     = null
}

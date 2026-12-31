variable "share" {
  description = "Shared folder name, such as the `name` output of `synology-res-dsm-share`."
  type        = string
  nullable    = false
}

variable "users" {
  description = "Local users with an explicit permission, by name: `read_only`, `read_write` or `deny`. Any other user gets only what its groups grant."
  type        = map(string)
  default     = {}
  nullable    = false

  validation {
    condition     = alltrue([for permission in values(var.users) : contains(["read_only", "read_write", "deny"], permission)])
    error_message = "users values must be read_only, read_write or deny."
  }
}

variable "groups" {
  description = "Local groups with an explicit permission, by name: `read_only`, `read_write` or `deny`. Leaving out `administrators` removes the read-write DSM gives it on a new shared folder."
  type        = map(string)
  nullable    = false

  validation {
    condition     = alltrue([for permission in values(var.groups) : contains(["read_only", "read_write", "deny"], permission)])
    error_message = "groups values must be read_only, read_write or deny."
  }
}

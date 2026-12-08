variable "accounts_enabled" {
  description = "Whether rsync accounts (passwords for rsync only) are used instead of DSM passwords. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "enabled" {
  description = "Whether the rsync service runs. Null leaves it unmanaged."
  type        = bool
  default     = null
}

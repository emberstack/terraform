variable "apply_default_umask" {
  description = "Whether DSM's default UNIX permission mask applies to new files. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "enabled" {
  description = "Whether the AFP service runs. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "quick_disconnect" {
  description = "Whether AFP connections are closed at once when a client goes away. Null leaves it unmanaged."
  type        = bool
  default     = null
}

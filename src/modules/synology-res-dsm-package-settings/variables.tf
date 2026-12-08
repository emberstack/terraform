variable "auto_update" {
  description = "Package Center's automatic-update policy: `off`, `important` (important versions only, which fix critical bugs or security vulnerabilities) or `all` (every package to its latest version). DSM's per-package `custom` policy can be read but not configured; setting another policy replaces it. Null leaves it unmanaged."
  type        = string
  default     = null

  validation {
    condition     = var.auto_update == null ? true : contains(["off", "important", "all"], var.auto_update)
    error_message = "auto_update must be off, important or all, or null. DSM's custom policy cannot be configured."
  }
}

variable "notify_on_desktop" {
  description = "Whether DSM shows Package Center's notifications, such as available updates, on the desktop. Null leaves it unmanaged."
  type        = bool
  default     = null
}

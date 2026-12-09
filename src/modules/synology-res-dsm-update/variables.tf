variable "auto_update" {
  description = "What DSM does when a DSM update is available: `important` installs important updates (security and critical fixes) automatically, `latest` installs the latest updates automatically, and `notify` only notifies. An automatic policy lets DSM download, install and restart by itself at the scheduled time; the resource itself never installs anything. Null leaves it unmanaged."
  type        = string
  default     = null

  validation {
    condition     = var.auto_update == null ? true : contains(["important", "latest", "notify"], var.auto_update)
    error_message = "auto_update must be important, latest or notify, or null."
  }
}

variable "schedule_days" {
  description = "The days DSM installs updates on, 0 (Sunday) to 6 (Saturday), at least one. DSM keeps the schedule under `notify` too. Null leaves it unmanaged."
  type        = set(number)
  default     = null

  validation {
    condition     = var.schedule_days == null ? true : length(var.schedule_days) > 0 && alltrue([for d in var.schedule_days : d >= 0 && d <= 6 && floor(d) == d])
    error_message = "schedule_days needs at least one whole day from 0 (Sunday) to 6 (Saturday), or null."
  }
}

variable "schedule_hour" {
  description = "The hour DSM installs updates at, 0 to 23, in DSM's time zone. Null leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.schedule_hour == null ? true : var.schedule_hour >= 0 && var.schedule_hour <= 23 && floor(var.schedule_hour) == var.schedule_hour
    error_message = "schedule_hour must be a whole hour from 0 to 23, or null."
  }
}

variable "schedule_minute" {
  description = "The minute DSM installs updates at, 0 to 59. Null leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.schedule_minute == null ? true : var.schedule_minute >= 0 && var.schedule_minute <= 59 && floor(var.schedule_minute) == var.schedule_minute
    error_message = "schedule_minute must be a whole minute from 0 to 59, or null."
  }
}

variable "enabled" {
  description = "Whether DSM scrubs on the schedule. Turning it on needs `interval_months` and `start_time` unless DSM has them already; turning it off makes DSM clear them. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "interval_months" {
  description = "Months between runs: 1, 3, 6 or 12. A change restarts the schedule from `start_time`. Null leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.interval_months == null ? true : contains([1, 3, 6, 12], var.interval_months)
    error_message = "interval_months must be 1, 3, 6 or 12, or null."
  }
}

variable "start_time" {
  description = "When the schedule starts counting, as an RFC 3339 time such as `2027-01-03T01:00:00+02:00`; runs repeat every `interval_months` from it. A change restarts the schedule, and a time already past may start a scrub at the next hour the run window allows, so set one ahead. Null leaves it unmanaged."
  type        = string
  default     = null

  validation {
    condition     = var.start_time == null ? true : can(timeadd(var.start_time, "0s"))
    error_message = "start_time must be an RFC 3339 time, such as 2027-01-03T01:00:00Z, or null."
  }
}

variable "limit_run_time" {
  description = "Whether scrubbing runs only in the hours of `run_window`, pausing outside them. False lets it run until done. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "run_window" {
  description = "Hours scrubbing may run in while `limit_run_time` is true, keyed by lowercase day name (`sunday` to `saturday`), each a set of hours 0-23 in DSM's time zone. A day left out has no hours; a listed day needs at least one. Null leaves it unmanaged."
  type        = map(set(number))
  default     = null

  validation {
    condition = var.run_window == null ? true : alltrue([
      for day, hours in var.run_window :
      contains(["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"], day) &&
      length(hours) > 0 &&
      alltrue([for h in hours : h >= 0 && h <= 23 && floor(h) == h])
    ])
    error_message = "run_window keys must be lowercase day names, each with at least one whole hour from 0 to 23."
  }
}

variable "spaces" {
  description = "Storage spaces scrubbed on the schedule, in run order, by their `space_path` (see the `available_spaces` output), such as `/dev/vg1`. A change restarts the schedule. Null keeps DSM's list and order as they are."
  type        = list(string)
  default     = null
}

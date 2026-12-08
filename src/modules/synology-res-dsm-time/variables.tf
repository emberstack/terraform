variable "ntp_server" {
  description = "The NTP server DSM sets its clock from, a host name or an address such as `pool.ntp.org`. DSM keeps one server, and configuring it switches a DSM that keeps time by hand to NTP. Null leaves it unmanaged."
  type        = string
  default     = null

  validation {
    condition     = var.ntp_server == null ? true : length(trimspace(var.ntp_server)) > 0
    error_message = "ntp_server must not be empty, or null to leave it unmanaged."
  }
}

variable "timezone" {
  description = "The time zone, as DSM names it, such as `Athens`: one of the `name`s the `synology_time_zones` data source lists. A change shifts every schedule on the DSM. Null leaves it unmanaged."
  type        = string
  default     = null
}

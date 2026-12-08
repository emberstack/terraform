variable "ascii_mode" {
  description = "Whether ASCII transfer mode is supported. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "bandwidth_limit_enabled" {
  description = "Whether `max_upload_rate` and `max_download_rate` apply. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "custom_passive_ports" {
  description = "Whether passive connections use `passive_port_min` to `passive_port_max` instead of DSM's default range. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "enabled" {
  description = "Whether plain FTP runs. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "external_ip" {
  description = "The address DSM reports in passive mode while `external_ip_enabled` is true: an IPv4 address, `default` for the WAN address DSM detects, or an HA interface such as `ha0`. Empty while DSM has none; DSM refuses to set it empty, so turn `external_ip_enabled` off instead. Null leaves it unmanaged."
  type        = string
  default     = null
}

variable "external_ip_enabled" {
  description = "Whether DSM answers PASV with `external_ip` instead of its own address. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "ftps_enabled" {
  description = "Whether FTPS (FTP over TLS) runs. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "fxp" {
  description = "Whether FXP (server-to-server transfers) is allowed. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "idle_timeout" {
  description = "Seconds an idle connection stays open, 1 to 7200. Null leaves it unmanaged."
  type        = number
  default     = null
}

variable "max_connections_per_ip" {
  description = "The most connections one client address may open, 2 to 10; 0 for no limit. Null leaves it unmanaged."
  type        = number
  default     = null
}

variable "max_download_rate" {
  description = "The download limit per connection, in KB/s; 0 for none. Null leaves it unmanaged."
  type        = number
  default     = null
}

variable "max_upload_rate" {
  description = "The upload limit per connection, in KB/s; 0 for none. Null leaves it unmanaged."
  type        = number
  default     = null
}

variable "modify_time_standard" {
  description = "The time zone of file times DSM reports (MDTM). One of `utc`, `local`. Null leaves it unmanaged."
  type        = string
  default     = null
}

variable "passive_port_max" {
  description = "The last passive port, not below `passive_port_min`. Null leaves it unmanaged."
  type        = number
  default     = null
}

variable "passive_port_min" {
  description = "The first passive port. Set with `passive_port_max`; DSM keeps the range also while `custom_passive_ports` is false. Null leaves it unmanaged."
  type        = number
  default     = null
}

variable "port" {
  description = "The FTP control port, 1 to 65535; not DSM's web ports, nor inside the passive range. Null leaves it unmanaged."
  type        = number
  default     = null
}

variable "utf8_mode" {
  description = "UTF-8 file names: off, negotiated with the client, or forced. One of `disabled`, `auto`, `forced`. Null leaves it unmanaged."
  type        = string
  default     = null
}

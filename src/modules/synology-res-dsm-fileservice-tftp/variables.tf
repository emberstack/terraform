variable "allowed_clients_end" {
  description = "The last IPv4 address allowed to connect. Null leaves it unmanaged."
  type        = string
  default     = null
}

variable "allowed_clients_start" {
  description = "The first IPv4 address allowed to connect; `0.0.0.0` with `255.255.255.255` as the end allows every client. Null leaves it unmanaged."
  type        = string
  default     = null
}

variable "enabled" {
  description = "Whether the TFTP service runs. DSM needs `root_folder` to turn it on. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "log_enabled" {
  description = "Whether the TFTP service logs transfers. DSM's own page sets it together with `synology_fileservice_transfer_log`'s `tftp`; they are separate settings in DSM. Null leaves it unmanaged."
  type        = bool
  default     = null
}

variable "permission" {
  description = "What TFTP clients may do. One of `read_only`, `read_write`. Null leaves it unmanaged."
  type        = string
  default     = null
}

variable "root_folder" {
  description = "The folder TFTP clients see, as a NAS path such as `/share/tftp`; it must exist. Empty while DSM has none. Null leaves it unmanaged."
  type        = string
  default     = null
}

variable "timeout" {
  description = "Seconds DSM waits for a client before resending, 1 to 255. Null leaves it unmanaged."
  type        = number
  default     = null
}

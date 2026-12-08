variable "enabled" {
  description = "Whether DSM serves time to other devices over NTP (UDP port 123). Null leaves it unmanaged."
  type        = bool
  default     = null
}

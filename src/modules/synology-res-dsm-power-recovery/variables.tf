variable "restore_power" {
  description = "Whether DSM starts again by itself when power returns after a power failure. Wake-on-LAN is not managed. Null leaves it unmanaged."
  type        = bool
  default     = null
}

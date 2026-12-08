variable "hostname" {
  description = "Host name or IP address DSM puts in the links it generates, such as sharing links and notification e-mails, up to 255 characters. An empty string clears it. Null leaves it unmanaged."
  type        = string
  default     = null

  validation {
    condition     = var.hostname == null ? true : length(var.hostname) <= 255
    error_message = "hostname must be at most 255 characters, or null."
  }
}

variable "http_port" {
  description = "HTTP port in the links DSM generates, 1-65535; 0 clears it. It opens no port and changes no port DSM listens on. Null leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.http_port == null ? true : var.http_port >= 0 && var.http_port <= 65535 && floor(var.http_port) == var.http_port
    error_message = "http_port must be a whole number from 0 to 65535, or null."
  }
}

variable "https_port" {
  description = "HTTPS port in the links DSM generates, 1-65535 and different from `http_port`; 0 clears it. It opens no port and changes no port DSM listens on. Null leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.https_port == null ? true : var.https_port >= 0 && var.https_port <= 65535 && floor(var.https_port) == var.https_port
    error_message = "https_port must be a whole number from 0 to 65535, or null."
  }

  validation {
    condition     = var.https_port == null || var.http_port == null ? true : var.https_port == 0 || var.https_port != var.http_port
    error_message = "https_port must differ from http_port."
  }
}

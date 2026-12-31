variable "description" {
  description = "The rule's name in DSM (Reverse Proxy Name). DSM does not need it to be unique."
  type        = string

  validation {
    condition     = trimspace(var.description) != ""
    error_message = "description must not be empty."
  }
}

variable "source_protocol" {
  description = "Protocol DSM answers with: `http` or `https`."
  type        = string

  validation {
    condition     = contains(["http", "https"], var.source_protocol)
    error_message = "source_protocol must be http or https."
  }
}

variable "source_hostname" {
  description = "Host name the rule answers for, such as `app.example.com`, or `*.example.com` for every name below a domain. Null answers every host, which DSM allows only on a port other than 80 and 443."
  type        = string
  default     = null

  validation {
    condition     = var.source_hostname == null ? true : trimspace(var.source_hostname) != ""
    error_message = "source_hostname must not be empty; leave it null to answer every host."
  }

  validation {
    condition     = var.source_hostname != null || !contains([80, 443], var.source_port)
    error_message = "A rule on port 80 or 443 needs a source_hostname."
  }
}

variable "source_port" {
  description = "Port DSM answers on, 1 to 65535. DSM keeps protocol, host name and port unique among its rules."
  type        = number

  validation {
    condition     = var.source_port >= 1 && var.source_port <= 65535 && floor(var.source_port) == var.source_port
    error_message = "source_port must be a whole number from 1 to 65535."
  }
}

variable "destination_protocol" {
  description = "Protocol DSM speaks to the destination: `http` or `https`."
  type        = string

  validation {
    condition     = contains(["http", "https"], var.destination_protocol)
    error_message = "destination_protocol must be http or https."
  }
}

variable "destination_hostname" {
  description = "Host name or IP address DSM forwards requests to. `localhost` is the NAS itself."
  type        = string
  default     = "localhost"
  nullable    = false

  validation {
    condition     = trimspace(var.destination_hostname) != ""
    error_message = "destination_hostname must not be empty."
  }
}

variable "destination_port" {
  description = "Port DSM forwards requests to, 1 to 65535."
  type        = number

  validation {
    condition     = var.destination_port >= 1 && var.destination_port <= 65535 && floor(var.destination_port) == var.destination_port
    error_message = "destination_port must be a whole number from 1 to 65535."
  }
}

variable "hsts" {
  description = "Send HTTP Strict Transport Security to clients."
  type        = bool
  default     = false
  nullable    = false
}

variable "access_control_profile_id" {
  description = "ID of the access control profile that decides which clients may use the rule. Null allows every client."
  type        = string
  default     = null
}

variable "custom_headers" {
  description = <<-EOT
    Headers DSM sets on the requests it forwards, in order. Values are kept in
    state and shown in plans.

    - `name` — header name; names must differ, compared without case.
    - `value` — header value; nginx variables such as `$remote_addr` are
      expanded.

    For WebSocket, set `Upgrade` to `$http_upgrade` and `Connection` to
    `$connection_upgrade`.
  EOT
  type = list(object({
    name  = string
    value = string
  }))
  default  = []
  nullable = false

  validation {
    condition     = alltrue([for header in var.custom_headers : trimspace(header.name) != ""])
    error_message = "Each custom header needs a name."
  }

  validation {
    condition     = length(distinct([for header in var.custom_headers : lower(header.name)])) == length(var.custom_headers)
    error_message = "Custom header names must differ, compared without case."
  }
}

variable "connect_timeout" {
  description = "Connect timeout towards the destination, in seconds, 1 to 86400."
  type        = number
  default     = 60
  nullable    = false

  validation {
    condition     = var.connect_timeout >= 1 && var.connect_timeout <= 86400 && floor(var.connect_timeout) == var.connect_timeout
    error_message = "connect_timeout must be a whole number of seconds from 1 to 86400."
  }
}

variable "read_timeout" {
  description = "Read timeout towards the destination, in seconds, 1 to 86400."
  type        = number
  default     = 60
  nullable    = false

  validation {
    condition     = var.read_timeout >= 1 && var.read_timeout <= 86400 && floor(var.read_timeout) == var.read_timeout
    error_message = "read_timeout must be a whole number of seconds from 1 to 86400."
  }
}

variable "send_timeout" {
  description = "Send timeout towards the destination, in seconds, 1 to 86400."
  type        = number
  default     = 60
  nullable    = false

  validation {
    condition     = var.send_timeout >= 1 && var.send_timeout <= 86400 && floor(var.send_timeout) == var.send_timeout
    error_message = "send_timeout must be a whole number of seconds from 1 to 86400."
  }
}

variable "http_version" {
  description = "HTTP version DSM speaks to the destination: `1.0` or `1.1`."
  type        = string
  default     = "1.1"
  nullable    = false

  validation {
    condition     = contains(["1.0", "1.1"], var.http_version)
    error_message = "http_version must be 1.0 or 1.1."
  }
}

variable "use_destination_error_pages" {
  description = "Show clients the destination's own error pages; false shows DSM's."
  type        = bool
  default     = true
  nullable    = false
}

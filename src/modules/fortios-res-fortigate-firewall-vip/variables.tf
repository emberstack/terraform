variable "name" {
  description = "VIP name, at most 79 characters. Policies reference it as a destination address."
  type        = string
  nullable    = false

  validation {
    condition     = length(var.name) >= 1 && length(var.name) <= 79
    error_message = "name must be 1 to 79 characters."
  }
}

variable "type" {
  description = "VIP type, e.g. `static-nat` or `server-load-balance`. `null` leaves it unmanaged; FortiOS defaults to `static-nat`. A `server-load-balance` VIP is a virtual server: it balances across `realservers` instead of mapping to `mappedip`."
  type        = string
  default     = null
}

variable "extip" {
  description = "External address or range traffic is sent to, e.g. `198.51.100.201` or `198.51.100.201-198.51.100.202`."
  type        = string
  nullable    = false
}

variable "mappedip" {
  description = "Internal addresses or ranges the external address maps to. Each entry becomes one `mappedip` block. Required unless `type` is `server-load-balance`, which maps to `realservers` instead."
  type        = list(string)
  default     = []
  nullable    = false

  validation {
    condition     = var.type == "server-load-balance" || length(var.mappedip) >= 1
    error_message = "mappedip must have at least one entry unless type is server-load-balance."
  }
}

variable "extintf" {
  description = "Interface the VIP listens on, or `any`. `null` leaves it unmanaged."
  type        = string
  default     = null
}

variable "portforward" {
  description = "Translate ports as well as addresses, using `protocol`, `extport` and `mappedport`. `enable` or `disable`; `null` leaves it unmanaged."
  type        = string
  default     = null

  validation {
    condition     = var.portforward == null || contains(["enable", "disable"], var.portforward)
    error_message = "portforward must be enable or disable."
  }
}

variable "protocol" {
  description = "Protocol whose ports are forwarded when `portforward` is enabled, e.g. `tcp` or `udp`. `null` leaves it unmanaged."
  type        = string
  default     = null
}

variable "extport" {
  description = "External port or range, as FortiOS takes it (e.g. `443` or `1000-1010`). `null` leaves it unmanaged."
  type        = string
  default     = null
}

variable "mappedport" {
  description = "Internal port or range the external port maps to. `null` leaves it unmanaged."
  type        = string
  default     = null
}

variable "service" {
  description = "Firewall services that select the forwarded ports, e.g. `[\"SSH\"]`, as an alternative to `extport`: names of custom services or service groups. Each entry becomes one `service` block. Empty leaves none."
  type        = list(string)
  default     = []
  nullable    = false

  validation {
    condition     = length(distinct(var.service)) == length(var.service)
    error_message = "service must not repeat a name."
  }
}

variable "server_type" {
  description = "Protocol a `server-load-balance` VIP balances, e.g. `tcp`, `http` or `https`. `null` leaves it unmanaged."
  type        = string
  default     = null
}

variable "ldb_method" {
  description = "How a `server-load-balance` VIP picks a real server, e.g. `static`, `round-robin`, `weighted` or `first-alive`. `null` leaves it unmanaged."
  type        = string
  default     = null
}

variable "realservers" {
  description = <<-EOT
    Real servers a `server-load-balance` VIP balances across, emitted as
    `realservers` blocks in list order. FortiOS holds the table in `id` order,
    so the list must ascend by `id`. Empty leaves none.

    - `id` — real server identifier, unique within this VIP.
    - `ip` — the real server's address, e.g. `192.0.2.11`.
    - `port` — port on the real server; `null` leaves it unmanaged.
    - `weight` — share of new sessions under the `weighted` method; `null` leaves it unmanaged.
  EOT
  type = list(object({
    id     = number
    ip     = string
    port   = optional(number)
    weight = optional(number)
  }))
  default  = []
  nullable = false

  validation {
    condition     = alltrue([for i in range(1, length(var.realservers)) : var.realservers[i].id > var.realservers[i - 1].id])
    error_message = "realservers must ascend by id, with no repeats."
  }
}

variable "monitor" {
  description = "Health-check monitors (`firewall ldb-monitor` names) a `server-load-balance` VIP probes its real servers with. Each entry becomes one `monitor` block. Empty leaves none."
  type        = list(string)
  default     = []
  nullable    = false

  validation {
    condition     = length(distinct(var.monitor)) == length(var.monitor)
    error_message = "monitor must not repeat a name."
  }
}

variable "arp_reply" {
  description = "Answer ARP requests for the external address. `enable` or `disable`; `null` leaves it unmanaged."
  type        = string
  default     = null

  validation {
    condition     = var.arp_reply == null || contains(["enable", "disable"], var.arp_reply)
    error_message = "arp_reply must be enable or disable."
  }
}

variable "color" {
  description = "GUI colour index (`0` = default palette entry). `null` leaves it unmanaged."
  type        = number
  default     = null
}

variable "comment" {
  description = "Free-text comment, at most 255 characters. `null` leaves it unmanaged."
  type        = string
  default     = null

  validation {
    condition     = var.comment == null || length(var.comment) <= 255
    error_message = "comment must be at most 255 characters."
  }
}

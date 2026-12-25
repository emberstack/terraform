variable "name" {
  description = "The zone's domain name, such as `home.example.com`, without a trailing dot. Changing it replaces the zone."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\\.)+[a-z][a-z0-9-]{0,61}[a-z0-9]$", var.name)) && length(var.name) <= 253
    error_message = "name must be a lowercase fully qualified domain name without a trailing dot."
  }
}

variable "type" {
  description = "Zone type: `Primary`, or `Forwarder` for a conditional forwarder zone. Changing it replaces the zone."
  type        = string
  default     = "Primary"
  nullable    = false

  validation {
    condition     = contains(["Primary", "Forwarder"], var.type)
    error_message = "type must be Primary or Forwarder."
  }
}

variable "catalog_zone" {
  description = "Catalog zone the zone joins as a member, such as a cluster's `cluster-catalog.<domain>`, so that every node slaving the catalog serves it. `null` joins none."
  type        = string
  default     = null
}

variable "forwarders" {
  description = "Forward targets of a `Forwarder` zone, keyed by a stable name; names the zone does not hold are sent to them. `address` uses Technitium's name-server syntax: `this-server` (Technitium resolves them itself), an IP address, `host:853 (ip)` for DNS-over-TLS, or a DNS-over-HTTPS URL. `protocol` is `Udp`, `Tcp`, `Tls`, `Https` or `Quic`; lower `priority` is tried first, and it defaults to 0 as Technitium's does."
  type = map(object({
    address  = string
    protocol = optional(string, "Udp")
    priority = optional(number, 0)
  }))
  default  = {}
  nullable = false

  validation {
    condition     = alltrue([for f in values(var.forwarders) : contains(["Udp", "Tcp", "Tls", "Https", "Quic"], f.protocol)])
    error_message = "forwarders protocol must be Udp, Tcp, Tls, Https or Quic."
  }

  validation {
    condition     = length(var.forwarders) == 0 || var.type == "Forwarder"
    error_message = "forwarders apply to Forwarder zones only."
  }
}

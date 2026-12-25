variable "primary" {
  description = "IP address of the primary DNS server the FortiGate resolves against."
  type        = string
}

variable "secondary" {
  description = "IP address of the secondary DNS server. Empty leaves only the primary configured."
  type        = string
  default     = ""
}

variable "protocol" {
  description = "Transport used for outbound DNS queries. One of `cleartext`, `dot` (DNS over TLS) or `doh` (DNS over HTTPS)."
  type        = string
  default     = "cleartext"
}

variable "ssl_certificate" {
  description = "Name of the local certificate used to validate the server when `protocol` is `dot` or `doh`. Ignored for `cleartext`."
  type        = string
  default     = "Fortinet_Factory"
}

# Legacy predecessor of `protocol`; modern FortiOS never stores it, so sending a
# value perpetually diffs. Null omits it — set `protocol` instead.
variable "dns_over_tls" {
  description = "Legacy DNS-over-TLS toggle (`enable`, `disable` or `enforce`), superseded by `protocol`. Leave `null` so the attribute is not sent — modern FortiOS does not store it and any value causes a perpetual diff."
  type        = string
  default     = null
}

variable "server_select_method" {
  description = "How the FortiGate chooses between `primary` and `secondary`: `least-rtt` (FortiOS's default) queries whichever answers fastest, `failover` uses `secondary` only while `primary` does not answer. Use `failover` when the two servers return different answers, such as an internal resolver and a public one. `null` leaves it unmanaged."
  type        = string
  default     = null

  validation {
    condition     = var.server_select_method == null || contains(["least-rtt", "failover"], var.server_select_method)
    error_message = "server_select_method must be least-rtt or failover."
  }
}

variable "interface_select_method" {
  description = "How the FortiGate picks the outgoing interface for its own DNS queries: `auto` follows the routing table, `sdwan` follows the SD-WAN rules, `specify` uses `interface`. `null` leaves it unmanaged."
  type        = string
  default     = null

  validation {
    condition     = var.interface_select_method == null || contains(["auto", "sdwan", "specify"], var.interface_select_method)
    error_message = "interface_select_method must be auto, sdwan or specify."
  }
}

variable "interface" {
  description = "Outgoing interface for DNS queries. Set it when, and only when, `interface_select_method` is `specify`."
  type        = string
  default     = null

  validation {
    condition     = (var.interface != null) == (var.interface_select_method == "specify")
    error_message = "interface must be set when, and only when, interface_select_method is specify."
  }
}

variable "domains" {
  description = "Local domain search suffixes appended to unqualified lookups. Each entry becomes one `domain` block on the resource; empty list configures none."
  type        = list(string)
  default     = []
}

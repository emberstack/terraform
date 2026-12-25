variable "zone" {
  description = "The zone the records belong to, such as `home.example.com`, without a trailing dot. It must already exist."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\\.)+[a-z][a-z0-9-]{0,61}[a-z0-9]$", var.zone)) && length(var.zone) <= 253
    error_message = "zone must be a lowercase fully qualified domain name without a trailing dot."
  }
}

variable "records" {
  description = "Records, keyed by a stable name. `name` is relative to the zone (`@` for its apex); `type` is `A`, `AAAA`, `CNAME`, `MX`, `TXT`, `SRV`, `PTR`, `NS` or `CAA`; `priority` applies to MX and SRV, `weight` and `port` to SRV. A zone's forward targets (FWD) belong to technitium-res-dns-zone."
  type = map(object({
    name     = string
    type     = string
    value    = string
    ttl      = optional(number, 3600)
    priority = optional(number)
    weight   = optional(number)
    port     = optional(number)
    comments = optional(string)
  }))
  nullable = false

  validation {
    condition     = alltrue([for r in values(var.records) : contains(["A", "AAAA", "CNAME", "MX", "TXT", "SRV", "PTR", "NS", "CAA"], r.type)])
    error_message = "records types must be A, AAAA, CNAME, MX, TXT, SRV, PTR, NS or CAA."
  }

  validation {
    condition     = alltrue([for r in values(var.records) : r.name == "@" || can(regex("^[a-z0-9_*]([a-z0-9_-]*[a-z0-9])?(\\.[a-z0-9_]([a-z0-9_-]*[a-z0-9])?)*$", r.name))])
    error_message = "records names must be relative to the zone (lowercase labels, no trailing dot), or @ for the apex."
  }
}

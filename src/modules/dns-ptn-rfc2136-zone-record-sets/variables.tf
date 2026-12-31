variable "zone" {
  description = "The zone the record sets belong to, such as `home.example.com`, without a trailing dot. It must already exist on the server, and the server must accept updates to it from the provider's key."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\\.)+[a-z][a-z0-9-]{0,61}[a-z0-9]$", var.zone)) && length(var.zone) <= 253
    error_message = "zone must be a lowercase fully qualified domain name without a trailing dot."
  }
}

variable "record_sets" {
  description = "Record sets, keyed by a stable name. Each entry is every value the server holds for one name and type: values another writer adds there are removed on the next apply, and removing the entry deletes them all. `name` is relative to the zone (`@` for its apex); `type` is `A`, `AAAA`, `CNAME` or `TXT`. A CNAME takes exactly one value, a fully qualified name whose trailing dot is optional, and shares its name with no other set. TXT values are given without the surrounding quotes."
  type = map(object({
    name   = string
    type   = string
    values = set(string)
    ttl    = optional(number, 3600)
  }))
  nullable = false

  validation {
    condition     = alltrue([for s in values(var.record_sets) : contains(["A", "AAAA", "CNAME", "TXT"], s.type)])
    error_message = "record_sets types must be A, AAAA, CNAME or TXT."
  }

  validation {
    condition     = alltrue([for s in values(var.record_sets) : s.name == "@" || can(regex("^[a-z0-9_*]([a-z0-9_-]*[a-z0-9])?(\\.[a-z0-9_]([a-z0-9_-]*[a-z0-9])?)*$", s.name))])
    error_message = "record_sets names must be relative to the zone (lowercase labels, no trailing dot), or @ for the apex."
  }

  validation {
    condition     = length(distinct([for s in values(var.record_sets) : "${s.name} ${s.type}"])) == length(var.record_sets)
    error_message = "record_sets must hold one entry per name and type: put every value of a name and type in the same entry."
  }

  validation {
    condition     = alltrue([for s in values(var.record_sets) : length(s.values) > 0])
    error_message = "record_sets entries need at least one value: remove the entry to delete the record set."
  }

  validation {
    condition     = alltrue([for s in values(var.record_sets) : s.ttl >= 0 && s.ttl <= 2147483647 && floor(s.ttl) == s.ttl])
    error_message = "record_sets ttl must be a whole number of seconds from 0 to 2147483647."
  }

  validation {
    condition = alltrue(flatten([
      for s in values(var.record_sets) : [for v in s.values : can(regex("^[0-9.]+$", v)) && can(cidrhost("${v}/32", 0))] if s.type == "A"
    ]))
    error_message = "record_sets values of an A set must be IPv4 addresses."
  }

  validation {
    condition = alltrue(flatten([
      for s in values(var.record_sets) : [for v in s.values : can(regex(":", v)) && can(cidrhost("${v}/128", 0))] if s.type == "AAAA"
    ]))
    error_message = "record_sets values of an AAAA set must be IPv6 addresses."
  }

  validation {
    condition = alltrue([
      for s in values(var.record_sets) : s.name != "@" && length(s.values) == 1 && alltrue([
        for v in s.values : can(regex("^([a-z0-9_]([a-z0-9_-]{0,61}[a-z0-9])?\\.)+[a-z][a-z0-9-]{0,61}[a-z0-9]\\.?$", v))
      ]) if s.type == "CNAME"
    ])
    error_message = "A CNAME set takes exactly one value, a lowercase fully qualified name, and cannot sit at the apex (@)."
  }

  validation {
    condition = alltrue([
      for s in values(var.record_sets) : length([for o in values(var.record_sets) : o if o.name == s.name]) == 1 if s.type == "CNAME"
    ])
    error_message = "A CNAME set cannot share its name with another record set."
  }

  # The provider embeds a TXT value in a quoted zone-file string, where a quote
  # ends the string and a backslash starts an escape.
  validation {
    condition = alltrue(flatten([
      for s in values(var.record_sets) : [for v in s.values : !can(regex("[\"\\\\]", v))] if s.type == "TXT"
    ]))
    error_message = "record_sets values of a TXT set cannot contain double quotes or backslashes."
  }
}

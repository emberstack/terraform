# =============================================================================
# DNS ZONE RECORD SETS (dns_a_record_set, dns_aaaa_record_set,
# dns_cname_record, dns_txt_record_set)
# =============================================================================
# Record sets in an existing zone, written with RFC 2136 dynamic updates, so
# one module serves every DNS server that accepts them.
#
# Each resource owns every value at its name and type. The provider reads the
# whole set back, so a value another writer added there is drift that the next
# apply removes, and destroy deletes the set whatever it holds. Keep a name and
# type that another writer adds values to out of this module.
#
# The provider wants a trailing dot on the zone and on a CNAME's target, and
# no name at all for the apex; the inputs take neither dot and use @.
# =============================================================================

locals {
  zone = "${var.zone}."

  # For the outputs. Taken from the input: the provider's resources hold no
  # name for the apex.
  fqdn = {
    for k, s in var.record_sets : k => s.name == "@" ? var.zone : "${s.name}.${var.zone}"
  }
}

resource "dns_a_record_set" "this" {
  for_each = { for k, s in var.record_sets : k => s if s.type == "A" }

  zone      = local.zone
  name      = each.value.name == "@" ? null : each.value.name
  addresses = each.value.values
  ttl       = each.value.ttl
}

resource "dns_aaaa_record_set" "this" {
  for_each = { for k, s in var.record_sets : k => s if s.type == "AAAA" }

  zone      = local.zone
  name      = each.value.name == "@" ? null : each.value.name
  addresses = each.value.values
  ttl       = each.value.ttl
}

resource "dns_cname_record" "this" {
  for_each = { for k, s in var.record_sets : k => s if s.type == "CNAME" }

  zone  = local.zone
  name  = each.value.name
  cname = "${trimsuffix(one(each.value.values), ".")}."
  ttl   = each.value.ttl
}

resource "dns_txt_record_set" "this" {
  for_each = { for k, s in var.record_sets : k => s if s.type == "TXT" }

  zone = local.zone
  name = each.value.name == "@" ? null : each.value.name
  txt  = each.value.values
  ttl  = each.value.ttl
}

# =============================================================================
# TECHNITIUM ZONE RECORDS (technitium_record)
# =============================================================================
# Records in an existing Technitium zone, such as one managed by
# technitium-res-dns-zone, so that each group of records can live in its own
# configuration.
#
# Records are written with overwrite = false: the provider's default replaces
# every record of the same name and type, which would remove records other
# writers (such as dnsweaver, or another group) keep under that name.
# Terraform then adds and removes only its own values.
# =============================================================================

resource "technitium_record" "this" {
  for_each = var.records

  zone      = var.zone
  name      = each.value.name == "@" ? var.zone : "${each.value.name}.${var.zone}"
  type      = each.value.type
  value     = each.value.value
  ttl       = each.value.ttl
  priority  = each.value.priority
  weight    = each.value.weight
  port      = each.value.port
  comments  = each.value.comments
  overwrite = false
}

# =============================================================================
# TECHNITIUM ZONE (technitium_zone)
# =============================================================================
# A zone on a Technitium DNS server, optionally a member of a catalog zone so
# that every Secondary node slaving the catalog provisions it. A Forwarder
# (conditional forwarder) zone also gets its forward targets here, as FWD
# records at its apex; other records are technitium-ptn-dns-zone-records'.
#
# FWD records are written with overwrite = false, so Terraform adds and
# removes only its own targets.
# =============================================================================

# -----------------------------------------------------------------------------
# Zone
# -----------------------------------------------------------------------------

resource "technitium_zone" "this" {
  name = var.name
  type = var.type
}

# -----------------------------------------------------------------------------
# Catalog membership
# -----------------------------------------------------------------------------

resource "technitium_catalog_membership" "this" {
  count = var.catalog_zone == null ? 0 : 1

  zone         = technitium_zone.this.name
  catalog_zone = var.catalog_zone
}

# -----------------------------------------------------------------------------
# Forwarders
# -----------------------------------------------------------------------------

resource "technitium_record" "forwarder" {
  for_each = var.forwarders

  zone               = technitium_zone.this.name
  name               = var.name
  type               = "FWD"
  value              = each.value.address
  protocol           = each.value.protocol
  forwarder_priority = each.value.priority
  overwrite          = false
}

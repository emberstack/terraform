# =============================================================================
# TECHNITIUM DNS APP (technitium_app, technitium_app_config)
# =============================================================================
# A DNS app installed on a Technitium DNS server from a zip URL, and
# optionally its config. In a cluster, apps and their configs are synced from
# the Primary node, so installing on the Primary installs on every node.
#
# This module is on ilijamt/technitium, not darkhonor/technitium like the rest
# of the family, because darkhonor does not manage apps. Both use the local
# name `technitium`, so a configuration holds modules from one of them only.
#
# Uninstalling deletes the app's folder, with its config and any data it keeps
# there, such as a query log database. The config is set again whenever the
# app changes, since the server deletes it on a reinstall.
# =============================================================================

resource "technitium_app" "this" {
  name = var.name
  url  = var.url
}

resource "technitium_app_config" "this" {
  count = var.config == null ? 0 : 1

  name   = technitium_app.this.name
  config = jsonencode(var.config)

  lifecycle {
    replace_triggered_by = [technitium_app.this]
  }
}

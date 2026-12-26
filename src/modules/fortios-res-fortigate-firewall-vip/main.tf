# =============================================================================
# FORTIGATE FIREWALL VIP (fortios_firewall_vip)
# =============================================================================
# One virtual IP: destination NAT from `extip` to the `mappedip` ranges,
# optionally per port, or a virtual server (`server-load-balance`) that
# balances `extip` across `realservers`. Policies reference it by name as a
# destination address. FortiOS refuses to delete a VIP that a policy still
# references.
#
# Inputs left `null` are not sent and stay unmanaged. `mappedip`, `service`,
# `realservers` and `monitor` are complete lists.
# =============================================================================

resource "fortios_firewall_vip" "this" {
  name        = var.name
  type        = var.type
  extip       = var.extip
  extintf     = var.extintf
  portforward = var.portforward
  protocol    = var.protocol
  extport     = var.extport
  mappedport  = var.mappedport
  server_type = var.server_type
  ldb_method  = var.ldb_method
  arp_reply   = var.arp_reply
  color       = var.color
  comment     = var.comment

  dynamic "mappedip" {
    for_each = var.mappedip
    content {
      range = mappedip.value
    }
  }

  # Only id, ip, port and weight are set; FortiOS fills in the rest of each
  # real server (status, health check, hold-down) with its own defaults.
  dynamic "realservers" {
    for_each = var.realservers
    content {
      id     = realservers.value.id
      ip     = realservers.value.ip
      port   = realservers.value.port
      weight = realservers.value.weight
    }
  }

  dynamic "monitor" {
    for_each = toset(var.monitor)
    content {
      name = monitor.value
    }
  }

  dynamic "service" {
    for_each = toset(var.service)
    content {
      name = service.value
    }
  }
}

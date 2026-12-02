locals {
  # Re-key `ports` by port_name with every digit run zero-padded, so the
  # map's lexical iteration order is the natural order the device table is
  # sorted in (port2 before port10) whatever keys the caller picked.
  ports_sorted = {
    for k, p in var.ports :
    join("", [
      for part in regexall("[0-9]+|[^0-9]+", p.port_name) :
      can(regex("^[0-9]+$", part)) ? format("%010d", tonumber(part)) : part
    ]) => p
  }
}

resource "fortios_switchcontroller_managedswitch" "this" {
  switch_id                  = var.switch_id
  name                       = var.name
  description                = var.description
  sn                         = var.sn
  type                       = var.type
  fsw_wan1_peer              = var.fsw_wan1_peer
  fsw_wan1_admin             = var.fsw_wan1_admin
  pre_provisioned            = var.pre_provisioned
  poe_pre_standard_detection = var.poe_pre_standard_detection
  poe_detection_type         = var.poe_detection_type

  # FortiOS reorders the ports table as entries change; sorting it by name in
  # natural order (port2 before port10) keeps the positional comparison stable.
  dynamic_sort_subtable = "true"

  # The provider leaves an omitted ports sub-table alone, so an empty `ports`
  # keeps the table unmanaged (the ports pattern can own it instead). A
  # non-empty `ports` owns the whole table: the provider compares entries by
  # position and nulls optional-only fields left unset, so the list has to
  # mirror the device — every entry, in natural name order, status fields
  # included.
  dynamic "ports" {
    for_each = local.ports_sorted
    content {
      port_name              = ports.value.port_name
      type                   = ports.value.type
      status                 = ports.value.status
      description            = ports.value.description
      vlan                   = ports.value.vlan
      allowed_vlans_all      = ports.value.allowed_vlans_all
      poe_status             = ports.value.poe_status
      port_security_policy   = ports.value.port_security_policy
      mode                   = ports.value.mode
      mclag                  = ports.value.mclag
      lacp_speed             = ports.value.lacp_speed
      min_bundle             = ports.value.min_bundle
      max_bundle             = ports.value.max_bundle
      export_to_pool         = ports.value.export_to_pool
      export_to_pool_flag    = ports.value.export_to_pool_flag
      fallback_port          = ports.value.fallback_port
      fec_capable            = ports.value.fec_capable
      fgt_peer_device_name   = ports.value.fgt_peer_device_name
      fgt_peer_port_name     = ports.value.fgt_peer_port_name
      fiber_port             = ports.value.fiber_port
      flags                  = ports.value.flags
      flap_timeout           = ports.value.flap_timeout
      fortilink_port         = ports.value.fortilink_port
      igmp_snooping          = ports.value.igmp_snooping
      isl_local_trunk_name   = ports.value.isl_local_trunk_name
      isl_peer_device_name   = ports.value.isl_peer_device_name
      isl_peer_port_name     = ports.value.isl_peer_port_name
      learning_limit         = ports.value.learning_limit
      matched_dpp_intf_tags  = ports.value.matched_dpp_intf_tags
      matched_dpp_policy     = ports.value.matched_dpp_policy
      pause_meter            = ports.value.pause_meter
      pd_capable             = ports.value.pd_capable
      poe_capable            = ports.value.poe_capable
      poe_mode_bt_cabable    = ports.value.poe_mode_bt_cabable
      port_number            = ports.value.port_number
      port_owner             = ports.value.port_owner
      port_policy            = ports.value.port_policy
      port_prefix_type       = ports.value.port_prefix_type
      qnq                    = ports.value.qnq
      sflow_counter_interval = ports.value.sflow_counter_interval
      sflow_sample_rate      = ports.value.sflow_sample_rate
      sflow_sampler          = ports.value.sflow_sampler
      speed_mask             = ports.value.speed_mask
      stacking_port          = ports.value.stacking_port
      virtual_port           = ports.value.virtual_port

      dynamic "allowed_vlans" {
        for_each = ports.value.allowed_vlans
        content {
          vlan_name = allowed_vlans.value
        }
      }

      dynamic "untagged_vlans" {
        for_each = ports.value.untagged_vlans
        content {
          vlan_name = untagged_vlans.value
        }
      }

      dynamic "members" {
        for_each = ports.value.members
        content {
          member_name = members.value
        }
      }
    }
  }

  # FortiOS-side computed read-only values the provider would otherwise try to
  # clear on every apply.
  lifecycle {
    ignore_changes = [
      directly_connected,
      dynamically_discovered,
      max_poe_budget,
      staged_image_version,
      tdr_supported,
    ]
  }
}

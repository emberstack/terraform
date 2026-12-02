# =============================================================================
# switch-controller/managed-switch — a FortiSwitch managed by this FortiGate.
# =============================================================================
# Shallow scope: chassis identity + uplink + PoE detection, plus the whole port
# table when `ports` is set (see main.tf). STP, IGMP/DHCP snooping and 802.1x
# are deliberately NOT exposed here — they either auto-tune via FortiLink, are
# handled by FortiGate-side NAC policies, or warrant a separate purpose-built
# leaf if locked down per-switch.
# =============================================================================

variable "switch_id" {
  description = "Switch mkey. Friendly identifier shown in the GUI list (e.g. 'core-sw-01'). Distinct from `sn` (the actual serial)."
  type        = string
}

variable "name" {
  description = "Optional alternate name for the switch. Box default is empty; switch_id is usually enough."
  type        = string
  default     = ""
}

variable "description" {
  description = "Free-text description shown in the GUI."
  type        = string
  default     = ""
}

variable "sn" {
  description = "Physical serial number of the FortiSwitch (e.g. SM24GFS123456789)."
  type        = string
}

variable "type" {
  description = "'physical' for an actual switch, 'virtual' for a software switch (rare)."
  type        = string
  default     = "physical"
}

variable "fsw_wan1_peer" {
  description = "FortiGate interface name the switch uplinks to. Almost always 'fortilink'."
  type        = string
  default     = "fortilink"
}

variable "fsw_wan1_admin" {
  description = "Whether the FortiLink uplink is administratively enabled."
  type        = string
  default     = "enable"
}

variable "pre_provisioned" {
  description = "When >0, this slot is reserved for a not-yet-joined switch. 0 means the switch must already be discovered."
  type        = number
  default     = 0
}

variable "poe_pre_standard_detection" {
  description = "'enable' for pre-802.3af devices (legacy PoE). 'disable' for modern devices only."
  type        = string
  default     = "disable"
}

variable "poe_detection_type" {
  description = "PoE detection algorithm. 1 = legacy/passive, 2 = IEEE-standard 4-point (most modern devices). Match chassis-default."
  type        = number
  default     = 2
}

variable "ports" {
  description = <<-EOT
    The switch's whole port table, managed through the provider's `ports`
    sub-block, as a map keyed by a stable reference key. `port_name` is the
    entry's FortiOS name. Empty (the default) leaves the table unmanaged. When
    set, include every entry the switch has — physical ports, FortiLink
    inter-switch and uplink ports, trunk groups. The module emits entries
    sorted by `port_name` in natural order (`port2` before `port10`), matching
    how it sorts the device's table, so map order doesn't matter.
    Optional-only fields the provider can't infer (the status values such as
    `flags`, `speed_mask`, `poe_capable`, `stacking_port` and the `isl_*`
    names) must carry the device's values or the plan nulls them; generate
    the map from an import rather than writing it by hand. `allowed_vlans`,
    `untagged_vlans` and a trunk group's `members` are lists of names. Don't
    combine with the ports pattern module on the same switch.
  EOT
  type = map(object({
    port_name              = string
    type                   = optional(string)
    status                 = optional(string)
    description            = optional(string)
    vlan                   = optional(string)
    allowed_vlans          = optional(list(string), [])
    allowed_vlans_all      = optional(string)
    untagged_vlans         = optional(list(string), [])
    poe_status             = optional(string)
    port_security_policy   = optional(string)
    members                = optional(list(string), [])
    mode                   = optional(string)
    mclag                  = optional(string)
    lacp_speed             = optional(string)
    min_bundle             = optional(number)
    max_bundle             = optional(number)
    export_to_pool         = optional(string)
    export_to_pool_flag    = optional(number)
    fallback_port          = optional(string)
    fec_capable            = optional(number)
    fgt_peer_device_name   = optional(string)
    fgt_peer_port_name     = optional(string)
    fiber_port             = optional(number)
    flags                  = optional(number)
    flap_timeout           = optional(number)
    fortilink_port         = optional(number)
    igmp_snooping          = optional(string)
    isl_local_trunk_name   = optional(string)
    isl_peer_device_name   = optional(string)
    isl_peer_port_name     = optional(string)
    learning_limit         = optional(number)
    matched_dpp_intf_tags  = optional(string)
    matched_dpp_policy     = optional(string)
    pause_meter            = optional(number)
    pd_capable             = optional(number)
    poe_capable            = optional(number)
    poe_mode_bt_cabable    = optional(number)
    port_number            = optional(number)
    port_owner             = optional(string)
    port_policy            = optional(string)
    port_prefix_type       = optional(number)
    qnq                    = optional(string)
    sflow_counter_interval = optional(number)
    sflow_sample_rate      = optional(number)
    sflow_sampler          = optional(string)
    speed_mask             = optional(number)
    stacking_port          = optional(number)
    virtual_port           = optional(number)
  }))
  default  = {}
  nullable = false

  validation {
    condition     = length(distinct([for p in values(var.ports) : p.port_name])) == length(var.ports)
    error_message = "Each ports entry needs a distinct port_name."
  }
}

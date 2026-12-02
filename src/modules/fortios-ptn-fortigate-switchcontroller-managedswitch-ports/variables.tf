# =============================================================================
# Pattern: FortiSwitch managed-switch PORTS (per-port, via generic REST)
# =============================================================================
# The fortios provider only exposes ports as a sub-block of the whole
# managed-switch resource — which breaks at scale (positional comparison,
# hardware-field nulling, no field-level ignore). This pattern instead manages
# each port as its OWN object via the FortiOS per-port child mkey path:
#
#   /cmdb/switch-controller/managed-switch/<switch_id>/ports/<port_name>
#
# Verified that path supports GET + PUT with merge semantics — a PUT only
# touches the fields in the body, leaving hardware/computed fields alone.
#
# Each port becomes a `restful_resource` (magodo/restful provider) which gives:
#   - native two-way drift detection (reads the port each plan)
#   - body-scoped diff (only the fields we set are compared)
#   - no PowerShell, no positional sub-block churn
#
# Trunk groups (LAGs) are entries of `type trunk` in the same table. They don't
# exist until created, so modules/trunkgroup POSTs them and DELETEs them on
# destroy. Their member ports belong to the group and can't also be in `ports`.
#
# The chassis-level managed-switch leaf must set `lifecycle.ignore_changes =
# [ports]` so the two never fight over the ports sub-table.
# =============================================================================

variable "switch_id" {
  description = "Managed switch mkey (e.g. 'edge-sw-01'). Parent path segment for every port."
  type        = string
}

variable "ports" {
  description = <<-EOT
    Map of ports to manage, keyed by FortiOS port name (e.g. "port1").
    Only user-meaningful fields; everything else stays FortiLink-managed
    because the per-port PUT merges (doesn't replace) the port object.
  EOT
  type = map(object({
    status               = optional(string, "up")     # up | down (admin)
    vlan                 = optional(string)           # access/native VLAN
    allowed_vlans        = optional(list(string), []) # trunk membership
    allowed_vlans_all    = optional(string)           # enable | disable
    untagged_vlans       = optional(list(string), []) # egress-untagged VLANs
    description          = optional(string)           # user label
    port_security_policy = optional(string)           # NAC binding
    poe_status           = optional(string, "enable") # enable | disable
  }))
  default  = {}
  nullable = false
}

variable "trunk_groups" {
  description = <<-EOT
    Map of trunk groups (FortiOS LAGs) to create on the switch, keyed by a
    stable reference key that dependents use to look a group up in the
    `trunk_groups` output. `name` is the group's FortiOS port-name (at most 15
    characters) and changing it replaces the group. Each entry's `members` are
    physical port names; a port can belong to one group only and can't also be
    a key in `ports`. Field limits and accepted values are validated in
    modules/trunkgroup.
  EOT
  type = map(object({
    name              = string
    members           = list(string)
    mode              = optional(string, "static")  # static | lacp-passive | lacp-active
    mclag             = optional(string, "disable") # enable | disable
    lacp_speed        = optional(string)            # slow | fast
    status            = optional(string, "up")      # up | down (admin)
    description       = optional(string)            # user label
    vlan              = optional(string)            # native VLAN
    allowed_vlans     = optional(list(string), [])  # tagged VLANs
    allowed_vlans_all = optional(string)            # enable | disable
    untagged_vlans    = optional(list(string), [])  # egress-untagged VLANs
  }))
  default  = {}
  nullable = false

  validation {
    condition     = length(distinct([for g in values(var.trunk_groups) : g.name])) == length(var.trunk_groups)
    error_message = "Each trunk group needs a distinct name."
  }

  validation {
    condition     = length(setintersection(keys(var.ports), [for g in values(var.trunk_groups) : g.name])) == 0
    error_message = "A trunk group name must not match a port name in ports."
  }

  validation {
    condition     = length(setintersection(keys(var.ports), flatten([for g in values(var.trunk_groups) : g.members]))) == 0
    error_message = "A trunk group member port must not also be managed in ports."
  }

  validation {
    condition     = length(flatten([for g in values(var.trunk_groups) : g.members])) == length(distinct(flatten([for g in values(var.trunk_groups) : g.members])))
    error_message = "A port can belong to only one trunk group."
  }
}

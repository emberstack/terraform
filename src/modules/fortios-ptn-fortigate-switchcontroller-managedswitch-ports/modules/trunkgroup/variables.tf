variable "switch_id" {
  description = "Managed switch mkey (e.g. `core-sw-01`). Forms the parent segment of the REST paths `/cmdb/switch-controller/managed-switch/<switch_id>/ports[/<name>]`."
  type        = string

  validation {
    condition     = length(var.switch_id) > 0 && length(var.switch_id) <= 35
    error_message = "switch_id must be 1-35 characters."
  }
}

variable "name" {
  description = "Trunk group name, stored as the entry's `port-name` in the switch's ports table. Must not collide with a physical port name. Changing it replaces the group."
  type        = string

  validation {
    condition     = length(var.name) > 0 && length(var.name) <= 15
    error_message = "name must be 1-15 characters (FortiOS port-name limit)."
  }
}

variable "members" {
  description = "Physical port names bundled into the group (e.g. `[\"port5\", \"port6\"]`). Sent as `members` (a list of `{ member-name = ... }` objects) in the order given. These ports belong to the group once it exists, so don't also manage them as individual ports; the parent pattern rejects that overlap."
  type        = list(string)

  validation {
    condition     = length(var.members) > 0 && length(var.members) <= 24 && length(distinct(var.members)) == length(var.members)
    error_message = "members must hold 1-24 distinct port names."
  }
}

variable "mode" {
  description = "Aggregation mode. One of `static`, `lacp-passive` or `lacp-active`. Always sent."
  type        = string
  default     = "static"

  validation {
    condition     = contains(["static", "lacp-passive", "lacp-active"], var.mode)
    error_message = "mode must be static, lacp-passive or lacp-active."
  }
}

variable "mclag" {
  description = "Whether the group is a multi-chassis LAG spanning two switches joined by an inter-chassis link. One of `enable` or `disable`. Always sent."
  type        = string
  default     = "disable"

  validation {
    condition     = contains(["enable", "disable"], var.mclag)
    error_message = "mclag must be enable or disable."
  }
}

variable "lacp_speed" {
  description = "LACPDU rate. One of `slow` (every 30 s) or `fast` (every 1 s). Sent as `lacp-speed` only when non-null; has no effect in `static` mode."
  type        = string
  default     = null

  validation {
    condition     = var.lacp_speed == null || contains(["slow", "fast"], coalesce(var.lacp_speed, "slow"))
    error_message = "lacp_speed must be slow or fast."
  }
}

variable "status" {
  description = "Administrative state of the group. One of `up` or `down`. Always sent."
  type        = string
  default     = "up"

  validation {
    condition     = contains(["up", "down"], var.status)
    error_message = "status must be up or down."
  }
}

variable "description" {
  description = "Free-text label stored on the group. Sent only when non-null."
  type        = string
  default     = null

  validation {
    condition     = var.description == null || length(coalesce(var.description, "")) <= 63
    error_message = "description must be at most 63 characters."
  }
}

variable "vlan" {
  description = "Native (untagged) VLAN name for the group. Sent as `vlan` only when non-null."
  type        = string
  default     = null

  validation {
    condition     = var.vlan == null || length(coalesce(var.vlan, "")) <= 15
    error_message = "vlan must be at most 15 characters."
  }
}

variable "allowed_vlans" {
  description = "VLAN names carried tagged on the group. Sent as `allowed-vlans` (a list of `{ vlan-name = ... }` objects) only when the list is non-empty."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "allowed_vlans_all" {
  description = "Whether the group carries all VLANs, overriding `allowed_vlans`. One of `enable` or `disable`. Sent as `allowed-vlans-all` only when non-null."
  type        = string
  default     = null

  validation {
    condition     = var.allowed_vlans_all == null || contains(["enable", "disable"], coalesce(var.allowed_vlans_all, "disable"))
    error_message = "allowed_vlans_all must be enable or disable."
  }
}

variable "untagged_vlans" {
  description = "VLAN names transmitted untagged on egress. Sent as `untagged-vlans` (a list of `{ vlan-name = ... }` objects) only when the list is non-empty."
  type        = list(string)
  default     = []
  nullable    = false
}

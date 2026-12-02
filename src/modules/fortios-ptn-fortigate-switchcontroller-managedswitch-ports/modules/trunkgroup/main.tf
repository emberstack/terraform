# =============================================================================
# FORTISWITCH TRUNK GROUP (LAG) VIA REST
# =============================================================================
# FortiOS calls a link aggregation group a "trunk": an entry of `type trunk` in
# the switch's ports table, bundling physical member ports. VLAN tagging is
# separate — the group carries native/allowed/untagged VLANs like any port.
#
# A physical port always exists and is adopted with PUT; a trunk group does
# not exist until created, so it is POSTed to the ports table, read and updated
# at its own child path, and DELETEd on destroy. Only the fields set here are
# sent, and drift is compared on those fields alone.
# =============================================================================

locals {
  ports_path = "/cmdb/switch-controller/managed-switch/${var.switch_id}/ports"

  # Optional fields are sent only when set, so a null input never overwrites
  # box state with an empty value.
  body = merge(
    {
      "port-name" = var.name
      type        = "trunk"
      mode        = var.mode
      mclag       = var.mclag
      status      = var.status
      members     = [for m in var.members : { "member-name" = m }]
    },
    var.lacp_speed != null ? { "lacp-speed" = var.lacp_speed } : {},
    var.description != null ? { description = var.description } : {},
    var.vlan != null ? { vlan = var.vlan } : {},
    var.allowed_vlans_all != null ? { "allowed-vlans-all" = var.allowed_vlans_all } : {},
    length(var.allowed_vlans) > 0 ? { "allowed-vlans" = [for v in var.allowed_vlans : { "vlan-name" = v }] } : {},
    length(var.untagged_vlans) > 0 ? { "untagged-vlans" = [for v in var.untagged_vlans : { "vlan-name" = v }] } : {},
  )
}

# The group's name and switch form its REST path. restful_resource would keep
# reading and PUTting the old path after either changed, so a change to them
# replaces the group instead.
resource "terraform_data" "identity" {
  input = {
    switch_id = var.switch_id
    name      = var.name
  }
}

resource "restful_resource" "this" {
  path      = local.ports_path
  read_path = "${local.ports_path}/${var.name}"

  create_method = "POST"
  update_method = "PUT"
  delete_method = "DELETE"

  # Refuse to POST over an existing entry (a physical port or a FortiLink
  # inter-switch trunk of the same name); import it instead.
  check_existance = true

  # FortiOS wraps single-object reads as { "results": [ { ... } ], ... }.
  read_selector = "results.0"

  body = local.body

  lifecycle {
    replace_triggered_by = [terraform_data.identity]
  }
}

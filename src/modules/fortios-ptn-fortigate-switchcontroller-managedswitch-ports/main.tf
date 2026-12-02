# Fan out the ports and trunk_groups maps → one child module instance per
# entry. Each child owns its single restful_resource so the REST wiring lives in
# one place and this parent stays a dead-simple map dispatcher.
module "port" {
  source   = "./modules/port"
  for_each = var.ports

  switch_id            = var.switch_id
  port_name            = each.key
  status               = each.value.status
  vlan                 = each.value.vlan
  allowed_vlans        = each.value.allowed_vlans
  allowed_vlans_all    = each.value.allowed_vlans_all
  untagged_vlans       = each.value.untagged_vlans
  description          = each.value.description
  port_security_policy = each.value.port_security_policy
  poe_status           = each.value.poe_status
}

module "trunkgroup" {
  source   = "./modules/trunkgroup"
  for_each = var.trunk_groups

  switch_id         = var.switch_id
  name              = each.value.name
  members           = each.value.members
  mode              = each.value.mode
  mclag             = each.value.mclag
  lacp_speed        = each.value.lacp_speed
  status            = each.value.status
  description       = each.value.description
  vlan              = each.value.vlan
  allowed_vlans     = each.value.allowed_vlans
  allowed_vlans_all = each.value.allowed_vlans_all
  untagged_vlans    = each.value.untagged_vlans
}

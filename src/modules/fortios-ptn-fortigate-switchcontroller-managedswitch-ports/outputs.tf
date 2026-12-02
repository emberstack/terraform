output "trunk_groups" {
  description = "Trunk groups this module manages, keyed like the `trunk_groups` input. Each holds the group's `name` in the switch's ports table, its REST path `id` (`/cmdb/switch-controller/managed-switch/<switch_id>/ports/<name>`) and its `members`, so dependents can reference a group by key."
  value = {
    for k, g in module.trunkgroup : k => {
      name    = g.name
      id      = g.id
      members = var.trunk_groups[k].members
    }
  }
}

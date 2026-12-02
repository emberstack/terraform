output "id" {
  description = "Identifier of the underlying `restful_resource`, which is the group's REST path `/cmdb/switch-controller/managed-switch/<switch_id>/ports/<name>`. Use it to reference the group or to order dependents after it."
  value       = restful_resource.this.id
}

output "name" {
  description = "Trunk group name as stored in the switch's ports table. Pass it wherever a port name is expected, such as a port-security or LLDP binding."
  value       = var.name
}

output "id" {
  description = "Resource ID of the data plan as tracked by the fortios provider."
  value       = fortios_extensioncontroller_dataplan.this.id
}

output "name" {
  description = "Name of the data plan, read back from the resource. Feed this into an extender profile's cellular `dataplans` list."
  value       = fortios_extensioncontroller_dataplan.this.name
}

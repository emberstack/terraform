output "id" {
  description = "Resource ID of the extender entry as tracked by the fortios provider."
  value       = fortios_extensioncontroller_extender.this.id
}

output "name" {
  description = "Name of the extender entry, read back from the resource."
  value       = fortios_extensioncontroller_extender.this.name
}

output "fosid" {
  description = "Serial number of the extender, read back from the resource. Matches the `fosid` input."
  value       = fortios_extensioncontroller_extender.this.fosid
}

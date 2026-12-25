output "id" {
  description = "Resource ID of the extender profile as tracked by the fortios provider."
  value       = fortios_extensioncontroller_extenderprofile.this.id
}

output "name" {
  description = "Name of the extender profile, read back from the resource. Feed this into an extender's `profile` to bind it."
  value       = fortios_extensioncontroller_extenderprofile.this.name
}

output "fosid" {
  description = "Numeric profile ID, read back from the resource."
  value       = fortios_extensioncontroller_extenderprofile.this.fosid
}

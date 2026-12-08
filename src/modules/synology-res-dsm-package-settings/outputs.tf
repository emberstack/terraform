output "id" {
  description = "Resource ID of the Package Center settings. DSM keeps one, so this is always `package_center`."
  value       = synology_package_settings.this.id
}

output "auto_update" {
  description = "Package Center's automatic-update policy as read back from DSM: `off`, `important`, `all`, or `custom` when chosen per package in DSM."
  value       = synology_package_settings.this.auto_update
}

output "notify_on_desktop" {
  description = "Whether DSM shows Package Center's notifications on the desktop, as read back from DSM."
  value       = synology_package_settings.this.notify_on_desktop
}

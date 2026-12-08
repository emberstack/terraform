output "id" {
  description = "Resource ID of the package: its Package Center id, the same as `name`."
  value       = synology_package.this.id
}

output "name" {
  description = "The package's id in Package Center."
  value       = synology_package.this.name
}

output "display_name" {
  description = "The package's name as Package Center shows it."
  value       = synology_package.this.display_name
}

output "version" {
  description = "The installed version. Upgrades are not managed, so this is whatever DSM has."
  value       = synology_package.this.version
}

output "status" {
  description = "DSM's status of the package, such as `running` or `stop`."
  value       = synology_package.this.status
}

output "volume" {
  description = "The volume the package is installed on; null for a package DSM installs with itself."
  value       = synology_package.this.volume
}

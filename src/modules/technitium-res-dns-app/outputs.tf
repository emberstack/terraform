output "name" {
  description = "The app's name."
  value       = technitium_app.this.name
}

output "version" {
  description = "The installed version, as the server reports it."
  value       = technitium_app.this.version
}

output "update_available" {
  description = "Whether the DNS App Store has a newer version than the one installed."
  value       = technitium_app.this.update_available
}

output "update_version" {
  description = "The newest version in the DNS App Store."
  value       = technitium_app.this.update_version
}

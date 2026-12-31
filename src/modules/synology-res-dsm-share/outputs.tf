output "name" {
  description = "The shared folder's name, which permissions and file-service settings refer to."
  value       = synology_share.this.name
}

output "volume" {
  description = "The volume the shared folder lives on."
  value       = synology_share.this.volume
}

output "path" {
  description = "The shared folder's path on DSM, such as `/volume1/docker`."
  value       = "${synology_share.this.volume}/${synology_share.this.name}"
}

output "uuid" {
  description = "UUID DSM assigned to the shared folder."
  value       = synology_share.this.uuid
}

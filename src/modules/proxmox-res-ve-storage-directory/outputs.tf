output "id" {
  description = "Storage ID, the name volumes refer to."
  value       = proxmox_storage_directory.this.id
}

output "path" {
  description = "Path of the directory on each node."
  value       = proxmox_storage_directory.this.path
}

output "content" {
  description = "Content types the storage accepts."
  value       = proxmox_storage_directory.this.content
}

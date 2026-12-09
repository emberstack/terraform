output "id" {
  description = "DSM's id for the project, a UUID."
  value       = synology_container_project.this.id
}

output "name" {
  description = "The project name."
  value       = synology_container_project.this.name
}

output "status" {
  description = "DSM's status of the project, such as `RUNNING`, `STOPPED` or `BUILD_FAILED`."
  value       = synology_container_project.this.status
}

output "path" {
  description = "The project folder, starting with its shared folder, such as `/docker/app`."
  value       = synology_filestation_folder.this.path
}

output "real_path" {
  description = "The project folder on its volume, such as `/volume1/docker/app`, for bind mounts."
  value       = synology_filestation_folder.this.real_path
}

output "compose_file" {
  description = "The compose file's path and MD5 digest: `path` from its shared folder, `real_path` on its volume, and `md5`."
  value = {
    path      = synology_filestation_file.compose.path
    real_path = synology_filestation_file.compose.real_path
    md5       = synology_filestation_file.compose.md5
  }
}

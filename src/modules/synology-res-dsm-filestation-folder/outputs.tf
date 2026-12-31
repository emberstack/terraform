output "path" {
  description = "The folder's path, starting with its shared folder, which ACLs and files inside it refer to."
  value       = synology_filestation_folder.this.path
}

output "real_path" {
  description = "The folder's path on its volume, such as `/volume1/docker/app`."
  value       = synology_filestation_folder.this.real_path
}

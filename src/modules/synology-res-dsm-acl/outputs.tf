output "path" {
  description = "The folder or file the ACL applies to."
  value       = synology_acl.this.path
}

output "real_path" {
  description = "The path on its volume, such as `/volume1/media/films`."
  value       = synology_acl.this.real_path
}

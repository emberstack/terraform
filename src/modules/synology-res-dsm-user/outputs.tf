output "name" {
  description = "The user's name, which permissions and ACL entries refer to."
  value       = synology_user.this.name
}

output "uid" {
  description = "User ID DSM assigned."
  value       = synology_user.this.uid
}

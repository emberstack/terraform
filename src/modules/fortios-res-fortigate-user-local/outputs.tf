output "id" {
  description = "Terraform resource ID of the local user (the user name as used by the FortiOS API)."
  value       = fortios_user_local.this.id
}

output "name" {
  description = "Name of the local user. Pass this to anything that references a user by name, such as a user group's `members`."
  value       = fortios_user_local.this.name
}

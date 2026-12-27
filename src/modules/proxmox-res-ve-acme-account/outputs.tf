output "name" {
  description = "Account name, which a node's certificate order refers to."
  value       = proxmox_acme_account.this.name
}

output "directory" {
  description = "ACME directory URL of the CA."
  value       = proxmox_acme_account.this.directory
}

output "location" {
  description = "URL of the account at the CA."
  value       = proxmox_acme_account.this.location
}

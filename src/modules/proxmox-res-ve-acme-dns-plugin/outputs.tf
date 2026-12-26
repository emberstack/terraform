output "plugin" {
  description = "Plugin ID, the name a node's ACME domains refer to."
  value       = proxmox_acme_dns_plugin.this.plugin
}

output "api" {
  description = "acme.sh DNS API the plugin drives."
  value       = proxmox_acme_dns_plugin.this.api
}

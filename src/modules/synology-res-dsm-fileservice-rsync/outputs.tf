output "id" {
  description = "Resource ID of the rsync settings. DSM keeps one, so this is always `rsync`."
  value       = synology_fileservice_rsync.this.id
}

output "settings" {
  description = "Every rsync setting as read back from DSM, keyed by attribute name, the configured ones and those left unmanaged alike."
  value = {
    accounts_enabled      = synology_fileservice_rsync.this.accounts_enabled
    enabled               = synology_fileservice_rsync.this.enabled
    custom_config_enabled = synology_fileservice_rsync.this.custom_config_enabled
    ssh_port              = synology_fileservice_rsync.this.ssh_port
  }
}

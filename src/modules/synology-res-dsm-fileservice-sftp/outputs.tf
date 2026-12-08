output "id" {
  description = "Resource ID of the SFTP settings. DSM keeps one, so this is always `sftp`."
  value       = synology_fileservice_sftp.this.id
}

output "settings" {
  description = "Every SFTP setting as read back from DSM, keyed by attribute name, the configured ones and those left unmanaged alike."
  value = {
    enabled = synology_fileservice_sftp.this.enabled
    port    = synology_fileservice_sftp.this.port
  }
}

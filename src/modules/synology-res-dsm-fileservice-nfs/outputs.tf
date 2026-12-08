output "id" {
  description = "Resource ID of the NFS settings. DSM keeps one, so this is always `nfs`."
  value       = synology_fileservice_nfs.this.id
}

output "settings" {
  description = "Every NFS setting as read back from DSM, keyed by attribute name, the configured ones and those left unmanaged alike."
  value = {
    enabled                   = synology_fileservice_nfs.this.enabled
    max_protocol              = synology_fileservice_nfs.this.max_protocol
    encrypted_share_supported = synology_fileservice_nfs.this.encrypted_share_supported
    max_supported_protocol    = synology_fileservice_nfs.this.max_supported_protocol
  }
}

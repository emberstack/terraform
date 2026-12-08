output "id" {
  description = "Resource ID of the AFP settings. DSM keeps one, so this is always `afp`."
  value       = synology_fileservice_afp.this.id
}

output "settings" {
  description = "Every AFP setting as read back from DSM, keyed by attribute name, the configured ones and those left unmanaged alike."
  value = {
    apply_default_umask = synology_fileservice_afp.this.apply_default_umask
    enabled             = synology_fileservice_afp.this.enabled
    quick_disconnect    = synology_fileservice_afp.this.quick_disconnect
  }
}

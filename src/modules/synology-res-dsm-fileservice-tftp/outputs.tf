output "id" {
  description = "Resource ID of the TFTP settings. DSM keeps one, so this is always `tftp`."
  value       = synology_fileservice_tftp.this.id
}

output "settings" {
  description = "Every TFTP setting as read back from DSM, keyed by attribute name, the configured ones and those left unmanaged alike."
  value = {
    allowed_clients_end   = synology_fileservice_tftp.this.allowed_clients_end
    allowed_clients_start = synology_fileservice_tftp.this.allowed_clients_start
    enabled               = synology_fileservice_tftp.this.enabled
    log_enabled           = synology_fileservice_tftp.this.log_enabled
    permission            = synology_fileservice_tftp.this.permission
    root_folder           = synology_fileservice_tftp.this.root_folder
    timeout               = synology_fileservice_tftp.this.timeout
  }
}

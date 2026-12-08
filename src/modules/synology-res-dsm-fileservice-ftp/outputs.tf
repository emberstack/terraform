output "id" {
  description = "Resource ID of the FTP settings. DSM keeps one, so this is always `ftp`."
  value       = synology_fileservice_ftp.this.id
}

output "settings" {
  description = "Every FTP setting as read back from DSM, keyed by attribute name, the configured ones and those left unmanaged alike."
  value = {
    ascii_mode              = synology_fileservice_ftp.this.ascii_mode
    bandwidth_limit_enabled = synology_fileservice_ftp.this.bandwidth_limit_enabled
    custom_passive_ports    = synology_fileservice_ftp.this.custom_passive_ports
    enabled                 = synology_fileservice_ftp.this.enabled
    external_ip             = synology_fileservice_ftp.this.external_ip
    external_ip_enabled     = synology_fileservice_ftp.this.external_ip_enabled
    ftps_enabled            = synology_fileservice_ftp.this.ftps_enabled
    fxp                     = synology_fileservice_ftp.this.fxp
    idle_timeout            = synology_fileservice_ftp.this.idle_timeout
    max_connections_per_ip  = synology_fileservice_ftp.this.max_connections_per_ip
    max_download_rate       = synology_fileservice_ftp.this.max_download_rate
    max_upload_rate         = synology_fileservice_ftp.this.max_upload_rate
    modify_time_standard    = synology_fileservice_ftp.this.modify_time_standard
    passive_port_max        = synology_fileservice_ftp.this.passive_port_max
    passive_port_min        = synology_fileservice_ftp.this.passive_port_min
    port                    = synology_fileservice_ftp.this.port
    utf8_mode               = synology_fileservice_ftp.this.utf8_mode
  }
}

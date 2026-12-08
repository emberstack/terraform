resource "synology_fileservice_ftp" "this" {
  ascii_mode              = var.ascii_mode
  bandwidth_limit_enabled = var.bandwidth_limit_enabled
  custom_passive_ports    = var.custom_passive_ports
  enabled                 = var.enabled
  external_ip             = var.external_ip
  external_ip_enabled     = var.external_ip_enabled
  ftps_enabled            = var.ftps_enabled
  fxp                     = var.fxp
  idle_timeout            = var.idle_timeout
  max_connections_per_ip  = var.max_connections_per_ip
  max_download_rate       = var.max_download_rate
  max_upload_rate         = var.max_upload_rate
  modify_time_standard    = var.modify_time_standard
  passive_port_max        = var.passive_port_max
  passive_port_min        = var.passive_port_min
  port                    = var.port
  utf8_mode               = var.utf8_mode
}

resource "synology_fileservice_tftp" "this" {
  allowed_clients_end   = var.allowed_clients_end
  allowed_clients_start = var.allowed_clients_start
  enabled               = var.enabled
  log_enabled           = var.log_enabled
  permission            = var.permission
  root_folder           = var.root_folder
  timeout               = var.timeout
}
